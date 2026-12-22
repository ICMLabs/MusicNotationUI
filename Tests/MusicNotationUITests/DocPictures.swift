// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// The documentation's pictures of the examples in DocExamples.swift. To redraw them after changing an example or the
// drawing:
//
//   MNUI_DOC_PICTURES=1 swift test --filter DocPicturesTests
//
// Each example gets `doc-<name>@2x.png` (dark ink) and `doc-<name>~dark@2x.png` (light ink), on a clear background.

#if os(macOS)
import Foundation
import MusicNotationUI
import SwiftUI
import Testing

@Suite struct DocPicturesTests {
  static let resources = DocExamplesTests.catalog.appendingPathComponent("Resources")
  /// The pictures' width in points, near the width of DocC's text column.
  static let width: CGFloat = 640
  /// The README's picture, beside its code.
  static let readmeWidth: CGFloat = 420

  @MainActor @Test(.enabled(if: ProcessInfo.processInfo.environment["MNUI_DOC_PICTURES"] == "1"))
  func drawPictures() async throws {
    try FileManager.default.createDirectory(at: Self.resources, withIntermediateDirectories: true)
    for (name, score) in DocExamples.all {
      try await draw(score, width: Self.width) { Self.resources.appendingPathComponent("doc-\(name)\($0)@2x.png") }
    }
    let readme = DocExamplesTests.root.appendingPathComponent("Docs/Images")
    try await draw(ReadMe.tune, width: Self.readmeWidth) { readme.appendingPathComponent("scale\($0).png") }
  }

  /// Draws `score` in dark ink, and in light ink for dark mode.
  @MainActor private func draw(_ score: Score, width: CGFloat, to file: (_ suffix: String) -> URL) async throws {
    let layout = try await ScoreLayout.make(abc: score.abc)
    for (suffix, ink) in [("", Color.black), ("~dark", Color.white)] {
      let view = ScoreTiles(drawing: layout.drawing, lazy: false).foregroundStyle(ink).frame(width: width)
      let renderer = ImageRenderer(content: view)
      renderer.scale = 2
      let image = try #require(renderer.nsImage?.cgImage(forProposedRect: nil, context: nil, hints: nil))
      let png = try #require(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
      try png.write(to: file(suffix))
    }
  }

  /// Every picture an article shows exists, in both inks.
  @Test func articlePicturesExist() throws {
    let articles = try FileManager.default.contentsOfDirectory(at: DocExamplesTests.catalog, includingPropertiesForKeys: nil)
      .filter { $0.pathExtension == "md" }
    var shown = 0
    for article in articles {
      let text = try String(contentsOf: article, encoding: .utf8)
      for match in text.matches(of: /!\[[^\]]*\]\((doc-[A-Za-z]+)\)/) {
        shown += 1
        for suffix in ["", "~dark"] {
          let file = Self.resources.appendingPathComponent("\(match.1)\(suffix)@2x.png")
          #expect(FileManager.default.fileExists(atPath: file.path), "\(article.lastPathComponent): no \(file.lastPathComponent)")
        }
      }
    }
    #expect(shown > 0)
  }
}
#endif
