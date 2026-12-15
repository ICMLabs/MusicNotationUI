// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A note name without an octave: a letter and an accidental in semitones (−2…+2 for the usual spellings).
public struct NoteName: Sendable, Hashable, Codable {
  /// The upper-case letter, `"C"`…`"B"`.
  public let letter: Character
  /// The accidental in semitones: −1 flat, +1 sharp.
  public let accidental: Int

  /// Creates a note name from a letter; a letter outside A…G reads as C.
  public init(letter: Character, accidental: Int = 0) {
    self.letter = Step(letter: letter)?.letter ?? "C"
    self.accidental = accidental
  }

  /// Creates a note name from a step.
  public init(step: Step, accidental: Int = 0) {
    self.init(letter: step.letter, accidental: accidental)
  }

  /// The usual name of a pitch class: a natural, or a sharp (or flat) of the natural below (above).
  public init(pitchClass: Int, preferFlats: Bool = false) {
    let pc = ((pitchClass % 12) + 12) % 12
    if let natural = Step.allCases.first(where: { $0.chromaticOffset == pc }) {
      self.init(step: natural)
    } else if preferFlats {
      self.init(step: Step.allCases.first { $0.chromaticOffset == pc + 1 }!, accidental: -1)
    } else {
      self.init(step: Step.allCases.first { $0.chromaticOffset == pc - 1 }!, accidental: 1)
    }
  }

  /// The letter as a step.
  public var step: Step { Step(letter: letter) ?? .c }

  /// The pitch class 0…11 (C = 0).
  public var pitchClass: Int { ((step.chromaticOffset + accidental) % 12 + 12) % 12 }

  /// The accidental as a ``Accidental``, or `nil` for a natural or beyond a double.
  public var pitchAccidental: Accidental? {
    accidental == 0 ? nil : Accidental(semitones: accidental)
  }

  /// The name with music symbols: `C♯`, `B♭`.
  public var name: String {
    String(letter) + (pitchAccidental?.symbol ?? "")
  }

  /// The name in plain text: `C#`, `Bb`.
  public var asciiName: String {
    String(letter) + String(repeating: accidental > 0 ? "#" : "b", count: abs(accidental))
  }

  /// This name in the given octave (0 is the octave of middle C).
  public func pitch(octave: Int) -> Pitch {
    Pitch(step: step, accidental: pitchAccidental, octave: octave)
  }

  /// Whether the two names sound the same.
  public func isEnharmonic(with other: NoteName) -> Bool { pitchClass == other.pitchClass }

  /// The name `interval` above, spelled by the interval.
  public static func + (name: NoteName, interval: Interval) -> NoteName {
    (name.pitch(octave: 0) + interval).noteName
  }
}

extension NoteName: CustomStringConvertible {
  public var description: String { name }
}

extension NoteName {
  private enum CodingKeys: String, CodingKey { case letter, accidental }

  /// Decodes `{"letter": "F", "accidental": 1}`.
  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let letter = try container.decode(String.self, forKey: .letter)
    guard let first = letter.first, Step(letter: first) != nil, letter.count == 1 else {
      throw DecodingError.dataCorruptedError(forKey: .letter, in: container, debugDescription: "not a letter A-G")
    }
    self.init(letter: first, accidental: try container.decode(Int.self, forKey: .accidental))
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(String(letter), forKey: .letter)
    try container.encode(accidental, forKey: .accidental)
  }
}
