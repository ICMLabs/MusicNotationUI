// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if canImport(AppKit)
  import AbctsEngine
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

    /// A drawing that finishes late doesn't replace the one after it, and a tune that can't be drawn leaves nothing up.
    @Test func theViewShowsItsLatestScore() async throws {
      func tune(bars: Int) -> String {
        Score { Title("Latest"); Voice { for _ in 0..<bars { Measure { Notes(.c4, .d4, .e4, .f4).eighth } } } }.abc
      }
      let long = tune(bars: 400), short = tune(bars: 1)
      let window = NSWindow(contentRect: NSRect(x: -6000, y: 0, width: 600, height: 300),
                            styleMask: .borderless, backing: .buffered, defer: false)
      func view(_ abc: String) -> some View { ScoreView(abc: abc).frame(width: 600).fixedSize() }
      let host = NSHostingView(rootView: view(short))
      window.contentView = host
      window.orderFront(nil)
      defer { window.orderOut(nil) }
      func height(where done: (CGFloat) -> Bool) async throws -> CGFloat {
        for _ in 0..<100 where !done(host.fittingSize.height) { try await Task.sleep(for: .milliseconds(50)) }
        return host.fittingSize.height
      }
      let drawn = try await height { $0 > 60 }
      #expect(drawn > 60)

      host.rootView = view(long)
      try await Task.sleep(for: .milliseconds(50))   // the long one is being drawn
      host.rootView = view(short)
      let key = LayoutCache.Key(abc: long, options: EngineOptions())
      for _ in 0..<200 where await LayoutCache.shared.value(for: key) == nil { try await Task.sleep(for: .milliseconds(50)) }
      #expect(await LayoutCache.shared.value(for: key) != nil)
      try await Task.sleep(for: .milliseconds(200))
      #expect(host.fittingSize.height == drawn)

      let broken = "X:1\n%%titlefont a<b 20\nT:x\nK:C\nC|\n"   // the font's name makes an SVG that can't be read
      await #expect(throws: EngineError.badOutput) { try await ScoreLayout.make(abc: broken) }
      host.rootView = view(broken)
      let failed = try await height { $0 < 60 }
      #expect(failed < 60)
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
