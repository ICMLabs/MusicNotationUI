// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Harmony helpers: pitch sets as chords, inversions, slash chords and Roman-numeral progressions. Each builds plain
// notes, so abcts draws and plays ordinary ABC.

// MARK: - Pitch sets

public extension Chord {
  /// A chord of a pitch set's pitches, lowest first: `Chord(PitchSet(.c4, .e4, .g4)).half`.
  init(_ set: PitchSet, length: NoteLength? = nil) {
    self.init(notes: set.pitches.map { Note($0) }, length: length)
  }

  /// The chord's sounding pitches as a set; an unstated octave is taken as 4.
  var pitchSet: PitchSet { PitchSet(pitches) }
}

public extension Notes {
  /// A pitch set's pitches one after another, lowest first.
  init(_ set: PitchSet) { self.init(set.pitches) }
}

// MARK: - Inversions and slash chords

public extension Chord {
  /// First inversion: the lowest note moved up an octave, so the next one (the third, in a close triad) is in the
  /// bass. `Chord(.c4, .major).inv1` is E4 G4 C5.
  var inv1: Chord { inv(1) }
  /// Second inversion: the two lowest notes moved up an octave.
  var inv2: Chord { inv(2) }
  /// Third inversion, for a seventh chord: the three lowest notes moved up an octave.
  var inv3: Chord { inv(3) }
  /// The long name of ``inv1``.
  var inversion1: Chord { inv1 }
  /// The long name of ``inv2``.
  var inversion2: Chord { inv2 }
  /// The long name of ``inv3``.
  var inversion3: Chord { inv3 }

  /// The chord with its `n` lowest notes moved up an octave, for an inversion held in a variable, such as a picker's
  /// selection: 0 leaves the chord as it is and 1 is ``inv1``.
  ///
  /// ```swift
  /// for n in 0...2 { Measure { Chord(.c4, .major).inv(n).whole } }
  /// ```
  /// - Parameter n: The inversion. A number the chord has too few notes for gives its last inversion, and a negative
  ///   one leaves it as it is, each with a ``DSLDiagnostic/Code/voicingSkipped`` warning in ``Score/diagnostics``.
  func inv(_ n: Int) -> Chord {
    var copy = inverted(max(n, 0))
    if !(0..<max(noteList.count, 1)).contains(n) { copy.missingInversion = n }
    return copy
  }

  /// The chord over a bass note: `bass` is added below the lowest note, an octave lower if it would not be. A chord
  /// symbol on the chord gets the bass after a slash, so `"C"` becomes `"C/E"`.
  ///
  /// ```swift
  /// Chord(.c4, .major).chordSymbol("C").over(.e3).whole   // C/E: E3 under C4 E4 G4
  /// ```
  func over(_ bass: Pitch) -> Chord {
    var low = bass
    if let lowest = pitches.min() {
      while low >= lowest { low = low - Interval.octave }
      while low + Interval.octave < lowest { low = low + Interval.octave }
    }
    var copy = self
    copy.notes = [Note(low)] + notes
    copy.marks = marks.map { mark in
      guard case .chordSymbol(let text) = mark.kind, !text.contains("/") else { return mark }
      return NoteMark(.chordSymbol(text + "/" + bass.noteName.asciiName))
    }
    return copy
  }

  /// The `n` lowest notes moved up an octave, all but the top one at most, then written lowest first.
  private func inverted(_ n: Int) -> Chord {
    var low = noteList.sorted { $0.pitch() < $1.pitch() }
    guard !low.isEmpty else { return self }
    for i in 0..<min(n, low.count - 1) { low[i] = low[i].octave(by: 1) }
    var copy = self
    copy.notes = low.sorted { $0.pitch() < $1.pitch() } + notes.filter { !($0 is Note) }
    return copy
  }
}

// MARK: - Progressions

/// Chords from Roman numerals in a key: `Progression(romanNumerals: "I vi IV V7", in: .cMajor)`.
///
/// Upper case is major and lower case minor; `°` (or `o`) diminished, `ø` half-diminished, `+` augmented; `7` adds a
/// seventh (dominant on an upper-case numeral; `maj7` or `M7` a major one); `6` and `64` invert a triad and `65`,
/// `43`, `42` a seventh chord; a leading `♭`/`b` or `♯`/`#` moves the root; `V/V` is an applied chord and `N6` the
/// Neapolitan. In minor, a chord with a minor third on the 6th or 7th degree stands on the raised note (`vii°` on
/// the leading tone). Pro also reads the augmented sixths (`It+6`, `Fr+6`, `Ger+6`).
///
/// ```swift
/// let progression = Progression(romanNumerals: "ii7 V7 I", in: .cMajor)!
/// Voice("piano") {
///     for (chord, symbol) in zip(progression.chords, progression.symbols) {
///         Measure { chord.chordSymbol(symbol).whole }
///     }
/// }
/// ```
public struct Progression: Sendable {
  /// The chords, one per numeral, in close position from the octave above middle C.
  public let chords: [Chord]
  /// The numerals, as written (`"ii7"`, `"V7"`, `"I"`).
  public let numerals: [String]
  /// The chords as chord symbols (`"Dm7"`, `"G7"`, `"C"`), for chord symbols over the music.
  public let symbols: [String]

  /// The chords for Roman numerals separated by spaces; `nil` when one isn't a numeral, or `key` is modal or custom.
  /// - Parameters:
  ///   - romanNumerals: The numerals, as `"ii7 V7 I"`.
  ///   - key: The key the numerals count from.
  public init?(romanNumerals: String, in key: KeySignature) {
    let tokens = romanNumerals.split(separator: " ").map(String.init)
    var figures: [RomanFigure] = []
    for token in tokens {
      guard let figure = RomanFigure(token, in: key) else { return nil }
      figures.append(figure)
    }
    chords = figures.map { Chord(notes: $0.pitches.map { Self.note($0, in: key) }) }
    self.numerals = tokens
    symbols = figures.map(\.symbol)
  }

  /// `pitch` as a note in `key`: no accidental where the key signature gives it, a natural where the key would
  /// alter a plain letter.
  private static func note(_ pitch: Pitch, in key: KeySignature) -> Note {
    let wanted = pitch.accidental?.semitoneOffset ?? 0
    let accidental: Accidental? = wanted == key.alteration(of: pitch.step) ? nil : (pitch.accidental ?? .natural)
    let note = Note(pitch.step, accidental: accidental, octave: pitch.octave + Note.middleCOctave)
    return accidental == nil ? note.keyAccidental() : note
  }
}
