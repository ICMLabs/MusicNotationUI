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
  /// The settings this edition has. Lengths are points at scale 1.
  enum Kind: Sendable, Hashable {
    /// Space above the music.
    case topMargin(Double)
    /// Space below the music.
    case bottomMargin(Double)
    /// Space left of the music.
    case leftMargin(Double)
    /// The width of the staves.
    case staffWidth(Double)
    /// The size of everything, 1 as is.
    case scaleEffect(Double)
    /// Which bars get a number.
    case barNumbers(BarNumbering)
    /// Measures per line of music, instead of four.
    case barsPerLine(Int)
    /// Whether the tempo is printed above the music; it plays either way.
    case showsTempo(Bool = true)
    /// The font of one kind of text in the score: `Setting(.font(FontSpec(family: "Times", size: 24), for: .title))`.
    /// ``Score/font(_:for:)-(_,ScoreText...)`` sets the same thing for several kinds at once.
    case font(FontSpec, for: ScoreText)
  }
}

/// The kinds of text in a score: what ``Score/font(_:for:)-(_,ScoreText...)`` and `Setting(.font(_:for:))` set the font of.
public enum ScoreText: Sendable, Hashable, CaseIterable {
  /// The title (``Title``).
  case title
  /// The subtitles (``Subtitle``).
  case subtitle
  /// The composer (``Composer``).
  case composer
  /// The tempo marking above the first staff.
  case tempo
  /// The lyrics under the notes (``Lyrics``).
  case lyrics
  /// The verses printed after the music (``Verses``).
  case verses
  /// Chord symbols above the staff, such as `Am7`.
  case chordSymbols
  /// Text annotations attached to notes.
  case annotations
  /// Bar numbers.
  case barNumbers

  /// The `%%` font line's name for this kind of text.
  var directiveName: String {
    switch self {
    case .title: "titlefont"
    case .subtitle: "subtitlefont"
    case .composer: "composerfont"
    case .tempo: "tempofont"
    case .lyrics: "vocalfont"
    case .verses: "wordsfont"
    case .chordSymbols: "gchordfont"
    case .annotations: "annotationfont"
    case .barNumbers: "measurefont"
    }
  }
}

public extension Score {
  /// This score with `font` for the given kinds of text, or for all of them when none are given:
  /// `.font(FontSpec(family: "Times", size: 12), for: .lyrics, .composer)`. As in SwiftUI, a font set inside wins:
  /// a `Setting(.font(…, for: .title))` in the score keeps its own.
  func font(_ font: FontSpec, for texts: ScoreText...) -> Score { self.font(font, for: texts.isEmpty ? ScoreText.allCases : texts) }

  /// The same with the kinds of text in an array: `.font(font, for: chosen)`. An empty one changes nothing.
  func font(_ font: FontSpec, for texts: [ScoreText]) -> Score {
    let own = Set(components.compactMap { component -> ScoreText? in
      if let setting = component as? Setting, case let .font(_, text) = setting.kind { text } else { nil }
    })
    let added = texts.filter { !own.contains($0) }
    return Score(components: added.map { Setting(.font(font, for: $0)) } + components)
  }

  /// This score with the font family named `family` for the given kinds of text, or all of them:
  /// `.font("Georgia")`, `.font("Georgia", size: 20, for: .title)`. Each text keeps its own size unless `size` gives one.
  ///
  /// Any installed family will do (``FontSpec/installedFamilies``), as will one the app brings: list its file in the app's
  /// Info.plist. For one that isn't there the usual font is drawn, and ``diagnostics`` says so.
  /// - Parameters:
  ///   - family: The family's name, such as "Georgia"; nil, as ``ScoreFontPicker`` gives for the usual fonts, changes nothing.
  ///   - size: The size, in points; 0 (the default) for each text's own.
  ///   - texts: The kinds of text; all of them when none are given.
  func font(_ family: String?, size: Double = 0, for texts: ScoreText...) -> Score {
    font(family, size: size, for: texts.isEmpty ? ScoreText.allCases : texts)
  }

  /// The same with the kinds of text in an array. An empty one changes nothing.
  func font(_ family: String?, size: Double = 0, for texts: [ScoreText]) -> Score {
    family.map { font(FontSpec(family: $0, size: size), for: texts) } ?? self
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
  /// The font family's name, such as "Times New Roman": one of ``installedFamilies``. The usual font is drawn for one that
  /// isn't, and ``Score/diagnostics`` says so.
  public var family: String
  /// The size in points; 0 for the text's own.
  public var size: Double
  public var weight: FontWeight
  public var style: FontStyle
  /// Whether the text is drawn in a box.
  public var isBoxed: Bool

  public init(family: String, size: Double, weight: FontWeight = .normal, style: FontStyle = .normal,
              isBoxed: Bool = false) {
    self.family = family
    self.size = size
    self.weight = weight
    self.style = style
    self.isBoxed = isBoxed
  }

  /// A typeface at each text's own size.
  public init(family: String, weight: FontWeight = .normal, style: FontStyle = .normal, isBoxed: Bool = false) {
    self.init(family: family, size: 0, weight: weight, style: style, isBoxed: isBoxed)
  }

  /// As ABC writes a font: family (in quotes when it has several words), modifiers, size.
  var abc: String {
    let name = self.family.replacingOccurrences(of: "\"", with: "").split(whereSeparator: \.isWhitespace).joined(separator: " ")
    let family = name.contains(" ") ? "\"\(name)\"" : name
    let words = [weight == .bold ? "bold" : nil, style == .italic ? "italic" : nil, isBoxed ? "box" : nil].compactMap(\.self)
    return ([family.isEmpty ? "Times" : family] + words + (size > 0 ? [ABCWriter.number(size)] : [])).joined(separator: " ")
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
    case .scaleEffect(let v): return "%%scale \(n(v))"
    case .barNumbers(.none): return nil
    case .barNumbers(.everyLine): return "%%measurenb 0"
    case .barNumbers(.every(let k)): return "%%measurenb \(max(k, 1))"
    case .barsPerLine: return nil
    case .showsTempo(let shown): return "%%printtempo \(shown ? 1 : 0)"
    case .font(let f, let text): return "%%\(text.directiveName) \(f.abc)"
    }
  }
}
