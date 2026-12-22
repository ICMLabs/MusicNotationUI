// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// The documentation's pictures of the examples in DocExamples.swift. To redraw them after changing an example or the
// drawing:
//
//   MNUI_DOC_PICTURES=1 swift test --filter DocPicturesTests
//
// It also redraws the README's pictures; `--filter readmePictures` draws only those.
//
// Each example gets `doc-<name>@2x.png` (dark ink) and `doc-<name>~dark@2x.png` (light ink), on a clear background.

#if os(macOS)
import Foundation
import ImageIO
import MusicNotationUI
import SwiftUI
import Testing
import UniformTypeIdentifiers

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
  }

  /// The README's pictures, still and moving; `--filter readmePictures` draws these alone.
  @MainActor @Test(.enabled(if: ProcessInfo.processInfo.environment["MNUI_DOC_PICTURES"] == "1"))
  func readmePictures() async throws {
    let readme = DocExamplesTests.root.appendingPathComponent("Docs/Images")
    try await draw(ReadMe.tune, width: Self.readmeWidth) { readme.appendingPathComponent("scale\($0).png") }
    try await animate(ReadMe.tune) { readme.appendingPathComponent("scale-playing\($0).gif") }
  }

  /// The moving pictures' paper: GitHub's page in light and dark mode. A GIF has no partly clear pixels.
  static let papers = [("", Color.black, Color.white), ("~dark", Color.white, Color(red: 13 / 255, green: 17 / 255, blue: 23 / 255))]
  /// How long the last frame, with no note lit, stays before the picture starts again, in milliseconds.
  static let rest = 1200.0

  /// Draws `score` as it plays: one frame each time the lit notes change, for as long as they stay lit.
  @MainActor private func animate(_ score: Score, to file: (_ suffix: String) -> URL) async throws {
    let layout = try await ScoreLayout.make(abc: score.abc), notes = layout.rendering.notes
    let times = Set(notes.flatMap { note in note.ms.flatMap { [$0, $0 + note.durationMs] } } + [0]).sorted()
    for (suffix, ink, paper) in Self.papers {
      let target = try #require(CGImageDestinationCreateWithURL(file(suffix) as CFURL, UTType.gif.identifier as CFString, times.count, nil))
      CGImageDestinationSetProperties(target, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
      for (k, time) in times.enumerated() {
        let view = ScoreTiles(drawing: layout.drawing, highlighted: ScorePlayer.notes(notes, soundingAt: time), lazy: false)
          .foregroundStyle(ink).frame(width: Self.readmeWidth).background(paper)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let seconds = (k + 1 < times.count ? times[k + 1] - time : Self.rest) / 1000
        CGImageDestinationAddImage(target, try #require(renderer.cgImage),
                                   [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFUnclampedDelayTime: seconds, kCGImagePropertyGIFDelayTime: seconds]] as CFDictionary)
      }
      #expect(CGImageDestinationFinalize(target))
    }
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
