// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A letter with its accidental and no octave, which comes from the measure or voice around it: `.fs`.
///
/// ```swift
/// Chord(.bb, .maj7)
/// Measure(.d, .fs, .a).half
/// ```
public struct NoteLetter: Sendable, Hashable {
  let step: Step
  let accidental: Accidental?

  /// A letter with the accidental it has, if any: for values your code computes.
  public init(_ step: Step, _ accidental: Accidental? = nil) { (self.step, self.accidental) = (step, accidental) }

  /// The letter C.
  public static let c = NoteLetter(.c)
  /// The letter D.
  public static let d = NoteLetter(.d)
  /// The letter E.
  public static let e = NoteLetter(.e)
  /// The letter F.
  public static let f = NoteLetter(.f)
  /// The letter G.
  public static let g = NoteLetter(.g)
  /// The letter A.
  public static let a = NoteLetter(.a)
  /// The letter B.
  public static let b = NoteLetter(.b)

  /// Sharpened.
  public var sharp: NoteLetter { NoteLetter(step, .sharp) }
  /// Flattened.
  public var flat: NoteLetter { NoteLetter(step, .flat) }
  /// With a natural written.
  public var natural: NoteLetter { NoteLetter(step, .natural) }
  /// Double-sharpened.
  public var doubleSharp: NoteLetter { NoteLetter(step, .doubleSharp) }
  /// Double-flattened.
  public var doubleFlat: NoteLetter { NoteLetter(step, .doubleFlat) }

  /// With `accidental`, for one held in a variable; nil for none.
  public func altered(_ accidental: Accidental?) -> NoteLetter { NoteLetter(step, accidental) }

  var note: Note { Note(step, accidental: accidental) }
}

// Below, the forms that take a NoteLetter are disfavored: a plain letter stays a Step and nothing is ambiguous.

public extension Note {
  /// A note from a letter with its accidental, in the octave around it: `Note(.fs, .quarter)`, `Note(letter)`.
  @_disfavoredOverload
  init(_ letter: NoteLetter, _ length: NoteLength? = nil) { self.init(letter.step, length, accidental: letter.accidental) }
}

public extension Notes {
  /// Notes from an array of letters with their accidentals, in the octave around them: `Notes(letters)`.
  @_disfavoredOverload
  init(_ letters: [NoteLetter]) { self.init(notes: letters.map(\.note)) }
}

public extension Measure {
  // One note and then any number: `Measure()` would fit every list otherwise.
  /// A measure that is one run of notes: `Measure(.g4, .b4, .d5, .b4).quarter` is
  /// `Measure { Notes(.g4, .b4, .d5, .b4).quarter }`. Rests, chords and notes with marks go in braces.
  init(_ first: Pitch, _ more: Pitch...) { self.init([first] + more, note: { Note($0) }) }
  /// A measure that is one run of letters, in the octave around it: `Measure(.c, .d, .e, .f).quarter`.
  init(_ first: Step, _ more: Step...) { self.init([first] + more, note: { Note($0) }) }
  /// A measure that is one run of letters with their accidentals: `Measure(.d, .fs, .a).half`.
  @_disfavoredOverload
  init(_ first: NoteLetter, _ more: NoteLetter...) { self.init([first] + more, note: \.note) }

  /// A measure that is one run of notes from an array: `Measure(pitches).quarter`.
  init(_ pitches: [Pitch]) { self.init(pitches, note: { Note($0) }) }
  /// The same with letters, in the octave around it.
  @_disfavoredOverload
  init(_ steps: [Step]) { self.init(steps, note: { Note($0) }) }
  /// The same with letters and their accidentals.
  @_disfavoredOverload
  init(_ letters: [NoteLetter]) { self.init(letters, note: \.note) }

  private init<T>(_ notes: [T], note: (T) -> Note) { self.init { Notes(notes: notes.map(note)) } }
}

extension Measure: LengthSettable {
  /// The length of every note, chord and rest in the measure that states none; one with its own length keeps it.
  public func length(_ length: NoteLength) -> Measure {
    var copy = self
    copy.components = NoteMapping.map(components, .length { $0 ?? length })
    return copy
  }
  /// Always `nil`: a measure's notes have the lengths, not the measure.
  public var writtenLength: NoteLength? { nil }
  /// Not for a measure, which has no written length to dot.
  @available(*, unavailable, message: "a measure has no length of its own to dot: write .dottedHalf, .dottedQuarter, …")
  public var dotted: Measure { self }
  /// Not for a measure, which has no written length to dot.
  @available(*, unavailable, message: "a measure has no length of its own to dot: write .length(NoteLength.half.dots(2))")
  public func dots(_ count: Int) -> Measure { self }
}

public extension Note {
  /// The note with grace notes before it: `Note(.d).grace { Note(.e).sixteenth }`.
  func grace(@ChordBuilder _ notes: () -> [any ChordComponent]) -> Grace {
    Grace(main: self as any MeasureComponent, slashed: false, graceNotes: notes())
  }
  /// The note with slashed grace notes before it, an acciaccatura: `.grace(.slashed) { … }`.
  func grace(_ style: GraceStyle, @ChordBuilder _ notes: () -> [any ChordComponent]) -> Grace {
    Grace(main: self as any MeasureComponent, slashed: style == .slashed, graceNotes: notes())
  }
  /// The note with grace notes before it, by their pitches: `Note(.d5).grace(.c5)`.
  func grace(_ first: Pitch, _ more: Pitch...) -> Grace { grace([first] + more) }
  /// The note with letters before it as grace notes, in the octave around it: `Note(.d).grace(.c, .e)`.
  func grace(_ first: Step, _ more: Step...) -> Grace { grace([first] + more) }
  /// The same with accidentals: `Note(.d).grace(.cs)`.
  @_disfavoredOverload
  func grace(_ first: NoteLetter, _ more: NoteLetter...) -> Grace { grace([first] + more) }
  /// The note with the grace notes in an array: `.grace(pitches)`. An empty one adds none.
  func grace(_ pitches: [Pitch]) -> Grace { graced(pitches.map { Note($0) }) }
  /// The same with letters.
  @_disfavoredOverload
  func grace(_ steps: [Step]) -> Grace { graced(steps.map { Note($0) }) }
  /// The same with letters and their accidentals.
  @_disfavoredOverload
  func grace(_ letters: [NoteLetter]) -> Grace { graced(letters.map(\.note)) }
  private func graced(_ notes: [Note]) -> Grace { Grace(main: self as any MeasureComponent, slashed: false, graceNotes: notes) }
}

public extension Chord {
  /// The chord with grace notes before it: `Chord([.c4, .e4]).grace { Note(.b3).sixteenth }`.
  func grace(@ChordBuilder _ notes: () -> [any ChordComponent]) -> Grace {
    Grace(main: self as any MeasureComponent, slashed: false, graceNotes: notes())
  }
  /// The chord with slashed grace notes before it, an acciaccatura: `.grace(.slashed) { … }`.
  func grace(_ style: GraceStyle, @ChordBuilder _ notes: () -> [any ChordComponent]) -> Grace {
    Grace(main: self as any MeasureComponent, slashed: style == .slashed, graceNotes: notes())
  }
  /// The chord with grace notes before it, by their pitches: `Chord([.c4, .e4]).grace(.b3)`.
  func grace(_ first: Pitch, _ more: Pitch...) -> Grace { grace([first] + more) }
  /// The chord with letters before it as grace notes, in the octave around it.
  func grace(_ first: Step, _ more: Step...) -> Grace { grace([first] + more) }
  /// The same with accidentals.
  @_disfavoredOverload
  func grace(_ first: NoteLetter, _ more: NoteLetter...) -> Grace { grace([first] + more) }
  /// The chord with the grace notes in an array: `.grace(pitches)`. An empty one adds none.
  func grace(_ pitches: [Pitch]) -> Grace { graced(pitches.map { Note($0) }) }
  /// The same with letters.
  @_disfavoredOverload
  func grace(_ steps: [Step]) -> Grace { graced(steps.map { Note($0) }) }
  /// The same with letters and their accidentals.
  @_disfavoredOverload
  func grace(_ letters: [NoteLetter]) -> Grace { graced(letters.map(\.note)) }
  private func graced(_ notes: [Note]) -> Grace { Grace(main: self as any MeasureComponent, slashed: false, graceNotes: notes) }
}
