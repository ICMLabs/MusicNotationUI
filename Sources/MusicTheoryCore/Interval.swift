// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// The quality of an interval: perfect, major, minor, augmented, diminished and the doubles.
public enum IntervalQuality: String, Sendable, Codable, Hashable, CaseIterable {
  case doublyDiminished
  case diminished
  case minor
  case perfect
  case major
  case augmented
  case doublyAugmented

  /// Short notation: `P`, `M`, `m`, `A`, `d`, `AA`, `dd`.
  public var notation: String {
    switch self {
    case .doublyDiminished: "dd"
    case .diminished: "d"
    case .minor: "m"
    case .perfect: "P"
    case .major: "M"
    case .augmented: "A"
    case .doublyAugmented: "AA"
    }
  }

  /// The English name: "Major", "Doubly augmented".
  public var name: String {
    switch self {
    case .doublyDiminished: "Doubly diminished"
    case .diminished: "Diminished"
    case .minor: "Minor"
    case .perfect: "Perfect"
    case .major: "Major"
    case .augmented: "Augmented"
    case .doublyAugmented: "Doubly augmented"
    }
  }
}

/// A spelled interval: a number (1 unison, 8 octave, 10 tenth) and a quality.
public struct Interval: Sendable, Codable, Hashable, Comparable {
  /// The interval number, 1 or more.
  public let number: Int
  /// The quality.
  public let quality: IntervalQuality

  /// The largest number an interval may have: eleven octaves.
  public static let maxNumber = 77

  /// Creates an interval, or `nil` when the quality doesn't fit the number (a major 5th, a perfect 3rd).
  public init?(number: Int, quality: IntervalQuality) {
    guard (1...Self.maxNumber).contains(number) else { return nil }
    let perfectKind = Self.isPerfectKind(number)
    switch quality {
    case .perfect where !perfectKind, .major where perfectKind, .minor where perfectKind: return nil
    default: break
    }
    self.number = number
    self.quality = quality
  }

  /// The interval of `number` that spans `semitones`, or `nil` when none up to doubly altered does.
  public init?(number: Int, semitones: Int) {
    guard (1...Self.maxNumber).contains(number) else { return nil }
    let shift = semitones - Self.baseSemitones(number)
    let qualities: [Int: IntervalQuality] = Self.isPerfectKind(number)
      ? [-2: .doublyDiminished, -1: .diminished, 0: .perfect, 1: .augmented, 2: .doublyAugmented]
      : [-3: .doublyDiminished, -2: .diminished, -1: .minor, 0: .major, 1: .augmented, 2: .doublyAugmented]
    guard let quality = qualities[shift] else { return nil }
    self.init(number: number, quality: quality)
  }

  /// The span in semitones.
  public var semitones: Int {
    let base = Self.baseSemitones(number)
    switch quality {
    case .perfect, .major: return base
    case .minor: return base - 1
    case .augmented: return base + 1
    case .doublyAugmented: return base + 2
    case .diminished: return base - (Self.isPerfectKind(number) ? 1 : 2)
    case .doublyDiminished: return base - (Self.isPerfectKind(number) ? 2 : 3)
    }
  }

  /// The number within one octave: a 10th is a 3rd.
  public var simpleNumber: Int { (number - 1) % 7 + 1 }

  /// Wider than an octave.
  public var isCompound: Bool { number > 8 }

  /// Whether the two span the same number of semitones.
  public func isEnharmonic(with other: Interval) -> Bool { semitones == other.semitones }

  public static func < (lhs: Interval, rhs: Interval) -> Bool {
    (lhs.semitones, lhs.number) < (rhs.semitones, rhs.number)
  }

  /// Unisons, 4ths, 5ths and octaves take perfect; the rest major and minor.
  private static func isPerfectKind(_ number: Int) -> Bool { [1, 4, 5].contains((number - 1) % 7 + 1) }

  /// Semitones of the major or perfect interval of `number`.
  private static func baseSemitones(_ number: Int) -> Int {
    let simple = (number - 1) % 7
    return [0, 2, 4, 5, 7, 9, 11][simple] + 12 * ((number - 1) / 7)
  }
}

extension Interval: CustomStringConvertible {
  /// The English name: "Major 3rd", "Perfect 5th".
  public var name: String {
    let suffix = switch number % 100 {
    case 11, 12, 13: "th"
    default: switch number % 10 { case 1: "st"; case 2: "nd"; case 3: "rd"; default: "th" }
    }
    return number == 1 && quality == .perfect ? "Perfect unison" : "\(quality.name) \(number)\(suffix)"
  }

  /// Short notation: `M3`, `P5`.
  public var notation: String { "\(quality.notation)\(number)" }

  public var description: String { name }
}

public extension Interval {
  static let perfectUnison = Interval(number: 1, quality: .perfect)!
  static let augmentedUnison = Interval(number: 1, quality: .augmented)!
  static let minorSecond = Interval(number: 2, quality: .minor)!
  static let majorSecond = Interval(number: 2, quality: .major)!
  static let augmentedSecond = Interval(number: 2, quality: .augmented)!
  static let minorThird = Interval(number: 3, quality: .minor)!
  static let majorThird = Interval(number: 3, quality: .major)!
  static let perfectFourth = Interval(number: 4, quality: .perfect)!
  static let augmentedFourth = Interval(number: 4, quality: .augmented)!
  static let tritone = augmentedFourth
  static let diminishedFifth = Interval(number: 5, quality: .diminished)!
  static let perfectFifth = Interval(number: 5, quality: .perfect)!
  static let augmentedFifth = Interval(number: 5, quality: .augmented)!
  static let minorSixth = Interval(number: 6, quality: .minor)!
  static let majorSixth = Interval(number: 6, quality: .major)!
  static let augmentedSixth = Interval(number: 6, quality: .augmented)!
  static let diminishedSeventh = Interval(number: 7, quality: .diminished)!
  static let minorSeventh = Interval(number: 7, quality: .minor)!
  static let majorSeventh = Interval(number: 7, quality: .major)!
  static let octave = Interval(number: 8, quality: .perfect)!

  /// The interval from `a` up to `b` (or from `b` up to `a` when `b` is lower), spelled from the letters;
  /// `nil` for a quarter tone or beyond doubly altered.
  init?(from a: Pitch, to b: Pitch) {
    let (low, high) = a.diatonicIndex <= b.diatonicIndex ? (a, b) : (b, a)
    let quarter: Set<Accidental> = [.quarterSharp, .quarterFlat]
    if let x = low.accidental, quarter.contains(x) { return nil }
    if let x = high.accidental, quarter.contains(x) { return nil }
    self.init(number: high.diatonicIndex - low.diatonicIndex + 1,
              semitones: high.midiNoteNumber - low.midiNoteNumber)
  }

  /// The same interval, inverted within the octave: a major 3rd becomes a minor 6th, an octave a unison.
  func inverted() -> Interval {
    let flipped: IntervalQuality = switch quality {
    case .doublyDiminished: .doublyAugmented
    case .diminished: .augmented
    case .minor: .major
    case .perfect: .perfect
    case .major: .minor
    case .augmented: .diminished
    case .doublyAugmented: .doublyDiminished
    }
    return Interval(number: number == 8 ? 1 : 9 - simpleNumber, quality: flipped) ?? self
  }
}

public extension Pitch {
  /// The pitch `interval` above, spelled by the interval: C4 + major 3rd is E4.
  static func + (pitch: Pitch, interval: Interval) -> Pitch {
    pitch.moved(letters: interval.number - 1, semitones: interval.semitones)
  }

  /// The pitch `interval` below, spelled by the interval: E4 − major 3rd is C4.
  static func - (pitch: Pitch, interval: Interval) -> Pitch {
    pitch.moved(letters: -(interval.number - 1), semitones: -interval.semitones)
  }

  /// The interval between this pitch and `other`, whichever is lower; see ``Interval/init(from:to:)``.
  func interval(to other: Pitch) -> Interval? { Interval(from: self, to: other) }

  /// `letters` letter names and `semitones` half steps away; spelled from MIDI when no double reaches it.
  private func moved(letters: Int, semitones: Int) -> Pitch {
    var target = Pitch(diatonicIndex: diatonicIndex + letters)
    let wanted = midiNoteNumber + semitones
    guard let accidental = Accidental(semitones: wanted - target.midiNoteNumber) else {
      return Pitch(midiNoteNumber: wanted)
    }
    target.accidental = accidental == .natural ? nil : accidental
    return target
  }
}
