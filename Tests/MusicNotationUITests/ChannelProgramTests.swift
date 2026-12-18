// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AVFoundation
import MusicNotationEngine
@testable import MusicNotationUI
import Testing

/// The player gives each MIDI channel its own sampler with the program abcjs's file puts on that channel. No sound
/// is checked, only which program each channel loads.
@Suite struct ChannelProgramTests {
  static func routing(_ midi: Data) throws -> (trackChannels: [UInt8], programs: [UInt8: UInt8]) {
    let sequencer = AVAudioSequencer()
    try sequencer.load(from: midi, options: [])
    return ScorePlayer.channels(of: sequencer)
  }

  /// abcjs writes both voices' program changes on channel 0, so channel 0 plays the last one (the cello, 42) and
  /// channel 1 keeps program 0 (piano). Docs/KNOWN-ABCJS-ISSUES.md says what this sounds like.
  @Test func programsGoToTheChannelTheyAreWrittenOn() throws {
    let routing = try Self.routing(DSLFixtures.instruments.toMIDI())
    #expect(routing.programs == [0: 42, 1: 0])
    #expect(Set(routing.trackChannels).isSuperset(of: [0, 1]))
  }

  @Test func oneVoiceGetsItsInstrument() throws {
    let flute = Score { Voice("1") { Measure { Note(.c); Note(.d); Note(.e); Note(.f) } }.instrument(.flute) }
    #expect(try Self.routing(flute.toMIDI()).programs == [0: 73])
  }

  /// A percussion voice and the count-in sound on channel 10 (9 from 0), which loads the drum kit.
  @Test func drumsAndTheCountInUseTheDrumChannel() throws {
    let abc = "X:1\nM:4/4\nL:1/4\nQ:1/4=120\nK:C\nV:1\nC E G c|\nV:2 clef=perc\n%%MIDI channel 10\nF F F F|\n"
    let routing = try Self.routing(Engine.shared.midi(abc: abc, options: EngineOptions(countIn: true)))
    #expect(routing.programs[ScorePlayer.drumChannel] != nil)
    #expect(routing.trackChannels.contains(ScorePlayer.drumChannel))
  }

  @Test @MainActor func thePlayerLoadsASamplerPerChannel() async throws {
    let player = ScorePlayer()
    try await player.load(abc: DSLFixtures.instruments.abc)
    #expect(player.programs == [0: 42, 1: 0])
    let bank = try #require(ScorePlayer.soundBank, "the package bundles GeneralUser GS")
    let header = try FileHandle(forReadingFrom: bank).read(upToCount: 12) ?? Data()
    #expect(header.prefix(4) == Data("RIFF".utf8) && header.suffix(4) == Data("sfbk".utf8))
  }
}
