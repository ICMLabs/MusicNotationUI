// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import CoreText
import Foundation
import SwiftUI
import Testing
@testable import AbctsEngine
@testable import MusicNotationUI

/// Text is drawn, spaced and exported in the font a score names.
@Suite struct FontTests {
  static func tune(_ words: String = "won- der- ful morn- ings") -> Score {
    Score {
      Title("Bells"); TimeSignature(4, 4); Tempo(96)
      Voice { Measure { Note(.c4); Note(.d4); Note(.e4); Note(.f4) }; Measure { Note(.g4).whole }; Lyrics(words) }
    }
  }

  static func runs(_ score: Score) -> [ScoreDrawing.TextRun] {
    ScoreDrawing(svg: score.toSVG()).tiles.flatMap(\.items).compactMap { if case .text(let run) = $0 { run } else { nil } }
  }

  static func family(_ name: String) -> String { CTFontCopyFamilyName(TextFont.make(name, size: 12, bold: false, italic: false)) as String }

  @Test func aNameKeepsEachTextsSize() throws {
    let plain = Self.runs(Self.tune()), named = Self.runs(Self.tune().font("Georgia"))
    #expect(!named.isEmpty && named.allSatisfy { $0.family == "Georgia" })
    #expect(named.map(\.size) == plain.map(\.size))
    #expect(Self.tune().font(nil) == Self.tune())
    #expect(try #require(Self.runs(Self.tune().font("Georgia", size: 30, for: .title)).first { $0.string == "Bells" }).size == 40)  // 4/3 px a point
  }

  @Test func theNameIsWrittenAndFoundWhole() {
    let score = Self.tune().font(FontSpec(family: "Gill Sans", size: 20, weight: .bold), for: .title)
    #expect(score.abc.contains("%%titlefont \"Gill Sans\" bold 20"))
    #expect(score.toSVG().contains("font-family=\"Gill Sans\""))
    #expect(Self.family("Gill Sans") == "Gill Sans" && Self.family("Gill-Sans") == "Gill Sans" && Self.family("\"Gill Sans\"") == "Gill Sans")
    #expect(Self.family("Times New Roman") == "Times New Roman" && Self.family("Arial") == "Helvetica" && Self.family("Nope") == "Times New Roman")
  }

  /// Neighboring syllables, each as wide as its own font draws it.
  @Test(arguments: ["Georgia", "American Typewriter", "Courier New"]) func wideLyricsDontRunTogether(_ family: String) {
    let words = ["wonder", "mostful", "mornings", "whomever"]
    let boxes = Self.runs(Self.tune(words.joined(separator: " ")).font(family)).filter { words.contains($0.string) }.map { run in
      let width = TextFont.size(run.string, TextFont.make(run.family, size: run.size, bold: run.bold, italic: run.italic)).width
      return (left: run.origin.x - width * run.anchor, right: run.origin.x + width * (1 - run.anchor))
    }
    #expect(boxes.count == 4)
    for (a, b) in zip(boxes, boxes.dropFirst()) { #expect(a.right <= b.left + 0.5, "\(a) \(b)") }
  }

  /// abcjs's own fonts keep its tables, so those scores stay abcjs's byte for byte, also after one that was measured.
  @Test func abcjssFontsAreNotMeasured() {
    let plain = Self.tune().toSVG()
    _ = Self.tune().font("Georgia").toSVG()
    #expect(Self.tune().toSVG() == plain)
    #expect(!TextFont.isNamed(in: Self.tune().abc) && !TextFont.isNamed(in: "%%titlefont Times-New-Roman 20\n%%vocalfont 14\n%%wordsfont * 12\n%%titlefont \"Arial\" 3"))
    #expect(TextFont.isNamed(in: "%%titlefont \"Gill Sans\" 20"))
  }

  @Test func aMissingFontIsReported() {
    func said(_ score: Score) -> [String] { score.diagnostics.filter { $0.code == .missingFont }.map(\.message) }
    #expect(said(Self.tune().font("Georgia")).isEmpty && said(Self.tune().font(FontSpec(family: "Times", size: 12))).isEmpty)
    #expect(said(Self.tune().font("No Such Font")) == ["No font family named \"No Such Font\" is installed, so the usual font is drawn."])
    #expect(said(Self.tune().font("georgia")).first?.hasSuffix("Its family is \"Georgia\".") == true)
    #expect(FontSpec.installedFamilies.contains("Georgia"))
    #expect(ScoreFontPicker.choices(["A"], with: "B") == ["B", "A"] && ScoreFontPicker.choices(["A"], with: "A") == ["A"])
  }

  @Test func thePDFUsesTheFont() throws {
    let pdf = try #require(Self.tune().font("Georgia").toPDF())
    #expect(pdf.range(of: Data("+Georgia".utf8)) != nil)
  }
}

/// Music signs in SwiftUI text: every one has its picture, its size follows the text, and it has a name.
@Suite @MainActor struct MusicSignTests {
  /// An older `swift build` may copy the asset catalog instead of compiling it, and then there is nothing to draw.
  nonisolated static let hasPictures = Bundle.musicNotationUI.url(forResource: "Assets", withExtension: "car") != nil

  static func size(_ view: some View) -> CGSize {
    let image = ImageRenderer(content: view).cgImage
    return CGSize(width: image?.width ?? 0, height: image?.height ?? 0)
  }

  @Test(.enabled(if: hasPictures), arguments: MusicSign.allCases) func isDrawnAtTheTextsSize(_ sign: MusicSign) {
    let small = Self.size(Image(music: sign).font(.system(size: 20))), large = Self.size(Image(music: sign).font(.system(size: 60)))
    #expect(small.width > 1 && large.width > small.width * 2, "\(sign): \(small), \(large)")
  }

  @Test(.enabled(if: hasPictures)) func standsInALineOfText() {
    #expect(Self.size(Text("Count the \(music: .quarterNote)")).width > Self.size(Text("Count the ")).width)
    #expect(Self.size(Label("Loud", music: .forte)).width > Self.size(Text("Loud")).width)
  }

  @Test func everySignHasAPictureAndTranslatedNames() throws {
    #expect(Set(MusicSign.allCases.map(\.localizedName)).count == MusicSign.allCases.count)
    let resources = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Sources/MusicNotationUI/Resources")
    let catalog = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: resources.appending(path: "Localizable.xcstrings"))) as? [String: Any])
    let strings = try #require(catalog["strings"] as? [String: [String: Any]])
    for sign in MusicSign.allCases {
      #expect(FileManager.default.fileExists(atPath: resources.appending(path: "MusicSigns.xcassets/\(sign.rawValue).symbolset").path))
      let words = strings[sign.localizedName]?["localizations"] as? [String: Any]
      #expect(words?["de"] != nil && words?["fr"] != nil, "\(sign)")
    }
  }
}
