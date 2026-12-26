// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AVFoundation
import AbctsEngine
import Observation

/// Plays a score through Apple's built-in sampler, a sound per MIDI channel.
///
/// ```swift
/// @State private var player = ScorePlayer()
/// …
/// Button("Play") { Task { try await player.play(score) } }
/// ```
///
/// The engine writes the score's MIDI; `AVAudioSequencer` plays it, each MIDI channel into its own
/// `AVAudioUnitSampler` loaded with that channel's General MIDI program from the file. The sounds come from
/// GeneralUser GS, the General MIDI SoundFont built into the package, with the drum kit on channel 10, on the Mac and
/// on iPad alike.
///
/// The app owns the audio session on iPhone and iPad: the player never sets its category. With the system's own, the silent
/// switch mutes the music; set `.playback` on `AVAudioSession.sharedInstance()` to play through it. A phone call, or
/// a change of output that stops the sound such as unplugged headphones, pauses the player; ``resume()`` carries on.
@MainActor @Observable
public final class ScorePlayer {
  /// Whether the score is sounding (paused counts as playing).
  public private(set) var isPlaying = false
  /// Whether playback is paused.
  public private(set) var isPaused = false
  /// The length of the loaded score in seconds, at the current rate.
  public private(set) var duration: TimeInterval = 0
  /// How far through the score playback is, 0…1.
  public private(set) var progress: Double = 0
  /// The playback speed: 1 is as written. A change applies at once while playing.
  public var rate: Double = 1 {
    didSet { sequencer?.rate = Float(rate) }
  }
  /// Voices to play silently, by the ID given to `Voice(_:)`; they are still drawn and highlighted. A change
  /// while playing is heard as soon as the sound is written again, from the same place.
  public var mutedVoices: Set<String> = [] {
    didSet { if mutedVoices != oldValue { remix() } }
  }
  /// Voices to play alone, by ID; the others play silently. Empty plays every voice; wins over ``mutedVoices``.
  /// A change while playing is heard as soon as the sound is written again, from the same place.
  public var soloedVoices: Set<String> = [] {
    didSet { if soloedVoices != oldValue { remix() } }
  }

  /// Why the last ``PlayButton`` press or ``resume()`` failed to start, or a mute or solo change failed to be heard;
  /// or nil.
  public internal(set) var lastError: (any Error)?

  /// The notes sounding now, in the drawing's coordinates, for `ScoreView`'s highlight.
  package private(set) var activeNotes: [NoteBox] = []
  /// Milliseconds from the start.
  package private(set) var position: Double = 0
  /// The tune and drawing options of the loaded note map, so a ``ScoreView`` lights notes only for its own score.
  private(set) var loaded: LayoutCache.Key?

  @ObservationIgnored let audio: AVAudioEngine
  /// One sampler for each of ``instruments``, in order, with the instrument loaded into it.
  @ObservationIgnored private var samplers: [(sampler: AVAudioUnitSampler, instrument: Int)] = []
  /// What each part of the loaded tune plays: a General MIDI program (0…127), or ``drumKit``. A voice is a part for
  /// each instrument it plays, and so is the accompaniment (its bass and its chords).
  package private(set) var instruments: [Int] = []
  @ObservationIgnored private var sequencer: AVAudioSequencer?
  @ObservationIgnored private var notes: [NoteBox] = []
  @ObservationIgnored private var clock: Task<Void, Never>?
  /// Goes up with every load and ``stop()``, so a load that waited can tell it is no longer wanted.
  @ObservationIgnored private(set) var generation = 0
  /// Between a load's start and its end, while the score renders.
  @ObservationIgnored private var isLoading = false
  /// Seconds of count-in before the music, at rate 1.
  @ObservationIgnored private var leadIn: Double = 0
  /// Seconds the music lasts once, at rate 1, when looping; `nil` plays once.
  @ObservationIgnored private var loopLength: Double?
  /// How often the cursor moves: about two frames at 60 Hz.
  private static let tick: Duration = .milliseconds(30)
  /// What is playing, so a mute or solo change can write the sound again: the tune, its voices and its options.
  @ObservationIgnored private var playing: (abc: String, voiceIDs: [String], options: EngineOptions, loop: Bool)?
  /// Writes the sound again after the last mute or solo change.
  @ObservationIgnored private(set) var remixing: Task<Void, Never>?
  /// The player behind `score.play()`, kept so playback outlives the call.
  static var current: ScorePlayer?

  public convenience init() { self.init(audio: AVAudioEngine()) }

  /// `audio` is given by the tests only.
  init(audio: AVAudioEngine) {
    self.audio = audio
    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(outputChanged), name: .AVAudioEngineConfigurationChange, object: audio)
    #if os(iOS)
      center.addObserver(self, selector: #selector(interrupted), name: AVAudioSession.interruptionNotification, object: nil)
    #endif
  }

  /// The engine stops itself when the output's sample rate or channels change. Posted on any thread.
  @objc nonisolated private func outputChanged() {
    Task { @MainActor in if !audio.isRunning { pausePlaying() } }
  }

  #if os(iOS)
    /// A phone call or another app has taken the sound. Posted on any thread.
    @objc nonisolated private func interrupted(_ notification: Notification) {
      let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
      guard type == AVAudioSession.InterruptionType.began.rawValue else { return }
      Task { @MainActor in pause() }
    }
  #endif

  /// GeneralUser GS 2.0.3 by S. Christian Collins, the General MIDI SoundFont built into the package (its license,
  /// `GeneralUser-GS-LICENSE.txt`, is beside it). Fixed: this package plays with no other sounds.
  /// One change from the published file: the acoustic pianos (programs 1-4) release in at most 1.5 s. Their tails of up
  /// to 8.6 s held all 64 of the sampler's voices, so dense piano chords fell silent after a few bars.
  nonisolated package static let soundBank: URL? = Bundle.module.url(forResource: "GeneralUser-GS", withExtension: "sf2")
  /// The engine's instrument number for the drum kit, one past the 128 General MIDI programs.
  nonisolated package static let drumKit = 128
  /// How much the mixed sound is turned down. At full level a single piano note is about twice as loud as the output
  /// can carry, and it crackles. Measured on this package's documentation examples.
  nonisolated static let mixVolume: Float = 0.4

  /// Plays a score from the start, at the player's ``rate`` and with its ``mutedVoices`` and ``soloedVoices``.
  /// - Parameters:
  ///   - score: The score.
  ///   - transpose: Semitones to move the sound by; the drawing and the highlight timings don't change.
  ///     Percussion and the count-in clicks don't move.
  ///   - loop: Start again at the end, until ``stop()``. The count-in plays once.
  ///   - countIn: One bar of side-stick clicks, a beat each, before the music.
  public func play(_ score: Score, transpose: Int = 0, loop: Bool = false, countIn: Bool = false) async throws {
    let options = EngineOptions(soundTranspose: transpose, countIn: countIn)
    try await load(abc: score.abc, options: options, loop: loop, voiceIDs: score.voiceIDs)
    playing = (score.abc, score.voiceIDs, options, loop)
    if isPaused {
      isPlaying = true  // paused while it loaded: ready at the start, for resume()
    } else {
      try play()
    }
  }

  /// The voices of `ids` that play silently, by ``mutedVoices`` and ``soloedVoices``, as the tune names them: a voice
  /// alone isn't named there, and the engine calls it 1.
  private func silent(_ ids: [String]) -> [String] {
    ids.filter { id in soloedVoices.isEmpty ? mutedVoices.contains(id) : !soloedVoices.contains(id) }
      .map { ids.count == 1 ? "1" : ABCWriter.voiceID($0) }
  }

  /// Writes the sound again with the current mutes and solos and carries on from the same place. The last change wins.
  private func remix() {
    guard isPlaying, let playing else { return }
    var options = playing.options
    options.silentVoices = silent(playing.voiceIDs)
    let mine = generation
    remixing?.cancel()
    remixing = Task { [options] in
      do {
        let sound = try await Sound.make(abc: playing.abc, options: options)
        guard generation == mine, !Task.isCancelled, let old = sequencer else { return }
        let fresh = try makeSequencer(sound, loop: playing.loop)
        self.playing?.options = options
        fresh.currentPositionInSeconds = old.currentPositionInSeconds
        old.stop()
        sequencer = fresh
        guard !isPaused else { return }
        fresh.prepareToPlay()
        try fresh.start()
      } catch {
        guard generation == mine, !Task.isCancelled else { return }
        lastError = error
        if sequencer?.isPlaying != true { pausePlaying() }
      }
    }
  }

  /// Pauses, keeping the place. A score still loading then waits at its start for ``resume()``.
  public func pause() {
    if isLoading { isPaused = true }
    pausePlaying()
  }

  /// Pauses a score that is sounding; one still loading goes on.
  private func pausePlaying() {
    guard isPlaying, !isPaused, let sequencer else { return }
    sequencer.stop()
    clock?.cancel()
    isPaused = true
  }

  /// Carries on from where ``pause()`` stopped. If the sound can't start, the player stays paused and ``lastError`` says why.
  public func resume() {
    guard isPaused else { return }
    lastError = nil
    do {
      if !isLoading { try play() }
      isPaused = false
    } catch {
      lastError = error
    }
  }

  /// Stops and goes back to the start. A score still loading doesn't start: its `play` throws `CancellationError`.
  public func stop() {
    generation += 1
    isLoading = false
    remixing?.cancel()
    clock?.cancel()
    clock = nil
    sequencer?.stop()
    sequencer?.currentPositionInSeconds = 0
    isPlaying = false
    isPaused = false
    position = 0
    progress = 0
    activeNotes = []
  }

  /// Loads a tune. The MIDI and the note map come from the same engine options as the view; the sound-only
  /// options (sound transpose, silent voices, count-in) change the MIDI and leave the note map alone.
  /// `voiceIDs` are the voices ``mutedVoices`` and ``soloedVoices`` pick from. Throws `CancellationError` when the task
  /// is cancelled, or ``stop()`` or another load comes first.
  package func load(abc: String, options: EngineOptions = EngineOptions(), loop: Bool = false,
                    voiceIDs: [String] = []) async throws {
    stop()
    let mine = generation
    isLoading = true
    var loadedAll = false
    defer {
      if generation == mine {
        isLoading = false
        if !loadedAll { isPaused = false }
      }
    }
    let layout = try await ScoreLayout.make(abc: abc, options: options.drawing)
    guard generation == mine, !Task.isCancelled else { throw CancellationError() }
    var sound: Sound, muted: [String]
    repeat {  // again if a mute was set meanwhile
      muted = silent(voiceIDs)
      var options = options
      options.silentVoices += muted
      sound = try await Sound.make(abc: abc, options: options)
      guard generation == mine, !Task.isCancelled else { throw CancellationError() }
    } while muted != silent(voiceIDs)
    notes = layout.rendering.notes
    loaded = LayoutCache.Key(abc: abc, options: options.drawing)
    leadIn = Self.seconds(milliseconds: sound.leadInMs)
    let sequencer = try makeSequencer(sound, loop: loop)
    let length = sequencer.tracks.map(\.lengthInSeconds).max() ?? 0
    loopLength = loop ? max(length - leadIn, 0) : nil
    duration = length / max(rate, 0.01)
    self.sequencer = sequencer
    loadedAll = true
  }

  /// What the engine writes for the player: slow for a long score, so it is made off the main actor.
  private struct Sound: Sendable {
    var midi: Data
    var events: [NoteEvent]
    /// The count-in, 0 without one.
    var leadInMs = 0.0

    @concurrent
    static func make(abc: String, options: EngineOptions) async throws -> Sound {
      let midi = try Engine.shared.midi(abc: abc, options: options)
      try Task.checkCancellation()
      let events = try Engine.shared.events(abc: abc, options: options)
      try Task.checkCancellation()
      return Sound(midi: midi, events: events,
                   leadInMs: options.countIn ? try Engine.shared.leadInMs(abc: abc, options: options) : 0)
    }
  }

  /// A sequencer for `sound`, each part routed to a sampler with its instrument, at the player's rate.
  private func makeSequencer(_ sound: Sound, loop: Bool) throws -> AVAudioSequencer {
    let sequencer = AVAudioSequencer(audioEngine: audio)
    try sequencer.load(from: sound.midi, options: [])
    var parts = Self.parts(of: sequencer, events: sound.events)
    // A score of rests alone still plays: the audio engine needs one sampler to start.
    if parts.isEmpty, let track = sequencer.tracks.last { parts = [(track, 0)] }
    instruments = parts.map(\.instrument)
    if samplers.isEmpty { connectOutput() }
    for (index, part) in parts.enumerated() {
      if index == samplers.count {
        let sampler = AVAudioUnitSampler()
        audio.attach(sampler)
        audio.connect(sampler, to: audio.mainMixerNode, format: nil)
        samplers.append((sampler, -1))
      }
      if samplers[index].instrument != part.instrument {
        Self.loadInstrument(part.instrument, into: samplers[index].sampler)
        samplers[index].instrument = part.instrument
      }
      part.track.destinationAudioUnit = samplers[index].sampler
    }
    for track in sequencer.tracks where track.destinationAudioUnit == nil {
      track.destinationAudioUnit = samplers.first?.sampler   // no notes, but starting needs a destination
    }
    if loop { Self.loop(sequencer, from: leadIn) }
    sequencer.rate = Float(rate)
    return sequencer
  }

  /// Turns the mix down by ``mixVolume`` and puts a limiter after it, for the dense or loud chords still over.
  private func connectOutput() {
    let limiter = AVAudioUnitEffect(audioComponentDescription: AudioComponentDescription(
      componentType: kAudioUnitType_Effect, componentSubType: kAudioUnitSubType_PeakLimiter,
      componentManufacturer: kAudioUnitManufacturer_Apple, componentFlags: 0, componentFlagsMask: 0))
    audio.attach(limiter)
    audio.connect(audio.mainMixerNode, to: limiter, format: nil)
    audio.connect(limiter, to: audio.outputNode, format: nil)
    AudioUnitSetParameter(limiter.audioUnit, kLimiterParam_AttackTime, kAudioUnitScope_Global, 0, Self.limiterAttack, 0)
    audio.mainMixerNode.outputVolume = Self.mixVolume
  }

  /// The limiter's fastest attack, in seconds: its default lets the start of a loud chord through.
  nonisolated private static let limiterAttack: Float = 0.001

  /// The tune's tracks, each with the one instrument it plays. abcjs writes every program change on channel 0, and one
  /// for the whole accompaniment (Docs/KNOWN-ABCJS-ISSUES.md), so the instruments come from the engine's own notes
  /// (`events`), which name one each. A track that plays several is split: a sampler holds one instrument.
  nonisolated package static func parts(of sequencer: AVAudioSequencer, events: [NoteEvent])
    -> [(track: AVMusicTrack, instrument: Int)] {
    struct Onset: Hashable { var track, pitch, tick: Int }
    func tick(_ beat: Double) -> Int { Int((beat * ticksPerBeat).rounded()) }
    let named = Dictionary(events.map { event in
      (Onset(track: event.track, pitch: event.pitch, tick: tick(event.start * beatsPerWhole)), event.instrument)
    }, uniquingKeysWith: { first, _ in first })

    var parts: [(track: AVMusicTrack, instrument: Int)] = []
    // The file's first track holds the tempo; the engine counts its tracks from the one after.
    for (index, track) in sequencer.tracks.dropFirst().enumerated() {
      let everything = AVBeatRange(start: 0, length: AVMusicTimeStampEndOfTrack)
      var notes: [(note: AVMIDINoteEvent, beat: Double, instrument: Int?)] = []
      track.enumerateEvents(in: everything) { event, beat, remove in
        if event is AVMIDIProgramChangeEvent {
          remove.pointee = true
        } else if let note = event as? AVMIDINoteEvent {
          let onset = Onset(track: index, pitch: Int(note.key), tick: tick(beat.pointee))
          notes.append((note, beat.pointee, named[onset]))
        }
      }
      guard let own = notes.lazy.compactMap(\.instrument).first else {
        if !notes.isEmpty { parts.append((track, 0)) }
        continue
      }
      parts.append((track, own))
      let others = Dictionary(grouping: notes.filter { ($0.instrument ?? own) != own }) { $0.instrument ?? own }
      guard !others.isEmpty else { continue }
      track.enumerateEvents(in: everything) { event, beat, remove in
        guard let note = event as? AVMIDINoteEvent else { return }
        let onset = Onset(track: index, pitch: Int(note.key), tick: tick(beat.pointee))
        if let instrument = named[onset], instrument != own { remove.pointee = true }
      }
      for (instrument, moved) in others.sorted(by: { $0.key < $1.key }) {
        let part = sequencer.createAndAppendTrack()
        for (note, beat, _) in moved { part.addEvent(note, at: beat) }
        parts.append((part, instrument))
      }
    }
    return parts
  }

  /// The engine counts time in whole notes, the sequencer in quarter-note beats.
  nonisolated private static let beatsPerWhole = 4.0
  /// The engine's MIDI resolution (see `Engine.midi(abc:options:)`).
  nonisolated private static let ticksPerBeat = 480.0

  /// Loads a General MIDI program, or the drum kit, from ``soundBank``. Without a bank the sampler keeps its built-in
  /// tone.
  nonisolated package static func loadInstrument(_ instrument: Int, into sampler: AVAudioUnitSampler) {
    guard let bank = soundBank else { return }
    holdSamplesInMemory(sampler)
    let drums = instrument == drumKit
    try? sampler.loadSoundBankInstrument(
      at: bank, program: drums ? 0 : UInt8(clamping: instrument),
      bankMSB: UInt8(drums ? kAUSampler_DefaultPercussionBankMSB : kAUSampler_DefaultMelodicBankMSB),
      bankLSB: UInt8(kAUSampler_DefaultBankLSB))
  }

  /// Turns off the sampler's streaming from disk, before its instrument is loaded. Streaming, Apple's sampler reads 4 bytes
  /// before its own buffer where a long sample goes from one piece to the next: junk in the sound, or a crash. Every sampler
  /// in an app should do the same: beside one that streams, sound went wrong either way (measured on macOS 27).
  /// shortcut: Mac only, since the property isn't in the iOS SDK; an iPhone or iPad still streams.
  nonisolated private static func holdSamplesInMemory(_ sampler: AVAudioUnitSampler) {
    #if os(macOS)
      var streams: UInt32 = 0
      AudioUnitSetProperty(
        sampler.audioUnit, kMusicDeviceProperty_StreamFromDisk, kAudioUnitScope_Global, 0, &streams,
        UInt32(MemoryLayout<UInt32>.size))
    #endif
  }

  /// Every track loops over the same span: from the end of the count-in to the end of the longest track.
  nonisolated package static func loop(_ sequencer: AVAudioSequencer, from seconds: TimeInterval) {
    let start = sequencer.beats(forSeconds: seconds)
    let end = sequencer.tracks.map(\.lengthInBeats).max() ?? 0
    for track in sequencer.tracks {
      track.lengthInBeats = end
      track.loopRange = AVBeatRange(start: start, length: max(end - start, 0))
      track.numberOfLoops = AVMusicTrackLoopCount.forever.rawValue
      track.isLoopingEnabled = true
    }
  }

  /// Starts (or resumes) the loaded tune.
  package func play() throws {
    guard let sequencer else { return }
    if !audio.isRunning { try audio.start() }
    if position == 0 { sequencer.currentPositionInSeconds = 0 }
    sequencer.prepareToPlay()
    try sequencer.start()
    isPlaying = true
    clock?.cancel()
    let end = Self.milliseconds(sequencer.tracks.map(\.lengthInSeconds).max() ?? 0)
    clock = Task { [weak self] in
      while !Task.isCancelled, let self, let sequencer = self.sequencer {
        guard self.audio.isRunning else { return self.pausePlaying() }  // stopped by the system, not at the end
        let now = Self.milliseconds(
          Self.musicTime(sequencer.currentPositionInSeconds, leadIn: self.leadIn, loop: self.loopLength))
        self.position = now
        self.progress = end > 0 ? min((now + Self.milliseconds(self.leadIn)) / end, 1) : 0
        self.activeNotes = Self.notes(self.notes, soundingAt: now)
        if self.loopLength == nil, Self.milliseconds(sequencer.currentPositionInSeconds) >= end || !sequencer.isPlaying {
          self.stop()
          break
        }
        try? await Task.sleep(for: Self.tick)
      }
    }
  }

  /// Milliseconds in a second: the engine and the note map count milliseconds, the sequencer seconds.
  nonisolated static let millisecondsPerSecond = 1000.0

  /// `seconds` in milliseconds.
  nonisolated static func milliseconds(_ seconds: Double) -> Double { seconds * millisecondsPerSecond }

  /// `milliseconds` in seconds.
  nonisolated static func seconds(milliseconds: Double) -> Double { milliseconds / millisecondsPerSecond }

  /// Seconds into the music (negative during the count-in) at `seconds` of sequencer time, folded into the loop.
  nonisolated package static func musicTime(_ seconds: Double, leadIn: Double, loop: Double?) -> Double {
    let music = seconds - leadIn
    guard let loop, loop > 0, music >= loop else { return music }
    return music.truncatingRemainder(dividingBy: loop)
  }

  /// Notes (not rests) whose onset has passed and whose written duration has not.
  nonisolated package static func notes(_ notes: [NoteBox], soundingAt ms: Double) -> [NoteBox] {
    notes.filter { note in
      !note.rest && note.ms.contains { ms >= $0 && ms < $0 + max(note.durationMs, 1) }
    }
  }
}

public extension Score {
  /// Plays the score through a shared player and returns it, to stop, slow down (``ScorePlayer/rate``) or watch.
  /// - Parameter transpose: Semitones to move the sound by; the drawing doesn't change.
  @MainActor @discardableResult
  func play(transpose: Int = 0) async throws -> ScorePlayer {
    let player = ScorePlayer.current ?? ScorePlayer()
    ScorePlayer.current = player
    try await player.play(self, transpose: transpose)
    return player
  }
}
