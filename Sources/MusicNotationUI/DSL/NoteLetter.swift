// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A letter with its accidental and no octave, which comes from the measure or voice around it: `.f.sharp`.
///
/// ```swift
/// Chord(.b.flat, .maj7)
/// Measure(.d, .f.sharp, .a).half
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

  var note: Note { Note(step, accidental: accidental) }
}

// Below, the forms that take a NoteLetter are disfavored: a plain letter stays a Step and nothing is ambiguous.

public extension Measure {
  // One note and then any number: `Measure()` would fit every list otherwise.
  /// A measure that is one run of notes: `Measure(.g4, .b4, .d5, .b4).quarter` is
  /// `Measure { Notes(.g4, .b4, .d5, .b4).quarter }`. Rests, chords and notes with marks go in braces.
  init(_ first: Pitch, _ more: Pitch...) { self.init([first] + more, note: { Note($0) }) }
  /// A measure that is one run of letters, in the octave around it: `Measure(.c, .d, .e, .f).quarter`.
  init(_ first: Step, _ more: Step...) { self.init([first] + more, note: { Note($0) }) }
  /// A measure that is one run of letters with their accidentals: `Measure(.d, .f.sharp, .a).half`.
  @_disfavoredOverload
  init(_ first: NoteLetter, _ more: NoteLetter...) { self.init([first] + more, note: \.note) }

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
}

public extension Note {
  /// The note with grace notes before it: `Note(.d5).grace(.c5)`. For lengths, marks or a slash, use ``Grace``.
  func grace(_ first: Pitch, _ more: Pitch...) -> Grace { graced(([first] + more).map { Note($0) }) }
  /// The note with letters before it as grace notes, in the octave around it: `Note(.d).grace(.c, .e)`.
  func grace(_ first: Step, _ more: Step...) -> Grace { graced(([first] + more).map { Note($0) }) }
  /// The same with accidentals: `Note(.d).grace(.c.sharp)`.
  @_disfavoredOverload
  func grace(_ first: NoteLetter, _ more: NoteLetter...) -> Grace { graced(([first] + more).map(\.note)) }
  private func graced(_ notes: [Note]) -> Grace { Grace(main: self as any MeasureComponent, slashed: false, graceNotes: notes) }
}

public extension Chord {
  /// The chord with grace notes before it: `Chord([.c4, .e4]).grace(.b3)`. For lengths, marks or a slash, use ``Grace``.
  func grace(_ first: Pitch, _ more: Pitch...) -> Grace { graced(([first] + more).map { Note($0) }) }
  /// The chord with letters before it as grace notes, in the octave around it.
  func grace(_ first: Step, _ more: Step...) -> Grace { graced(([first] + more).map { Note($0) }) }
  /// The same with accidentals.
  @_disfavoredOverload
  func grace(_ first: NoteLetter, _ more: NoteLetter...) -> Grace { graced(([first] + more).map(\.note)) }
  private func graced(_ notes: [Note]) -> Grace { Grace(main: self as any MeasureComponent, slashed: false, graceNotes: notes) }
}
