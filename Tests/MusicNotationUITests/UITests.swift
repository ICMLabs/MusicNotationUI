// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import CoreGraphics
import Foundation
import Testing
@testable import AbctsEngine
@testable import MusicNotationUI

let twoSystems = """
X:1
T:Tile Test
M:4/4
L:1/8
K:C
CDEF GABc|cBAG FEDC|CEGc cGEC|C8|
CDEF GABc|cBAG FEDC|CEGc cGEC|C8|]
"""

@Suite struct DrawingTests {
  @Test func parsesEverythingAbctsWrites() async throws {
    let layout = try await ScoreLayout.make(abc: twoSystems)
    let drawing = layout.drawing
    #expect(drawing.ignored.isEmpty, "unread SVG: \(drawing.ignored)")
    #expect(drawing.viewBox.width > 0)
    #expect(drawing.tiles.count == layout.rendering.systems.count)
    #expect(drawing.tiles.count == 2)
    #expect(drawing.tiles.allSatisfy { !$0.items.isEmpty })
    // Tiles cover the page without gaps.
    #expect(drawing.tiles.first?.rect.minY == drawing.viewBox.minY)
    #expect(drawing.tiles.last?.rect.maxY == drawing.viewBox.maxY)
    for (a, b) in zip(drawing.tiles, drawing.tiles.dropFirst()) { #expect(a.rect.maxY == b.rect.minY) }
    // The title is text in the first tile.
    let texts = drawing.tiles[0].items.compactMap { if case .text(let run) = $0 { run.string } else { nil } }
    #expect(texts.contains("Tile Test"))
  }

  /// Item 1 of Docs/BUG-TRIAGE.md: abcjs draws a `%%score {…}` brace about 6 units wide at the page's left edge,
  /// and a bracket inside the page; both must come through the SVG reader whole, with no widening.
  @Test func braceAndBracketAreDrawnInsideThePage() async throws {
    for (group, minWidth) in [("{RH LH}", 4.0), ("[RH LH]", 3.0)] {
      let abc = "X:1\nT:G\nM:4/4\nL:1/4\n%%score \(group)\nV:RH\nV:LH clef=bass\nK:C\n[V:RH] c d e f|\n[V:LH] C, D, E, F,|\n"
      let rendering = try Engine.shared.render(abc: abc)
      let drawing = ScoreDrawing(svg: rendering.svg, systemTops: rendering.systems.map { CGFloat($0.top) })
      #expect(drawing.ignored.isEmpty)
      let boxes = drawing.tiles.flatMap(\.items).compactMap { item -> CGRect? in
        if case .fill(let path) = item { path.boundingBoxOfPath } else { nil }
      }
      let leftmost = try #require(boxes.min { $0.minX < $1.minX })
      #expect(leftmost.minX >= 0 && leftmost.width >= minWidth && leftmost.height > 60, "\(group): \(leftmost)")
    }
  }

  /// Items 6 and 9: abcjs writes each further line of a `%%begintext` block and each further `w:` verse as a
  /// `<tspan dy="1.2em">`; every one becomes a run, a line lower than the one before.
  @Test func everyTspanIsALine() {
    let svg = """
      <svg width="100" height="100"><text font-size="20" x="5" y="30"><tspan x="5">one</tspan>\
      <tspan x="5" dy="1.2em">two</tspan><tspan x="5" dy="1.2em">three</tspan></text></svg>
      """
    let runs = ScoreDrawing(svg: svg).tiles.flatMap(\.items).compactMap { item -> ScoreDrawing.TextRun? in
      if case .text(let run) = item { run } else { nil }
    }
    #expect(runs.map(\.string) == ["one", "two", "three"])
    #expect(runs.map(\.origin.y) == [30, 54, 78])
  }

  /// abcjs's `<svg fill stroke>` inherit: a hairpin with `stroke` and no fill is a stroked outline; `stroke="none"`
  /// on a group turns the pen off for everything in it.
  @Test func paintInherits() {
    let svg = """
      <svg width="100" height="100" fill="currentColor" stroke="currentColor"><g stroke="none"><path d="M0 0L5 5"/></g>\
      <path d="M0 0L5 5" fill="none" stroke="currentColor"/></svg>
      """
    let kinds = ScoreDrawing(svg: svg).tiles.flatMap(\.items).map { item in
      switch item { case .fill: "fill"; case .stroke(_, let w): "stroke \(w)"; case .text: "text" }
    }
    #expect(kinds == ["fill", "stroke 1.0"])
  }

  @Test func pathData() {
    let box = ScoreDrawing.path("M 1 2 l 10 0 l 0 5 z m 20 0 c 1 1 2 2 3e0 3 L 0 0").boundingBoxOfPath
    #expect(box == CGRect(x: 0, y: 0, width: 24, height: 7))
    let relative = ScoreDrawing.path("M10 10h5v5H10z").boundingBoxOfPath
    #expect(relative == CGRect(x: 10, y: 10, width: 5, height: 5))
    // `s` mirrors the previous control point; `q` is a quadratic.
    let smooth = ScoreDrawing.path("M0 0c0 10 10 10 10 0s10 -10 10 0q5 5 10 0").currentPoint
    #expect(smooth == CGPoint(x: 30, y: 0))
  }

  @Test func transforms() {
    let t = ScoreDrawing.transform("translate(10,20) scale(2)")
    #expect(CGPoint(x: 1, y: 1).applying(t) == CGPoint(x: 12, y: 22))
  }

  @Test func accessibilityLabel() {
    #expect(ScoreView.accessibilityLabel(abc: twoSystems) == "Sheet music: Tile Test")
    #expect(ScoreView.accessibilityLabel(abc: "X:1\nK:C\nC") == "Sheet music")
  }

  @MainActor @Test func pdfIsVector() async throws {
    let data = try ScoreExport.pdf(abc: twoSystems)
    #expect(data.count > 1_000)
    #expect(data.prefix(4) == Data("%PDF".utf8))
    // Paths and text, not a picture of them.
    #expect(!String(decoding: data, as: UTF8.self).contains("/Subtype /Image"))
    let doc = try #require(CGPDFDocument(CGDataProvider(data: data as CFData)!))
    #expect(doc.numberOfPages == 1)
    let page = try #require(doc.page(at: 1))
    #expect(page.getBoxRect(.mediaBox).width > 500)
  }

  @Test func exportsSVGAndMIDI() async throws {
    #expect(try ScoreExport.svg(abc: twoSystems).hasPrefix("<svg"))
    #expect(try ScoreExport.midi(abc: twoSystems).prefix(4) == Data("MThd".utf8))
  }
}

@Suite struct PlayerTests {
  @Test func soundingNotes() {
    func note(_ ms: [Double], _ d: Double, rest: Bool = false) -> NoteBox {
      NoteBox(x: 0, y: 0, w: 1, h: 1, system: 0, staff: 0, voice: 0, startChar: 0, endChar: 1, ms: ms, durationMs: d, rest: rest)
    }
    let notes = [note([0, 1000], 250), note([250], 250), note([0], 500, rest: true)]
    #expect(ScorePlayer.notes(notes, soundingAt: 0) == [notes[0]])
    #expect(ScorePlayer.notes(notes, soundingAt: 300) == [notes[1]])
    #expect(ScorePlayer.notes(notes, soundingAt: 1100) == [notes[0]])
    #expect(ScorePlayer.notes(notes, soundingAt: 600).isEmpty)
  }

  @MainActor @Test func loadsIntoTheSequencer() async throws {
    let player = ScorePlayer()
    try await player.load(abc: twoSystems)
    #expect(!player.isPlaying)
  }
}

@Suite struct HighlightingTests {
  /// The player's sounding notes light only the view that draws the tune it plays, drawn the same way.
  @MainActor @Test func lightsOnlyTheScoreBeingPlayed() async throws {
    let player = ScorePlayer()
    try await player.load(abc: twoSystems)
    let note = try #require(try await ScoreLayout.make(abc: twoSystems).rendering.notes.first)
    let mine = LayoutCache.Key(abc: twoSystems, options: EngineOptions())
    func lit(_ shown: LayoutCache.Key) -> [NoteBox] {
      ScoreView.lit([note], playing: player.loaded, shown: shown, drawn: [note])
    }
    #expect(lit(mine) == [note])
    #expect(lit(LayoutCache.Key(abc: twoSystems + "\n", options: EngineOptions())).isEmpty)
  }

  /// A transposed drawing has other boxes: every sounding note finds its own there, in every fixture.
  @Test(arguments: DSLFixtureTests.names) func lightsATransposedDrawing(_ name: String) throws {
    let abc = DSLFixtureTests.score(name).abc, options = EngineOptions(transpose: 2)
    let plain = try Engine.shared.render(abc: abc).notes, moved = try Engine.shared.render(abc: abc, options: options).notes
    #expect(plain.count == moved.count)
    let playing = LayoutCache.Key(abc: abc, options: EngineOptions()), shown = LayoutCache.Key(abc: abc, options: options)
    for (a, b) in zip(plain, moved) {
      #expect(ScoreView.lit([a], playing: playing, shown: shown, drawn: moved) == [b])
      #expect(a.ms == b.ms)
    }
  }
}
