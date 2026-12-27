// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A note or rest length, as a fraction of a whole note.
public enum NoteLength: Sendable, Codable, Hashable {
  case whole
  case half
  case quarter
  case eighth
  case sixteenth
  case thirtySecond
  /// Any other length: `.custom(3, 8)` is a dotted quarter.
  case custom(Int, Int)

  /// The length as (numerator, denominator) of a whole note.
  public var fraction: (Int, Int) {
    switch self {
    case .whole: (1, 1)
    case .half: (1, 2)
    case .quarter: (1, 4)
    case .eighth: (1, 8)
    case .sixteenth: (1, 16)
    case .thirtySecond: (1, 32)
    case .custom(let n, let d): (n, d)
    }
  }

  /// This length with a dot: one and a half times as long.
  public var dotted: NoteLength {
    let (n, d) = fraction
    return .custom(n * 3, d * 2)
  }

  /// The most dots ``dots(_:)`` gives a length.
  static let mostDots = 3

  /// This length with `count` dots, for a count held in a variable: `.half.dots(2)` is a half, a quarter and an eighth.
  /// It has that many dots whatever it had before, 0 for none; more than three count as three, and a length no note can
  /// have is returned as it is.
  public func dots(_ count: Int) -> NoteLength {
    let (n, d) = fraction
    // Past this no note is written, and doubling could overflow.
    guard n > 0, d > 0, n <= 1 << 16, d <= 1 << 16 else { return self }
    var (a, b) = (n, d)
    while b != 0 { (a, b) = (b, a % b) }
    // A length with dots is a power of two less one, over the shortest dot: 7/16 is a quarter with two.
    let (top, bottom) = (n / a, d / a)
    let plain: (Int, Int)
    if top.nonzeroBitCount == 1 {
      plain = (top, bottom)
    } else if (top + 1).nonzeroBitCount == 1 {
      plain = ((top + 1) / 2, bottom)
    } else {
      return self
    }
    let dots = min(max(count, 0), Self.mostDots)
    let made = Self.reduced(plain.0 * ((2 << dots) - 1), plain.1 * (1 << dots))
    return Self.allCases.first { $0.fraction == made } ?? .custom(made.0, made.1)
  }

  private static func reduced(_ n: Int, _ d: Int) -> (Int, Int) {
    let shift = min(n.trailingZeroBitCount, d.trailingZeroBitCount)
    return (n >> shift, d >> shift)
  }

  /// The plain lengths, longest first. ``dots(_:)`` dots one, and ``custom(_:_:)`` makes any other.
  public static let allCases: [NoteLength] = [.whole, .half, .quarter, .eighth, .sixteenth, .thirtySecond]
}

public extension NoteLength {
  /// A dotted whole note.
  static var dottedWhole: NoteLength { .custom(3, 2) }
  /// A dotted half note.
  static var dottedHalf: NoteLength { .custom(3, 4) }
  /// A dotted quarter note.
  static var dottedQuarter: NoteLength { .custom(3, 8) }
  /// A dotted eighth note.
  static var dottedEighth: NoteLength { .custom(3, 16) }
  /// A dotted sixteenth note.
  static var dottedSixteenth: NoteLength { .custom(3, 32) }
}

/// A time signature.
public enum Meter: Sendable, Codable, Hashable {
  /// 4/4 drawn as C.
  case commonTime
  /// 2/2 drawn as ¢.
  case cutTime
  /// Any fraction: `.fractional(6, 8)`.
  case fractional(Int, Int)
}

/// A clef.
public enum ClefKind: String, Sendable, Codable, Hashable {
  case treble
  case bass
  case alto
  case tenor
  case percussion
}

/// The kind of a bar line.
public enum BarlineModel: String, Sendable, Codable, Hashable {
  case standard
  case double
  case final
  case thickThin
  case repeatStart
  case repeatEnd
  case repeatBoth
  case doubleRepeatStart
  /// Drawn as a plain bar line in this edition, with a `dotted-barline` warning in ``Score/diagnostics``.
  case dotted
  case invisible
}

/// A dynamic marking.
public enum Dynamic: String, Sendable, Codable, Hashable, CaseIterable {
  case pppp, ppp, pp, p, mp, mf, f, ff, fff, ffff, sfz
}
