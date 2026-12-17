// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if canImport(AppKit)
  import AppKit
  @testable import MusicNotationUI
  import SwiftUI
  import Testing

  /// What a score inside sees.
  private struct Probe: View {
    let seen: (ScorePlayer?) -> Void
    @Environment(\.highlightingPlayer) private var player
    var body: some View { Color.clear.onAppear { seen(player) } }
  }

  @MainActor @Suite(.serialized) struct ScoreViewModifierTests {
    static func host(_ view: some View, until done: () -> Bool) async throws {
      let window = NSWindow(contentRect: NSRect(x: -6000, y: 0, width: 600, height: 300),
                            styleMask: .borderless, backing: .buffered, defer: false)
      window.contentView = NSHostingView(rootView: view.frame(width: 600, height: 300))
      window.orderFront(nil)
      defer { window.orderOut(nil) }
      for _ in 0..<30 where !done() { try await Task.sleep(for: .milliseconds(100)) }
    }

    @Test func highlightingWorksAfterOtherModifiers() async throws {
      let player = ScorePlayer()
      let tune = Score { Voice { Measure { Note(.c4); Note(.d4) } } }
      _ = ScoreView(score: tune).padding().highlighting(player)
      let direct: ScoreView = ScoreView(score: tune).highlighting(player)
      _ = direct
      var seen: ScorePlayer?
      try await Self.host(Probe { seen = $0 }.padding().highlighting(player)) { seen != nil }
      #expect(seen === player)
    }
  }

@MainActor @Suite struct ScoreViewAccessibilityTests {
  @Test func textFollowsDynamicTypeUpToTheCap() {
    #expect(TileCanvas.textScale(for: .large) == 1)
    #expect(TileCanvas.textScale(for: .xSmall) < 1)
    #expect(TileCanvas.textScale(for: .xxxLarge) > 1.3)
    #expect(TileCanvas.textScale(for: .accessibility5) == TileCanvas.textScale(for: .xxxLarge))
  }
}
@MainActor @Suite struct PlayButtonTests {
  private let tune = Score { Voice { Measure { Note(.c4); Note(.d4) } } }

  @Test func formsCompileAsInPro() {
    let player = ScorePlayer()
    _ = PlayButton(tune)
    _ = PlayButton(tune, player: player, loop: true)
    _ = PlayButton("Loop", systemImage: "repeat", score: tune, loop: true)
    _ = PlayButton(tune) { try await player.play(tune, countIn: true) }
    _ = VStack { ScoreView(score: tune); PlayButton(tune) }.scorePlayer(player)
    #expect(PlayButton.defaultSystemImage == "play.fill")
  }

  @Test func idleReadsPlay() {
    #expect(!PlayButton.isBusy(ScorePlayer(), playing: tune.abc, started: nil))
  }

  @Test func scorePlayerSetsTheButtonsPlayerAndTheHighlight() async throws {
    let player = ScorePlayer()
    var seen: ScorePlayer?
    try await ScoreViewModifierTests.host(Probe { seen = $0 }.scorePlayer(player)) { seen != nil }
    #expect(seen === player)
  }
}
#endif
