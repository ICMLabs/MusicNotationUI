// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import Foundation

/// A letter name, C through B.
public enum Step: String, Sendable, Codable, CaseIterable, Hashable {
  case c, d, e, f, g, a, b
}

/// A written accidental.
public enum Accidental: String, Sendable, Codable, Hashable, CaseIterable {
  case sharp
  case flat
  case natural
  case doubleSharp
  case doubleFlat
  case quarterSharp
  case quarterFlat
}

/// A spelled pitch: a letter, an optional accidental and an octave.
///
/// Octave 0 is the octave of middle C (MIDI 60); the DSL constant for middle C is `.c4`.
/// Equality is by spelling, so C♯ and D♭ differ; ``isEnharmonic(with:)`` compares by sound.
public struct Pitch: Sendable, Codable, Hashable {
  /// The letter name.
  public var step: Step
  /// The written accidental, if any.
  public var accidental: Accidental?
  /// The octave; 0 is the octave of middle C.
  public var octave: Int

  /// MIDI note number of middle C (MIDI 1.0).
  public static let middleC = 60

  /// Creates a pitch.
  /// - Parameters:
  ///   - step: The letter name.
  ///   - accidental: The written accidental, if any.
  ///   - octave: The octave; 0 (the default) is the octave of middle C.
  public init(step: Step, accidental: Accidental? = nil, octave: Int = 0) {
    self.step = step
    self.accidental = accidental
    self.octave = octave
  }
}

public extension Step {
  /// Semitones above C of the natural note: C 0, D 2 … B 11.
  var chromaticOffset: Int { Self.naturalSemitones[diatonicIndex] }

  /// Position in the letter sequence: C 0, D 1 … B 6.
  var diatonicIndex: Int { Self.allCases.firstIndex(of: self)! }

  /// The letter `steps` letter names above (negative: below), wrapping.
  func advanced(by steps: Int) -> Step {
    let count = Self.allCases.count
    return Self.allCases[((diatonicIndex + steps) % count + count) % count]
  }

  /// The upper-case letter, `"C"`…`"B"`.
  var letter: Character { Character(rawValue.uppercased()) }

  /// The step for an upper- or lower-case letter `A`…`G`.
  init?(letter: Character) {
    self.init(rawValue: letter.lowercased())
  }

  /// C D E F G A B as semitones above C.
  private static let naturalSemitones = [0, 2, 4, 5, 7, 9, 11]
}

public extension Accidental {
  /// The shift in whole semitones; quarter tones count as 0 (``cents`` carries them).
  var semitoneOffset: Int {
    switch self {
    case .sharp: 1
    case .flat: -1
    case .natural, .quarterSharp, .quarterFlat: 0
    case .doubleSharp: 2
    case .doubleFlat: -2
    }
  }

  /// The shift in cents, quarter tones included.
  var cents: Int {
    switch self {
    case .quarterSharp: 50
    case .quarterFlat: -50
    default: semitoneOffset * 100
    }
  }

  /// The accidental that moves by `semitones`: `.natural` for 0, `nil` beyond a double.
  init?(semitones: Int) {
    switch semitones {
    case -2: self = .doubleFlat
    case -1: self = .flat
    case 0: self = .natural
    case 1: self = .sharp
    case 2: self = .doubleSharp
    default: return nil
    }
  }

  /// The accidental as a music symbol.
  var symbol: String {
    switch self {
    case .sharp: "\u{266F}"
    case .flat: "\u{266D}"
    case .natural: "\u{266E}"
    case .doubleSharp: "\u{1D12A}"
    case .doubleFlat: "\u{1D12B}"
    case .quarterSharp: "\u{1D132}"
    case .quarterFlat: "\u{1D133}"
    }
  }
}

public extension Pitch {
  /// The MIDI note number; octave 0 step C is 60.
  var midiNoteNumber: Int {
    Self.middleC + octave * 12 + step.chromaticOffset + (accidental?.semitoneOffset ?? 0)
  }

  /// The frequency in Hz in equal temperament, A above middle C = 440 Hz.
  var frequency: Double {
    let cents = Double((midiNoteNumber - 69) * 100 + (accidental.map { $0.cents - $0.semitoneOffset * 100 } ?? 0))
    return 440 * Foundation.pow(2, cents / 1200)
  }

  /// The pitch class 0…11 (C = 0), whatever the octave or spelling.
  var chromaticPitchClass: Int { ((midiNoteNumber % 12) + 12) % 12 }

  /// Letter names from middle C: C (octave 0) is 0, D is 1, C an octave up is 7.
  var diatonicIndex: Int { octave * 7 + step.diatonicIndex }

  /// The letter and accidental, without the octave.
  var noteName: NoteName { NoteName(step: step, accidental: accidental?.semitoneOffset ?? 0) }

  /// Whether `other` sounds the same, whatever the spelling.
  func isEnharmonic(with other: Pitch) -> Bool { centsAboveZero == other.centsAboveZero }

  /// The natural note `index` letter names from middle C.
  init(diatonicIndex index: Int) {
    let octave = index >= 0 ? index / 7 : -((-index + 6) / 7)
    self.init(step: Step.c.advanced(by: index - octave * 7), octave: octave)
  }

  /// The pitch for a MIDI note number, spelled with sharps (or flats).
  init(midiNoteNumber midi: Int, preferFlats: Bool = false) {
    let name = NoteName(pitchClass: midi, preferFlats: preferFlats)
    let octave = Int((Double(midi - Self.middleC) / 12).rounded(.down))
    self.init(step: name.step, accidental: name.pitchAccidental, octave: octave)
    // B♯ or C♭ never come from NoteName(pitchClass:), so the octave is the MIDI octave.
  }

  /// Cents above MIDI note 0, quarter tones included.
  private var centsAboveZero: Int {
    (Self.middleC + octave * 12 + step.chromaticOffset) * 100 + (accidental?.cents ?? 0)
  }
}

extension Pitch: Comparable {
  /// Orders by sounding pitch; pitches that sound the same order by letter, so the order agrees with equality.
  public static func < (lhs: Pitch, rhs: Pitch) -> Bool {
    if lhs.centsAboveZero != rhs.centsAboveZero { return lhs.centsAboveZero < rhs.centsAboveZero }
    if lhs.diatonicIndex != rhs.diatonicIndex { return lhs.diatonicIndex < rhs.diatonicIndex }
    return lhs.accidental == nil && rhs.accidental != nil
  }
}
