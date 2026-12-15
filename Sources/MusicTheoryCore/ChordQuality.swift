// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A chord's quality: the intervals above its root, spelled, with the symbol written after the root ("m7").
///
/// ```swift
/// ChordQuality.dom7.pitches(root: Pitch(step: .g))   // G B D F
/// ChordQuality.min7.symbol(root: NoteName(step: .a))  // "Am7"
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
  static let minor = ChordQuality("m", "minor", [(1, 0), (3, 3), (5, 7)])
  static let dim = ChordQuality("dim", "diminished", [(1, 0), (3, 3), (5, 6)])
  static let aug = ChordQuality("aug", "augmented", [(1, 0), (3, 4), (5, 8)])
  static let sus2 = ChordQuality("sus2", "suspended second", [(1, 0), (2, 2), (5, 7)])
  static let sus4 = ChordQuality("sus4", "suspended fourth", [(1, 0), (4, 5), (5, 7)])
  /// Another name for ``sus4``.
  static let sus = sus4
  static let power = ChordQuality("5", "power chord", [(1, 0), (5, 7)])
  static let six = ChordQuality("6", "major sixth", [(1, 0), (3, 4), (5, 7), (6, 9)])
  static let minor6 = ChordQuality("m6", "minor sixth", [(1, 0), (3, 3), (5, 7), (6, 9)])
  static let dom7 = ChordQuality("7", "dominant seventh", [(1, 0), (3, 4), (5, 7), (7, 10)])
  static let maj7 = ChordQuality("maj7", "major seventh", [(1, 0), (3, 4), (5, 7), (7, 11)])
  static let min7 = ChordQuality("m7", "minor seventh", [(1, 0), (3, 3), (5, 7), (7, 10)])
  static let minMaj7 = ChordQuality("mMaj7", "minor major seventh", [(1, 0), (3, 3), (5, 7), (7, 11)])
  static let halfDim7 = ChordQuality("m7b5", "half-diminished seventh", [(1, 0), (3, 3), (5, 6), (7, 10)])
  /// Another name for ``halfDim7``.
  static let dimHalf = halfDim7
  static let dim7 = ChordQuality("dim7", "diminished seventh", [(1, 0), (3, 3), (5, 6), (7, 9)])
  static let add9 = ChordQuality("add9", "added ninth", [(1, 0), (3, 4), (5, 7), (9, 14)])
  static let dom9 = ChordQuality("9", "dominant ninth", [(1, 0), (3, 4), (5, 7), (7, 10), (9, 14)])
  static let maj9 = ChordQuality("maj9", "major ninth", [(1, 0), (3, 4), (5, 7), (7, 11), (9, 14)])
  static let min9 = ChordQuality("m9", "minor ninth", [(1, 0), (3, 3), (5, 7), (7, 10), (9, 14)])
}
