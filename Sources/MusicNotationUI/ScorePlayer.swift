// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AVFoundation
import MusicNotationEngine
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
/// `AVAudioUnitSampler` loaded with that channel's General MIDI program from the file. On macOS the sounds come from
/// the system's General MIDI bank, with the drum kit on channel 10. iPadOS has no such bank, so there every channel
/// plays the sampler's plain built-in tone, drums included.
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
  /// The playback speed: 1 is as written.
  public var rate: Double = 1 {
    didSet { sequencer?.rate = Float(rate) }
  }
  /// The voices playing silently, by ID, from the last ``play(_:rate:transpose:muting:soloing:loop:countIn:)``.
  public private(set) var mutedVoices: Set<String> = []
  /// The voices playing alone, by ID; empty when none is soloed.
  public private(set) var soloedVoices: Set<String> = []

  /// The notes sounding now, in the drawing's coordinates, for `ScoreView`'s highlight.
  package private(set) var activeNotes: [NoteBox] = []
  /// Milliseconds from the start.
  package private(set) var position: Double = 0
  /// The tune and drawing options of the loaded note map, so a ``ScoreView`` lights notes only for its own score.
  private(set) var loaded: LayoutCache.Key?

  @ObservationIgnored private let audio = AVAudioEngine()
  /// One sampler per MIDI channel the loaded tune uses, with the program loaded into it.
  @ObservationIgnored private var samplers: [UInt8: (sampler: AVAudioUnitSampler, program: UInt8)] = [:]
  /// The General MIDI program each channel of the loaded tune plays (channel 9 is the drum kit).
  package private(set) var programs: [UInt8: UInt8] = [:]
  @ObservationIgnored private var sequencer: AVAudioSequencer?
  @ObservationIgnored private var notes: [NoteBox] = []
  @ObservationIgnored private var clock: Task<Void, Never>?
  /// Seconds of count-in before the music, at rate 1.
  @ObservationIgnored private var leadIn: Double = 0
  /// Seconds the music lasts once, at rate 1, when looping; `nil` plays once.
  @ObservationIgnored private var loopLength: Double?
  /// How often the cursor moves: about two frames at 60 Hz.
  private static let tick: Duration = .milliseconds(30)
  /// The player behind `score.play()`, kept so playback outlives the call.
  static var current: ScorePlayer?

  public init() {}

  /// Apple's General MIDI sound bank, where the system has one (macOS); `nil` on iPadOS.
  nonisolated package static let soundBank: URL? = {
    let url = URL(fileURLWithPath: "/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls")
    return FileManager.default.fileExists(atPath: url.path) ? url : nil
  }()
  /// The MIDI channel General MIDI keeps for drums (channel 10, counted from 0).
  nonisolated package static let drumChannel: UInt8 = 9

  /// Plays a score from the start.
  /// - Parameters:
  ///   - score: The score.
  ///   - rate: The speed, 1 as written; `nil` keeps the player's ``rate``.
  ///   - transpose: Semitones to move the sound by; the drawing and the highlight timings don't change.
  ///     Percussion and the count-in clicks don't move.
  ///   - muted: Voices (by ID) to play silently; they are still drawn and highlighted.
  ///   - soloed: Voices (by ID) to play alone; the others play silently. Wins over `muted`.
  ///   - loop: Start again at the end, until ``stop()``. The count-in plays once.
  ///   - countIn: One bar of side-stick clicks, a beat each, before the music.
  public func play(_ score: Score, rate: Double? = nil, transpose: Int = 0, muting muted: Set<String>? = nil,
                   soloing soloed: Set<String>? = nil, loop: Bool = false, countIn: Bool = false) async throws {
    if let rate { self.rate = rate }
    mutedVoices = muted ?? []
    soloedVoices = soloed ?? []
    let silent = score.voiceIDs.filter { id in
      soloedVoices.isEmpty ? mutedVoices.contains(id) : !soloedVoices.contains(id)
    }
    try await load(abc: score.abc,
                   options: EngineOptions(soundTranspose: transpose, silentVoices: silent, countIn: countIn),
                   loop: loop)
    try play()
  }

  /// Pauses, keeping the place.
  public func pause() {
    guard isPlaying, !isPaused, let sequencer else { return }
    sequencer.stop()
    clock?.cancel()
    isPaused = true
  }

  /// Carries on from where ``pause()`` stopped.
  public func resume() {
    guard isPaused else { return }
    isPaused = false
    try? play()
  }

  /// Stops and goes back to the start.
  public func stop() {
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
  package func load(abc: String, options: EngineOptions = EngineOptions(), loop: Bool = false) async throws {
    stop()
    let midi = try Engine.shared.midi(abc: abc, options: options)
    notes = try await ScoreLayout.make(abc: abc, options: options.drawing).rendering.notes
    loaded = LayoutCache.Key(abc: abc, options: options.drawing)
    leadIn = options.countIn ? try Engine.shared.leadInMs(abc: abc, options: options) / 1000 : 0
    let sequencer = AVAudioSequencer(audioEngine: audio)
    try sequencer.load(from: midi, options: [])
    let routing = Self.channels(of: sequencer)
    programs = routing.programs
    for (channel, program) in routing.programs where samplers[channel]?.program != program {
      let sampler = samplers[channel]?.sampler ?? AVAudioUnitSampler()
      if samplers[channel] == nil {
        audio.attach(sampler)
        audio.connect(sampler, to: audio.mainMixerNode, format: nil)
      }
      Self.loadProgram(program, channel: channel, into: sampler)
      samplers[channel] = (sampler, program)
    }
    for (track, channel) in zip(sequencer.tracks, routing.trackChannels) {
      track.destinationAudioUnit = samplers[channel]?.sampler ?? samplers.values.first?.sampler
    }
    let length = sequencer.tracks.map(\.lengthInSeconds).max() ?? 0
    loopLength = loop ? max(length - leadIn, 0) : nil
    if loop { Self.loop(sequencer, from: leadIn) }
    sequencer.rate = Float(rate)
    duration = length / max(rate, 0.01)
    self.sequencer = sequencer
  }

  /// What the file plays on each channel, read from its own events: the channel each track's notes are on, and the
  /// program each channel ends up with. A program change counts for the channel it is written on, as in any General
  /// MIDI player, so where the engine writes every program on channel 0 (Docs/KNOWN-ABCJS-ISSUES.md) channel 0 gets
  /// the last one and the other channels keep program 0. The program changes are taken out of the sequencer's copy
  /// of the tune, because a sampler holds one instrument: each channel's program is loaded into its sampler instead.
  nonisolated package static func channels(of sequencer: AVAudioSequencer)
    -> (trackChannels: [UInt8], programs: [UInt8: UInt8]) {
    var programs: [UInt8: UInt8] = [:]
    var changes: [(beat: Double, channel: UInt8, program: UInt8)] = []
    var trackChannels: [UInt8] = []
    for track in sequencer.tracks {
      var channel: UInt8?
      track.enumerateEvents(in: AVBeatRange(start: 0, length: AVMusicTimeStampEndOfTrack)) { event, time, remove in
        if let change = event as? AVMIDIProgramChangeEvent {
          changes.append((time.pointee, UInt8(change.channel), UInt8(change.programNumber)))
          remove.pointee = true
        } else if let note = event as? AVMIDINoteEvent {
          // shortcut: a track takes the channel of its first note; the engine writes one channel a track.
          if channel == nil { channel = UInt8(note.channel) }
          if programs[UInt8(note.channel)] == nil { programs[UInt8(note.channel)] = 0 }
        }
      }
      trackChannels.append(channel ?? 0)
    }
    // In time order; at the same time, the later track's change wins, as a player reading the tracks in order hears.
    for change in changes.enumerated().sorted(by: { ($0.element.beat, $0.offset) < ($1.element.beat, $1.offset) })
    where programs[change.element.channel] != nil {
      programs[change.element.channel] = change.element.program
    }
    return (trackChannels, programs)
  }

  /// Loads General MIDI `program` (the drum kit on the drum channel) from ``soundBank``. Without a bank the sampler
  /// keeps its built-in tone.
  nonisolated private static func loadProgram(_ program: UInt8, channel: UInt8, into sampler: AVAudioUnitSampler) {
    guard let bank = soundBank else { return }
    let drums = channel == drumChannel
    try? sampler.loadSoundBankInstrument(
      at: bank, program: drums ? 0 : program,
      bankMSB: UInt8(drums ? kAUSampler_DefaultPercussionBankMSB : kAUSampler_DefaultMelodicBankMSB),
      bankLSB: UInt8(kAUSampler_DefaultBankLSB))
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
    let end = (sequencer.tracks.map(\.lengthInSeconds).max() ?? 0) * 1000
    clock = Task { [weak self] in
      while !Task.isCancelled, let self, let sequencer = self.sequencer {
        let now = Self.musicTime(sequencer.currentPositionInSeconds, leadIn: self.leadIn, loop: self.loopLength) * 1000
        self.position = now
        self.progress = end > 0 ? min((now + self.leadIn * 1000) / end, 1) : 0
        self.activeNotes = Self.notes(self.notes, soundingAt: now)
        if self.loopLength == nil, sequencer.currentPositionInSeconds * 1000 >= end || !sequencer.isPlaying {
          self.stop()
          break
        }
        try? await Task.sleep(for: Self.tick)
      }
    }
  }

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
  /// Plays the score through a shared player and returns it, to stop or watch it.
  /// - Parameters:
  ///   - rate: The speed, 1 as written.
  ///   - transpose: Semitones to move the sound by; the drawing doesn't change.
  @MainActor @discardableResult
  func play(rate: Double = 1, transpose: Int = 0) async throws -> ScorePlayer {
    let player = ScorePlayer.current ?? ScorePlayer()
    ScorePlayer.current = player
    try await player.play(self, rate: rate, transpose: transpose)
    return player
  }
}
