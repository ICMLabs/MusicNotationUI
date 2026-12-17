// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Score-wide layout settings, written as the `%%` formatting lines abcts reads in its abcjs-strict mode.

/// A score setting: `Setting(.staffWidth(500))`, `Setting(.barNumbers(.everyLine))`. Put it in a `Score` beside the
/// music.
public struct Setting: HeaderComponent, Hashable {
  /// What the setting sets.
  public let kind: Kind

  /// Creates a setting.
  public init(_ kind: Kind) { self.kind = kind }
}

public extension Setting {
  /// The settings the open edition writes. Lengths are points at scale 1.
  enum Kind: Sendable, Hashable {
    /// Space above the music (`%%topmargin`).
    case topMargin(Double)
    /// Space below the music (`%%botmargin`).
    case bottomMargin(Double)
    /// Space left of the music (`%%leftmargin`).
    case leftMargin(Double)
    /// The width of the staves (`%%staffwidth`).
    case staffWidth(Double)
    /// The size of everything, 1 as is (`%%scale`).
    case scale(Double)
    /// Which bars get a number (`%%measurenb`).
    case barNumbers(BarNumbering)
    /// Measures per line of music, instead of four.
    case barsPerLine(Int)
    /// Whether the tempo is printed above the music (`%%printtempo`); it plays either way.
    case showsTempo(Bool = true)
    /// The title's font. abcts draws the size; the family, weight and style are drawn in its own serif.
    case titleFont(FontSpec)
    /// The subtitle's font (size only, as for ``titleFont(_:)``).
    case subtitleFont(FontSpec)
    /// The composer's font (size only).
    case composerFont(FontSpec)
    /// The tempo's font (size only).
    case tempoFont(FontSpec)
    /// The words' font, for ``Verses`` (size only).
    case wordsFont(FontSpec)
    /// The lyrics' font (size only).
    case lyricsFont(FontSpec)
    /// The chord symbols' font (size only).
    case chordSymbolFont(FontSpec)
    /// The text annotations' font (size only).
    case annotationFont(FontSpec)
    /// The bar numbers' font (size only).
    case barNumberFont(FontSpec)
  }
}

/// Which bars show their number.
public enum BarNumbering: Sendable, Hashable {
  /// None.
  case none
  /// The first bar of every line after the first.
  case everyLine
  /// Every `n`th bar.
  case every(Int)

  /// Every bar.
  public static var everyBar: BarNumbering { .every(1) }
}

/// A font weight.
public enum FontWeight: String, Sendable, Hashable {
  case normal
  case bold
}

/// A font style.
public enum FontStyle: String, Sendable, Hashable {
  case normal
  case italic
}

/// A font for a ``Setting``.
public struct FontSpec: Sendable, Hashable {
  public var family: String
  /// The size in points.
  public var size: Double
  public var weight: FontWeight
  public var style: FontStyle
  /// Whether the text is drawn in a box.
  public var box: Bool

  public init(family: String, size: Double, weight: FontWeight = .normal, style: FontStyle = .normal,
              box: Bool = false) {
    self.family = family
    self.size = size
    self.weight = weight
    self.style = style
    self.box = box
  }

  /// As ABC writes a font: family (one token), modifiers, size.
  var abc: String {
    let family = self.family.split(whereSeparator: \.isWhitespace).joined(separator: "-")
    let words = [weight == .bold ? "bold" : nil, style == .italic ? "italic" : nil, box ? "box" : nil].compactMap(\.self)
    return ([family.isEmpty ? "Times" : family] + words + [ABCWriter.number(size)]).joined(separator: " ")
  }
}

extension Setting {
  /// The `%%` line, or `nil` for a setting the writer applies itself.
  var line: String? {
    let n = ABCWriter.number
    switch kind {
    case .topMargin(let v): return "%%topmargin \(n(v))"
    case .bottomMargin(let v): return "%%botmargin \(n(v))"
    case .leftMargin(let v): return "%%leftmargin \(n(v))"
    case .staffWidth(let v): return "%%staffwidth \(n(v))"
    case .scale(let v): return "%%scale \(n(v))"
    case .barNumbers(.none): return nil
    case .barNumbers(.everyLine): return "%%measurenb 0"
    case .barNumbers(.every(let k)): return "%%measurenb \(max(k, 1))"
    case .barsPerLine: return nil
    case .showsTempo(let shown): return "%%printtempo \(shown ? 1 : 0)"
    case .titleFont(let f): return "%%titlefont \(f.abc)"
    case .subtitleFont(let f): return "%%subtitlefont \(f.abc)"
    case .composerFont(let f): return "%%composerfont \(f.abc)"
    case .tempoFont(let f): return "%%tempofont \(f.abc)"
    case .wordsFont(let f): return "%%wordsfont \(f.abc)"
    case .lyricsFont(let f): return "%%vocalfont \(f.abc)"
    case .chordSymbolFont(let f): return "%%gchordfont \(f.abc)"
    case .annotationFont(let f): return "%%annotationfont \(f.abc)"
    case .barNumberFont(let f): return "%%measurefont \(f.abc)"
    }
  }
}
