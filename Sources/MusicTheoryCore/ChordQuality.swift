// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A chord's quality: the intervals above its root, spelled, with the symbol written after the root ("m7").
///
/// ```swift
/// ChordQuality(7).pitches(root: Pitch(step: .g))   // G B D F
/// ChordQuality.m7.symbol(root: NoteName(step: .a))  // "Am7"
/// ```
public struct ChordQuality: Sendable, Hashable, CustomStringConvertible {
  /// What follows the root in a chord symbol: `""` for a major triad, `"m7"`.
  public let symbol: String
  /// The quality's name: "minor seventh".
  public let name: String
  /// The chord tones as intervals above the root, root first.
  public let spelling: [Interval]
  /// The chord tones in semitones above the root, root (0) first.
  public let intervals: [Int]

  init(_ symbol: String, _ name: String, _ tones: [(number: Int, semitones: Int)]) {
    self.symbol = symbol
    self.name = name
    spelling = tones.map { Interval(number: $0.number, semitones: $0.semitones)! }
    intervals = spelling.map(\.semitones)
  }

  public var description: String { name }

  /// The chord's notes on `root`, spelled by the intervals: G dominant seventh is G B D F.
  public func notes(root: NoteName) -> [NoteName] { spelling.map { root + $0 } }

  /// The chord's pitches stacked up from `root`.
  public func pitches(root: Pitch) -> [Pitch] { spelling.map { root + $0 } }

  /// The chord symbol on `root`: "F♯m7", or "F#m7" with `ascii`.
  public func symbol(root: NoteName, ascii: Bool = false) -> String {
    (ascii ? root.asciiName : root.name) + symbol
  }
}

public extension ChordQuality {
  static let major = ChordQuality("", "major", [(1, 0), (3, 4), (5, 7)])
  static let m = ChordQuality("m", "minor", [(1, 0), (3, 3), (5, 7)])
  static let dim = ChordQuality("dim", "diminished", [(1, 0), (3, 3), (5, 6)])
  static let aug = ChordQuality("aug", "augmented", [(1, 0), (3, 4), (5, 8)])
  static let sus2 = ChordQuality("sus2", "suspended second", [(1, 0), (2, 2), (5, 7)])
  static let sus4 = ChordQuality("sus4", "suspended fourth", [(1, 0), (4, 5), (5, 7)])
  static let m6 = ChordQuality("m6", "minor sixth", [(1, 0), (3, 3), (5, 7), (6, 9)])
  static let maj7 = ChordQuality("maj7", "major seventh", [(1, 0), (3, 4), (5, 7), (7, 11)])
  static let m7 = ChordQuality("m7", "minor seventh", [(1, 0), (3, 3), (5, 7), (7, 10)])
  static let mMaj7 = ChordQuality("mMaj7", "minor major seventh", [(1, 0), (3, 3), (5, 7), (7, 11)])
  static let m7flat5 = ChordQuality("m7b5", "half-diminished seventh", [(1, 0), (3, 3), (5, 6), (7, 10)])
  static let dim7 = ChordQuality("dim7", "diminished seventh", [(1, 0), (3, 3), (5, 6), (7, 9)])
  static let add9 = ChordQuality("add9", "added ninth", [(1, 0), (3, 4), (5, 7), (9, 14)])
  static let maj9 = ChordQuality("maj9", "major ninth", [(1, 0), (3, 4), (5, 7), (7, 11), (9, 14)])
  static let m9 = ChordQuality("m9", "minor ninth", [(1, 0), (3, 3), (5, 7), (7, 10), (9, 14)])

  /// Every kind of chord, the triads first, for a picker: each one's ``symbol`` or ``name`` says which it is.
  static let allCases: [ChordQuality] = [
    .major, .m, .dim, .aug, .sus2, .sus4, 5, 6, .m6, .add9, 69, 7, .maj7, .m7, .mMaj7, .m7flat5, .dim7, 9, .maj9, .m9, 11, 13,
  ]
}

/// A chord said by its number alone, as a chart does: `7` is the dominant seventh, `9`, `11` and `13` the dominant chords
/// that high, `6` the sixth, `69` the six-nine and `5` the power chord.
///
/// ```swift
/// Chord(.g, 7)
/// ```
extension ChordQuality: ExpressibleByIntegerLiteral {
  private static let numbered: [Int: ChordQuality] = [
    5: ChordQuality("5", "power chord", [(1, 0), (5, 7)]),
    6: ChordQuality("6", "major sixth", [(1, 0), (3, 4), (5, 7), (6, 9)]),
    7: ChordQuality("7", "dominant seventh", [(1, 0), (3, 4), (5, 7), (7, 10)]),
    9: ChordQuality("9", "dominant ninth", [(1, 0), (3, 4), (5, 7), (7, 10), (9, 14)]),
    11: ChordQuality("11", "dominant eleventh", [(1, 0), (5, 7), (7, 10), (9, 14), (11, 17)]),
    13: ChordQuality("13", "dominant thirteenth", [(1, 0), (3, 4), (5, 7), (7, 10), (9, 14), (13, 21)]),
    69: ChordQuality("6/9", "six-nine", [(1, 0), (3, 4), (5, 7), (6, 9), (9, 14)]),
  ]

  /// The chord a chart writes as `value`. A number no chart uses (`8`) stops the program, as an array index out of range does.
  public init(integerLiteral value: Int) {
    guard let quality = Self.numbered[value] else {
      preconditionFailure("\(value) is not a chord: write 5, 6, 7, 9, 11, 13 or 69")
    }
    self = quality
  }
}
