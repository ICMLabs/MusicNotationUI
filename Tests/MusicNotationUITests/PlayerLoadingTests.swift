// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AVFoundation
@testable import MusicNotationUI
import MusicTheoryCore
import Testing

// Inside the other sound tests, so one test at a time uses the audio system: it stops the process otherwise.
extension PlayerSoundTests {
  /// What stop, pause, mute and a second play do to a score that is still loading. Rendered without a speaker.
  @Suite @MainActor struct PlayerLoadingTests {
    let player = ScorePlayer()

    init() throws {
      let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2))
      try player.audio.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4096)
    }

    /// A score long enough to still be loading when the test goes on; `title` keeps it out of the drawing cache.
    static func score(_ title: String) -> Score {
      Score {
        Title(title)
        Voice("Violin 1") { for _ in 0..<40 { Measure { Notes(.c4, .d4, .e4, .f4).quarter } } }.instrument(.violin)
        Voice("Cello") { for _ in 0..<40 { Measure { Notes(.c3, .d3, .e3, .f3).quarter } } }.instrument(.cello)
      }
    }

    /// A play that has started loading `score` and waits for its drawing.
    private func loading(_ score: Score) async -> Task<Void, any Error> {
      let before = player.generation
      let task = Task { try await player.play(score) }
      while player.generation == before { await Task.yield() }
      return task
    }

    @Test func stopCallsOffALoad() async throws {
      let play = await loading(Self.score("stop"))
      player.stop()
      await #expect(throws: CancellationError.self) { try await play.value }
      #expect(!player.isPlaying)
    }

    @Test func aCancelledTaskDoesNotStartTheMusic() async throws {
      let play = await loading(Self.score("cancel"))
      play.cancel()
      await #expect(throws: CancellationError.self) { try await play.value }
      #expect(!player.isPlaying)
    }

    @Test func pauseHoldsALoadAtItsStart() async throws {
      let play = await loading(Self.score("pause"))
      player.pause()
      try await play.value
      #expect(player.isPlaying && player.isPaused && player.position == 0 && !player.audio.isRunning)
      player.resume()
      #expect(player.isPlaying && !player.isPaused && player.audio.isRunning)
      player.stop()
    }

    @Test func theSecondOfTwoPlaysWins() async throws {
      let first = await loading(Self.score("first")), second = await loading(Self.score("second"))
      await #expect(throws: CancellationError.self) { try await first.value }
      try await second.value
      #expect(player.isPlaying && player.loaded?.abc == Self.score("second").abc)
      // One clock runs: a second would take the pause for the end and go back to the start.
      player.pause()
      try await Task.sleep(for: .milliseconds(100))
      #expect(player.isPlaying && player.isPaused)
      player.stop()
    }

    @Test func aMuteSetWhileLoadingCounts() async throws {
      let play = await loading(Self.score("mute"))
      player.mutedVoices = ["Violin 1"]
      try await play.value
      #expect(player.instruments == [InstrumentSound.cello.rawValue])
      player.soloedVoices = ["Violin 1"]
      await player.remixing?.value
      #expect(player.instruments == [InstrumentSound.violin.rawValue])
      player.stop()
    }

    @Test func aVoiceAloneCanBeMuted() async throws {
      let alone = Score { Voice("Melody") { Measure { Notes(.c4, .d4, .e4, .f4).quarter } }.instrument(.violin) }
      player.mutedVoices = ["Melody"]
      try await player.play(alone)
      #expect(player.instruments == [0])   // the stand-in for a score with nothing to play
      player.stop()
    }

    /// The engine stops itself when the output changes; the music waits where it was.
    @Test func aChangeOfOutputPausesInPlace() async throws {
      try await player.play(Self.score("output"))
      let buffer = try #require(AVAudioPCMBuffer(pcmFormat: player.audio.manualRenderingFormat, frameCapacity: 4096))
      for _ in 0..<20 { _ = try player.audio.renderOffline(4096, to: buffer) }
      try await Task.sleep(for: .milliseconds(100))
      let place = player.position
      #expect(place > 0)
      player.audio.stop()
      NotificationCenter.default.post(name: .AVAudioEngineConfigurationChange, object: player.audio)
      try await Task.sleep(for: .milliseconds(100))
      #expect(player.isPlaying && player.isPaused && player.position == place)
      player.resume()
      #expect(!player.isPaused && player.audio.isRunning && player.lastError == nil)
      try await Task.sleep(for: .milliseconds(100))
      #expect(abs(player.position - place) < 100, "\(player.position) \(place)")
      player.stop()
    }

    /// An engine that won't start, as while a phone call holds the sound.
    private final class BusyEngine: AVAudioEngine {
      var isBusy = false
      override func start() throws { if isBusy { throw CocoaError(.featureUnsupported) } else { try super.start() } }
    }

    @Test func aResumeThatFailsStaysPausedAndSaysWhy() async throws {
      let audio = BusyEngine(), player = ScorePlayer(audio: audio)
      try audio.enableManualRenderingMode(.offline, format: self.player.audio.manualRenderingFormat, maximumFrameCount: 4096)
      try await player.play(Self.score("busy"))
      player.pause()
      audio.stop()
      audio.isBusy = true
      player.resume()
      #expect(player.isPlaying && player.isPaused && player.lastError is CocoaError)
      audio.isBusy = false
      player.resume()
      #expect(player.isPlaying && !player.isPaused && player.lastError == nil)
      player.stop()
    }

    /// The main actor goes on while the engine writes a long score's sound.
    @Test func loadingLeavesTheMainActorFree() async throws {
      let score = Self.score("free")
      _ = try await ScoreLayout.make(abc: score.abc)   // drawn already, so only the sound is left to write
      let play = Task { try await player.play(score) }
      var turns = 0
      while !player.isPlaying, turns < 1_000_000 { turns += 1; await Task.yield() }
      #expect(turns > 100)
      try await play.value
      player.stop()
    }
  }
}
