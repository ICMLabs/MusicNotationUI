// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AVFoundation
import AbctsEngine
@testable import MusicNotationUI
import Testing

/// Every voice, and the accompaniment's bass and chords, sound on the instrument the score names; and the sound fits
/// the output. The MIDI file stays abcjs's: `programChangesAreOnChannelZeroAsInAbcjs` in DSLTests.swift.
@Suite(.serialized) struct PlayerSoundTests {
  /// What each part plays, with its keys in time order.
  static func parts(_ abc: String, _ options: EngineOptions = EngineOptions()) throws -> [(instrument: Int, keys: [Int])] {
    let sequencer = AVAudioSequencer()
    try sequencer.load(from: Engine.shared.midi(abc: abc, options: options), options: [])
    return ScorePlayer.parts(of: sequencer, events: try Engine.shared.events(abc: abc, options: options)).map { part in
      var keys: [Int] = []
      part.track.enumerateEvents(in: AVBeatRange(start: 0, length: AVMusicTimeStampEndOfTrack)) { event, _, _ in
        if let note = event as? AVMIDINoteEvent { keys.append(Int(note.key)) }
      }
      return (part.instrument, keys)
    }
  }

  @Test func eachVoicePlaysItsOwnInstrument() throws {
    let parts = try Self.parts(DSLFixtures.instruments.abc)
    #expect(parts.map(\.instrument) == [73, 42])
    #expect(parts.map(\.keys) == [[79, 81, 83, 84], [48, 43]])
  }

  /// A band under a violin: the bass and the chords are one track in the file, and two parts here.
  @Test func theBassAndTheChordsPlayTheirOwn() throws {
    let band = "X:1\nM:3/4\nL:1/4\nQ:1/4=132\n%%MIDI program 40\n%%MIDI bassprog 32\n%%MIDI chordprog 24\n%%MIDI gchord fzczcz\nK:G\n\"G\"G B d|\n"
    for options in [EngineOptions(), EngineOptions(countIn: true)] {
      let parts = try Self.parts(band, options)
      #expect(parts.first { $0.instrument == 40 }?.keys == [67, 71, 74])
      #expect(parts.first { $0.instrument == 32 }?.keys == [43])
      #expect(parts.first { $0.instrument == 24 }?.keys.sorted() == [55, 55, 59, 59, 62, 62])
      #expect(parts.contains { $0.instrument == ScorePlayer.drumKit } == options.countIn)
    }
  }

  @Test func aPercussionVoicePlaysTheDrumKit() throws {
    let abc = "X:1\nM:4/4\nL:1/4\nQ:1/4=120\nK:C\nV:1\nC E G c|\nV:2 clef=perc\n%%MIDI channel 10\nF F F F|\n"
    #expect(try Self.parts(abc).map(\.instrument) == [0, ScorePlayer.drumKit])
  }

  @Test func aMidTuneChangeHappensWhereItIsWritten() throws {
    let parts = try Self.parts("X:1\nM:4/4\nL:1/4\nK:C\nc d e f|\n%%MIDI program 40\ng a b c'|\n")
    #expect(parts.map(\.instrument) == [0, 40] && parts.map(\.keys) == [[72, 74, 76, 77], [79, 81, 83, 84]])
  }

  #if os(macOS)
    /// Streaming from disk is off once an instrument is loaded, and stays off when another is: with it on, Apple's sampler
    /// can read outside its own memory.
    @Test @MainActor func aLoadedSamplerDoesNotStream() throws {
      let sampler = AVAudioUnitSampler()
      for instrument in [0, 48, ScorePlayer.drumKit] {
        ScorePlayer.loadInstrument(instrument, into: sampler)
        var streams: UInt32 = 9
        var size = UInt32(MemoryLayout<UInt32>.size)
        let status = AudioUnitGetProperty(
          sampler.audioUnit, kMusicDeviceProperty_StreamFromDisk, kAudioUnitScope_Global, 0, &streams, &size)
        #expect(status == noErr && streams == 0)
      }
    }
  #endif

  /// Splitting a track loses no note and adds none, and every note finds its instrument, in every example.
  @Test func everyNoteIsKept() throws {
    for (name, score) in DocExamples.all {
      let file = MIDINote.read(try score.toMIDI()).map(\.key).sorted()
      let parts = try Self.parts(score.abc)
      #expect(parts.flatMap(\.keys).sorted() == file, "\(name)")
      let named = Set(try Engine.shared.events(abc: score.abc).map(\.instrument))
      #expect(Set(parts.map(\.instrument)) == named, "\(name)")
    }
  }

  @Test @MainActor func thePlayerLoadsASamplerForEachPart() async throws {
    let player = ScorePlayer()
    try await player.load(abc: DSLFixtures.instruments.abc)
    #expect(player.instruments == [73, 42])
    let bank = try #require(ScorePlayer.soundBank, "the package bundles GeneralUser GS")
    let header = try FileHandle(forReadingFrom: bank).read(upToCount: 12) ?? Data()
    #expect(header.prefix(4) == Data("RIFF".utf8) && header.suffix(4) == Data("sfbk".utf8))
  }

  /// A score, or one voice of it, with nothing but rests used to stop the app.
  @Test @MainActor func restsAlonePlay() async throws {
    #expect(try await Self.peak("X:1\nM:4/4\nL:1/4\nK:C\nz4|z4|\n") == 0)
    #expect(try await Self.peak("X:1\nM:4/4\nL:1/4\nV:1\nV:2\nK:C\n[V:1] z4|z4|\n[V:2] C D E F|C4|\n") > 0)
  }

  /// The loudest a player's own sound gets, rendered without a speaker.
  @MainActor static func peak(_ abc: String) async throws -> Float {
    let player = ScorePlayer(), frames: AVAudioFrameCount = 4096
    let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2))
    try player.audio.enableManualRenderingMode(.offline, format: format, maximumFrameCount: frames)
    try await player.load(abc: abc)
    try player.play()
    let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames))
    var peak: Float = 0
    for _ in 0..<Int(min(player.duration + 0.5, 15) * format.sampleRate / Double(frames)) {
      guard try player.audio.renderOffline(frames, to: buffer) == .success, let data = buffer.floatChannelData else { continue }
      for channel in 0..<2 { for i in 0..<Int(buffer.frameLength) { peak = max(peak, abs(data[channel][i])) } }
    }
    player.stop()
    player.audio.stop()
    return peak
  }

  /// Nothing goes over full scale, down to a very loud piano chord, and a plain scale is still easy to hear.
  @Test @MainActor func theSoundFitsTheOutput() async throws {
    let loud = "X:1\nM:4/4\nL:1/4\nQ:1/4=100\nK:C\n!fff!C E G c|[CEGcegc']4|[C,E,G,CEGceg]4|\n"
    var peaks = [("loud", try await Self.peak(loud)), ("scale", try await Self.peak(ReadMe.tune.abc))]
    for (name, score) in DocExamples.all { peaks.append((name, try await Self.peak(score.abc))) }
    for (name, peak) in peaks { #expect(peak <= 1 && peak > 0.05, "\(name) \(peak)") }
    #expect(peaks[1].1 > 0.5)
  }

  /// A chord name sounds every note it names, not the plain triad.
  @Test(arguments: [("Cadd9", [48, 52, 55, 62]), ("Cm9", [48, 51, 55, 58, 62]), ("Caug", [48, 52, 56])])
  func aChordNameSoundsAllItsNotes(_ name: String, _ keys: [Int]) throws {
    let parts = try Self.parts("X:1\nM:4/4\nL:1/4\nK:C\n\"\(name)\"c4|\n")
    let chords = try #require(parts.last).keys.filter { $0 >= 48 }
    #expect(Set(chords) == Set(keys))
  }

  /// Going back over a repeat, the opening key returns: the first F is natural both times.
  @Test func aRepeatStartsAgainInTheOpeningKey() throws {
    let parts = try Self.parts("X:1\nM:4/4\nL:1/4\nK:C\n|:f4|[K:G]f4:|\n")
    #expect(parts.first?.keys == [77, 78, 77, 78])
  }

  /// A whole-bar rest fills its own bar after a time signature change (abcjs plays the first bar's length).
  @Test func aWholeBarRestLastsItsOwnBar() throws {
    func starts(_ rest: String) throws -> [String] {
      try Engine.shared.events(
        abc: "X:1\nM:4/4\nL:1/4\nK:C\nV:1\nc4|[M:3/4]\(rest)|e3|\nV:2\nC4|[M:3/4]D3|E3|\n", options: EngineOptions()
      ).map { "\($0.pitch)@\($0.start)" }
    }
    #expect(try starts("Z") == starts("z3"))
  }
}
