// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import CoreText
import Foundation

/// The fonts of a score's text: the one place that turns an engine font name into a font, for measuring and drawing.
package enum TextFont {
  /// `family` if it is installed, else abcjs's own serif or sans serif.
  package static func make(_ family: String, size: CGFloat, bold: Bool, italic: Bool) -> CTFont {
    let name = installed(family) ?? (isSans(family) ? "Helvetica" : "Times New Roman")
    let base = CTFontCreateWithName(name as CFString, size, nil)
    var traits: CTFontSymbolicTraits = []
    if bold { traits.insert(.traitBold) }
    if italic { traits.insert(.traitItalic) }
    guard !traits.isEmpty else { return base }
    return CTFontCreateCopyWithSymbolicTraits(base, size, nil, traits, traits) ?? base
  }

  /// The installed family of this name (ABC may write its spaces as hyphens), or nil. abcjs's own names are not looked up.
  package static func installed(_ family: String) -> String? {
    // The engine measures a name of several words with its quotes on.
    let family = family.replacingOccurrences(of: "\"", with: "")
    guard !isStandard(family) else { return nil }
    let spaced = family.replacingOccurrences(of: "-", with: " ")
    // Core Text answers for any name, so the font it gives has to be asked its own.
    return [family, spaced].first { CTFontCopyFamilyName(CTFontCreateWithName($0 as CFString, 0, nil)) as String == $0 }
  }

  /// Whether abcjs's tables have this font's widths: its own serif and sans serif, by any of their names.
  package static func isStandard(_ family: String) -> Bool {
    standard.contains(family.lowercased().replacingOccurrences(of: "-", with: " "))
  }

  private static let standard: Set<String> = ["*", "", "times", "times new roman", "serif", "helvetica", "arial", "sans serif"]

  private static func isSans(_ family: String) -> Bool {
    let name = family.lowercased()
    return name.contains("sans") || name.contains("arial") || name.contains("helvetica")
  }

  /// Whether a tune sets some text in a font abcjs's tables don't have.
  static func isNamed(in abc: String) -> Bool {
    abc.split(whereSeparator: \.isNewline).contains { line in
      let words = line.split(separator: " ", maxSplits: 1)
      guard words.count == 2, words[0].hasPrefix("%%"), words[0].hasSuffix("font"), let first = words[1].first, !first.isNumber else { return false }
      let family = first == "\"" ? words[1].dropFirst().prefix { $0 != "\"" } : words[1].prefix { $0 != " " }
      return !isStandard(String(family))
    }
  }

  /// The size a browser's `getBBox` gives a text: its widest line, and its lines 1.2 times the size apart.
  static func size(_ text: String, _ font: CTFont) -> CGSize {
    let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
    let widths = lines.map {
      let line = NSAttributedString(string: String($0), attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
      return CTLineGetTypographicBounds(CTLineCreateWithAttributedString(line), nil, nil, nil)
    }
    let height = CTFontGetAscent(font) + CTFontGetDescent(font) + CGFloat(lines.count - 1) * 1.2 * CTFontGetSize(font)
    return CGSize(width: widths.max() ?? 0, height: height)
  }
}
