// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// The seven church modes. Ionian is major; aeolian is natural minor.
public enum Mode: String, Sendable, Codable, Hashable, CaseIterable {
  case ionian, dorian, phrygian, lydian, mixolydian, aeolian, locrian

  /// The intervals of the mode's scale above its tonic, unison first.
  public var intervals: [Interval] {
    let start = Self.allCases.firstIndex(of: self)!
    return (0..<7).map { degree in
      let raw = Self.majorSemitones[(start + degree) % 7] - Self.majorSemitones[start]
      return Interval(number: degree + 1, semitones: (raw + 12) % 12)!
    }
  }

  /// The scale's semitones above its tonic.
  public var semitones: [Int] { intervals.map(\.semitones) }

  /// Whether the third above the tonic is minor (dorian, phrygian, aeolian, locrian).
  public var hasMinorThird: Bool { intervals[2].quality == .minor }

  private static let majorSemitones = [0, 2, 4, 5, 7, 9, 11]
}

/// A key signature: the fifteen major and fifteen minor keys, any mode on a letter, or custom text.
public enum KeySignature: Sendable, Codable, Hashable {
  case cMajor
  case gMajor
  case dMajor
  case aMajor
  case eMajor
  case bMajor
  case fSharpMajor
  case cSharpMajor
  case fMajor
  case bFlatMajor
  case eFlatMajor
  case aFlatMajor
  case dFlatMajor
  case gFlatMajor
  case cFlatMajor
  case aMinor
  case eMinor
  case bMinor
  case fSharpMinor
  case cSharpMinor
  case gSharpMinor
  case dSharpMinor
  case aSharpMinor
  case dMinor
  case gMinor
  case cMinor
  case fMinor
  case bFlatMinor
  case eFlatMinor
  case aFlatMinor
  /// A mode on a natural letter: `.modal(.d, .dorian)`.
  case modal(Step, Mode)
  /// A key written as text, passed through as it is.
  case custom(String)
}

public extension KeySignature {
  /// Sharps (positive) or flats (negative) in the signature; `nil` for a custom key.
  var fifths: Int? {
    switch self {
    case .custom: return nil
    case .modal(let step, let mode):
      let major = Self.fifths(ofMajorTonic: NoteName(step: step))
      return major - Mode.allCases.firstIndex(of: mode).map { Self.modeFifthShift[$0] }!
    default:
      return Self.table.first { $0.key == self }?.fifths
    }
  }

  /// The mode: ionian for a major key, aeolian for a minor one.
  var mode: Mode {
    switch self {
    case .modal(_, let mode): mode
    case .custom: .ionian
    default: Self.table.first { $0.key == self }!.minor ? .aeolian : .ionian
    }
  }

  /// The tonic's name.
  var tonic: NoteName {
    switch self {
    case .modal(let step, _): return NoteName(step: step)
    case .custom: return NoteName(step: .c)
    default:
      let row = Self.table.first { $0.key == self }!
      return Self.tonic(fifths: row.fifths, minor: row.minor)
    }
  }

  /// The key with `fifths` sharps (or flats, negative) in the given mode.
  init(fifths: Int, mode: Mode = .ionian) {
    switch mode {
    case .ionian, .aeolian:
      let minor = mode == .aeolian
      if let row = Self.table.first(where: { $0.fifths == fifths && $0.minor == minor }) {
        self = row.key
      } else {
        self = .custom(Self.tonic(fifths: fifths, minor: minor).asciiName + (minor ? "m" : ""))
      }
    default:
      self.init(tonic: Self.modeTonic(majorTonic: Self.tonic(fifths: fifths, minor: false), mode: mode), mode: mode)
    }
  }

  /// The key on `tonic` in `mode`.
  init(tonic: NoteName, mode: Mode) {
    switch mode {
    case .ionian, .aeolian:
      let minor = mode == .aeolian
      let fifths = Self.fifths(ofMajorTonic: minor ? tonic + .minorThird : tonic)
      self = Self.table.first { $0.fifths == fifths && $0.minor == minor && Self.tonic(fifths: fifths, minor: minor) == tonic }?.key
        ?? .custom(tonic.asciiName + (minor ? "m" : ""))
    default:
      self = tonic.accidental == 0 ? .modal(tonic.step, mode) : .custom(tonic.asciiName + " " + mode.rawValue)
    }
  }

  /// The relative major or minor (same signature, other mode).
  var relative: KeySignature {
    guard let fifths, mode == .ionian || mode == .aeolian else { return self }
    return KeySignature(fifths: fifths, mode: mode == .ionian ? .aeolian : .ionian)
  }

  /// The parallel major or minor (same tonic, other mode).
  var parallel: KeySignature {
    guard mode == .ionian || mode == .aeolian else { return self }
    return KeySignature(tonic: tonic, mode: mode == .ionian ? .aeolian : .ionian)
  }

  /// Every listed key, its signature and whether it is minor.
  private static let table: [(key: KeySignature, fifths: Int, minor: Bool)] = [
    (.cMajor, 0, false), (.gMajor, 1, false), (.dMajor, 2, false), (.aMajor, 3, false), (.eMajor, 4, false),
    (.bMajor, 5, false), (.fSharpMajor, 6, false), (.cSharpMajor, 7, false), (.fMajor, -1, false),
    (.bFlatMajor, -2, false), (.eFlatMajor, -3, false), (.aFlatMajor, -4, false), (.dFlatMajor, -5, false),
    (.gFlatMajor, -6, false), (.cFlatMajor, -7, false),
    (.aMinor, 0, true), (.eMinor, 1, true), (.bMinor, 2, true), (.fSharpMinor, 3, true), (.cSharpMinor, 4, true),
    (.gSharpMinor, 5, true), (.dSharpMinor, 6, true), (.aSharpMinor, 7, true), (.dMinor, -1, true),
    (.gMinor, -2, true), (.cMinor, -3, true), (.fMinor, -4, true), (.bFlatMinor, -5, true),
    (.eFlatMinor, -6, true), (.aFlatMinor, -7, true),
  ]

  /// Per mode (ionian first): a mode on a letter has the signature of the major on that letter, this many fifths
  /// flatter. D dorian = D major (2♯) − 2 = C major.
  private static let modeFifthShift = [0, 2, 4, -1, 1, 3, 5]

  /// The tonic of the major (or minor) key with `fifths` in its signature.
  private static func tonic(fifths: Int, minor: Bool) -> NoteName {
    // F C G D A E B, then each lap of seven adds a sharp (or a flat going down).
    let letters: [Step] = [.f, .c, .g, .d, .a, .e, .b]
    let index = fifths + 1 + (minor ? 3 : 0)
    let lap = Int((Double(index) / 7).rounded(.down))
    return NoteName(step: letters[index - lap * 7], accidental: lap)
  }

  /// The signature of the major key on `tonic`.
  private static func fifths(ofMajorTonic tonic: NoteName) -> Int {
    let letters: [Step] = [.f, .c, .g, .d, .a, .e, .b]
    return letters.firstIndex(of: tonic.step)! - 1 + 7 * tonic.accidental
  }

  /// The tonic of `mode` within the major key on `majorTonic`.
  private static func modeTonic(majorTonic: NoteName, mode: Mode) -> NoteName {
    let degree = Mode.allCases.firstIndex(of: mode)!
    return majorTonic + Mode.ionian.intervals[degree]
  }
}
