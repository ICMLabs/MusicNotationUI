// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// One Roman-numeral figure read in a major or minor key: its root, quality, inversion and notes. Used by the DSL's
/// `Progression`.
///
/// Upper case is major and lower case minor; `°` (or `o`) diminished, `ø` half-diminished, `+` augmented; `7` adds a
/// seventh (dominant on an upper-case numeral, `maj7` or `M7` a major one); `6` and `64` invert a triad and `65`,
/// `43`, `42` (or `2`) a seventh chord; a leading `♭`/`b` or `♯`/`#` moves the root; `N6` is the Neapolitan (`N` alone in root position); `V/V`
/// is an applied chord; `add6` adds a sixth. In minor, a chord with a minor third on the 6th or 7th degree stands
/// on the raised note (`vii°` on the leading tone). Augmented-sixth chords are not read.
package struct RomanFigure: Sendable {
  /// The root's name.
  package let root: NoteName
  /// The chord's quality.
  package let quality: ChordQuality
  /// 0 for root position, 1 for first inversion, and so on.
  package let inversion: Int
  /// The notes in close position from the octave above middle C, lowest first.
  package let pitches: [Pitch]

  /// The chord symbol, with a slash bass for an inversion: `"G7"`, `"C/E"`.
  package var symbol: String {
    root.asciiName + quality.symbol + (inversion == 0 ? "" : "/" + pitches[0].noteName.asciiName)
  }

  /// The figure in `key`; `nil` when it isn't a figure this reads, or `key` is modal or custom.
  package init?(_ figure: String, in key: KeySignature) {
    switch key {
    case .modal, .custom: return nil
    default: break
    }
    guard let parsed = Self.parse(Substring(figure), Frame(tonic: key.tonic, isMinor: key.mode == .aeolian))
    else { return nil }
    self = parsed
  }

  private init(root: NoteName, quality: ChordQuality, inversion: Int) {
    let start = root.pitch(octave: 0)
    var tones = quality.spelling.map { start + $0 }
    for i in 0..<min(inversion, tones.count - 1) { tones[i] = tones[i] + Interval.octave }
    self.root = root
    self.quality = quality
    self.inversion = inversion
    pitches = tones.sorted()
  }

  private static func parse(_ text: Substring, _ frame: Frame) -> RomanFigure? {
    // A slash before a digit belongs to a figure such as 6/4 written with a slash; any other slash applies a chord.
    if let slash = text.firstIndex(where: { $0 == "/" }),
       !(text[text.index(after: slash)...].first?.isNumber ?? true) {
      guard let target = parse(text[text.index(after: slash)...], frame),
            target.quality.spelling.contains(Interval.perfectFifth)
      else { return nil }
      return parseSingle(text[..<slash], Frame(tonic: target.root, isMinor: target.quality.hasMinorThird))
    }
    return parseSingle(text, frame)
  }

  private static func parseSingle(_ text: Substring, _ frame: Frame) -> RomanFigure? {
    var rest = text
    var degree: Int, shift = 0, upper: Bool
    if rest.first == "N" {
      (degree, shift, upper) = (2, -1, true)
      rest = rest.dropFirst()
      guard triadFigures.contains(String(rest)) else { return nil }
    } else {
      while let c = rest.first, "♭b♯#".contains(c) {
        shift += "♭b".contains(c) ? -1 : 1
        rest = rest.dropFirst()
      }
      guard let index = numerals.indices.reversed().first(where: { i in
        rest.hasPrefix(numerals[i]) || rest.hasPrefix(numerals[i].lowercased())
      }) else { return nil }
      (degree, upper) = (index + 1, rest.hasPrefix(numerals[index]))
      rest = rest.dropFirst(numerals[index].count)
    }
    guard let (quality, inversion) = Self.quality(rest, upper: upper) else { return nil }
    let root = frame.reference(degree: degree, minorThird: quality.hasMinorThird)
    return RomanFigure(root: NoteName(letter: root.letter, accidental: root.accidental + shift), quality: quality,
                       inversion: inversion)
  }

  private static let numerals = ["I", "II", "III", "IV", "V", "VI", "VII"]
  private static let triadFigures = ["", "6", "64"]
  private static let seventhFigures = ["7", "65", "43", "42"]
  private static let augmentedSeventh = ChordQuality("aug7", "augmented seventh", [(1, 0), (3, 4), (5, 8), (7, 10)])

  /// The quality and inversion a figure's marks and numbers give.
  private static func quality(_ text: Substring, upper: Bool) -> (ChordQuality, Int)? {
    var rest = text
    var mark = ""
    for m in ["maj", "°", "o", "ø", "+", "M"] where rest.hasPrefix(m) {
      mark = m
      rest = rest.dropFirst(m.count)
      break
    }
    let figure = String(rest)
    if figure == "2" { return quality(Substring(text.dropLast() + "42"), upper: upper) }
    if let inversion = seventhFigures.firstIndex(of: figure) {
      let quality: ChordQuality? = switch mark {
      case "°", "o": .dim7
      case "ø": .halfDim7
      case "+": upper ? augmentedSeventh : nil
      case "maj", "M": upper ? .maj7 : .minMaj7
      default: upper ? .dom7 : .min7
      }
      return quality.map { ($0, inversion) }
    }
    if let inversion = triadFigures.firstIndex(of: figure) {
      let quality: ChordQuality? = switch mark {
      case "°", "o": .dim
      case "ø": figure.isEmpty ? .halfDim7 : nil
      case "+": upper ? .aug : nil
      case "": upper ? .major : .minor
      default: nil
      }
      return quality.map { ($0, inversion) }
    }
    guard mark.isEmpty, figure == "add6" else { return nil }
    return (upper ? .six : .minor6, 0)
  }
}

extension ChordQuality {
  /// Whether the third above the root is minor (minor, diminished and half-diminished chords).
  var hasMinorThird: Bool { spelling.contains(Interval.minorThird) }
}

/// The key a figure is read in: its tonic and whether it is minor.
private struct Frame {
  let tonic: NoteName
  let isMinor: Bool

  /// The root a numeral names: the scale degree, raised in minor on degrees 6 and 7 under a minor-third chord.
  func reference(degree: Int, minorThird: Bool) -> NoteName {
    let note = tonic + (isMinor ? Mode.aeolian : Mode.ionian).intervals[degree - 1]
    let raised = isMinor && minorThird && (degree == 6 || degree == 7)
    return NoteName(letter: note.letter, accidental: note.accidental + (raised ? 1 : 0))
  }
}

extension KeySignature {
  /// What the signature does to `step`: +1 sharp, −1 flat, 0 for a letter it leaves alone (and for a custom key).
  package func alteration(of step: Step) -> Int {
    guard let fifths else { return 0 }
    let order: [Step] = fifths >= 0 ? [.f, .c, .g, .d, .a, .e, .b] : [.b, .e, .a, .d, .g, .c, .f]
    guard let place = order.firstIndex(of: step), place < abs(fifths) else { return 0 }
    return fifths >= 0 ? 1 : -1
  }
}
