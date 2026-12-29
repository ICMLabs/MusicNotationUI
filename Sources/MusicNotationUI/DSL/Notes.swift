// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A single note.
///
/// ```swift
/// Note(.c).quarter.staccato().mf
/// Note(.f, accidental: .sharp, octave: 5).half
/// Note(.db4, .eighth)
/// ```
///
/// A note, chord or rest with no length takes the length of the one before it in the bar, so a length is written
/// only where it changes. The first in a bar takes the score's ``DefaultNoteLength``, else a quarter. A tuplet or
/// grace group neither takes nor passes the length on.
public struct Note: MeasureComponent, ChordComponent {
  var step: Step
  var accidental: Accidental?
  /// Scientific octave (middle C = 4); `nil` takes the measure's, then the voice's, then 4.
  var scientificOctave: Int?
  /// Octaves added by ``octave(by:)``, after the octave is resolved.
  var octaveShift = 0
  /// What no accidental means: as written by hand, unless a helper worked the note out.
  var reading = Reading.written
  /// The note it was transposed from, if any.
  var origin: Origin?
  var duration: NoteLength?
  var marks: [NoteMark] = []

  /// Creates a note with no length of its own: it takes the length before it.
  /// - Parameters:
  ///   - step: The letter name.
  ///   - length: The note's length: `Note(.c, .half)`. `nil` takes the length of the note before it.
  ///   - accidental: A written accidental; `nil` follows the key signature.
  ///   - octave: Scientific octave: middle C is `4`. `nil` takes the enclosing measure's or voice's, else 4.
  public init(_ step: Step, _ length: NoteLength? = nil, accidental: Accidental? = nil, octave: Int? = nil) {
    self.step = step
    self.accidental = accidental
    scientificOctave = octave
    duration = length
  }

  /// Creates a note from a pitch constant such as `.c4` or `.db3`. The octave is always stated; the length is
  /// the one before it.
  /// - Parameter pitch: The pitch.
  public init(_ pitch: Pitch) {
    self.init(pitch.step, accidental: pitch.accidental, octave: pitch.octave + Self.middleCOctave)
  }

  /// Creates a note from a pitch constant with a length: `Note(.fs5, .quarter)`.
  /// - Parameters:
  ///   - pitch: The pitch.
  ///   - length: The note's length.
  public init(_ pitch: Pitch, _ length: NoteLength) {
    self.init(pitch)
    duration = length
  }

  /// The note with the given length.
  /// - Parameter length: The new length.
  /// - Returns: A copy of the note with that length.
  public func length(_ length: NoteLength) -> Note {
    var copy = self
    copy.duration = length
    return copy
  }

  /// The note in the given scientific octave (middle C = 4).
  public func octave(_ octave: Int) -> Note {
    var copy = self
    copy.scientificOctave = octave
    return copy
  }

  /// The note moved by whole octaves, from its own octave or, without one, from the one it takes from its
  /// measure or voice.
  public func octave(by shift: Int) -> Note {
    var copy = self
    copy.octaveShift += shift
    return copy
  }

  /// The scientific octave of middle C; `Pitch` counts it as 0.
  static let middleCOctave = 4
}

/// A rest.
public struct Rest: MeasureComponent {
  var duration: NoteLength?
  /// Set for a multi-measure rest.
  var measures: Int?
  var marks: [NoteMark] = []

  /// Creates a rest. With no length it takes the length before it, as a note does.
  public init(_ length: NoteLength? = nil) {
    duration = length
  }

  /// A rest filling `measures` whole bars, drawn as one numbered bar.
  public init(measures: Int) {
    self.measures = max(1, measures)
  }

  /// The rest with the given length.
  /// - Parameter length: The new length.
  /// - Returns: A copy of the rest with that length.
  public func length(_ length: NoteLength) -> Rest {
    var copy = self
    copy.duration = length
    return copy
  }

  /// A fermata over the rest.
  public func fermata(_ isActive: Bool = true) -> Rest { adding(.fermata, isActive) }
  /// A breath mark after the rest.
  public func breathMark(_ isActive: Bool = true) -> Rest { adding(.breathMark, isActive) }
  /// A chord symbol over the rest.
  public func chordSymbol(_ text: String) -> Rest { adding(NoteMark(.chordSymbol(text))) }
  /// A dynamic marking at the rest.
  public func dynamic(_ dynamic: Dynamic) -> Rest { adding(NoteMark(.dynamic(dynamic))) }

  private func adding(_ mark: NoteMark, _ isActive: Bool = true) -> Rest {
    var copy = self
    copy.marks.add(isActive ? mark : mark.off)
    return copy
  }
}

/// Notes struck together.
///
/// ```swift
/// Chord { Note(.c); Note(.e); Note(.g) }.half
/// Chord([.c4, .e4, .g4]).quarter
/// ```
public struct Chord: MeasureComponent, ExpressibleByArrayLiteral {
  var notes: [any ChordComponent]
  var duration: NoteLength?
  var marks: [NoteMark] = []
  /// The inversion asked for when the chord has too few notes for it: the writer warns `voicing-skipped`.
  var missingInversion: Int?

  /// Creates a chord from notes. The chord's length is the chord's, not its notes'.
  public init(_ length: NoteLength? = nil, @ChordBuilder _ builder: () -> [any ChordComponent]) {
    self.init(notes: builder(), length: length)
  }

  /// Creates a chord from a list of notes.
  public init(notes: [any ChordComponent], length: NoteLength? = nil) {
    self.notes = notes
    duration = length
  }

  /// Creates a chord from pitch constants: `Chord([.c4, .e4, .g4])`.
  public init(_ pitches: [Pitch]) {
    self.init(notes: pitches.map { Note($0) })
  }

  /// A chord from an array literal of pitches: `[.c4, .e4, .g4]`.
  public init(arrayLiteral pitches: Pitch...) {
    self.init(pitches)
  }

  /// The chord with the given length.
  /// - Parameter length: The new length.
  /// - Returns: A copy of the chord with that length.
  public func length(_ length: NoteLength) -> Chord {
    var copy = self
    copy.duration = length
    return copy
  }
}

/// Breaks the beam between the notes before and after it.
public struct BeamBreak: MeasureComponent {
  public init() {}
}

/// A bar line. At the end of a measure it replaces the plain one; at the start of a measure, the one before it.
public struct Barline: MeasureComponent {
  public let value: BarlineModel
  public init(_ value: BarlineModel = .standard) { self.value = value }
}

/// A tuplet: `count` notes in the time of `inTimeOf`.
///
/// ```swift
/// Tuplet(3, inTimeOf: 2) { Note(.c).eighth; Note(.d).eighth; Note(.e).eighth }
/// ```
///
/// Write every length: a note without one takes the score's ``DefaultNoteLength``, not the length before it.
public struct Tuplet: MeasureComponent {
  public let count: Int
  public let inTimeOf: Int
  public let components: [any MeasureComponent]

  public init(_ count: Int, inTimeOf: Int, @MeasureBuilder _ builder: () -> [any MeasureComponent]) {
    self.count = count
    self.inTimeOf = inTimeOf
    components = builder()
  }
}

/// Grace notes before a main note or chord. With `slashed: true` they are drawn with a slash through the stem
/// (an acciaccatura, played as quickly as possible); without it, an appoggiatura.
///
/// ```swift
/// Grace(main: Note(.d)) { Note(.e).sixteenth }
/// Grace(main: Chord(.c4, .major), slashed: true) { Note(.b3) }
/// ```
public struct Grace: MeasureComponent {
  /// The grace notes.
  public let graceNotes: [any ChordComponent]
  /// The note or chord the grace notes lead into: a ``Note`` or a ``Chord``.
  public let main: any MeasureComponent
  /// Whether the grace notes are drawn slashed (an acciaccatura).
  public let slashed: Bool

  /// Grace notes before a note.
  /// - Parameters:
  ///   - main: The note they lead into.
  ///   - slashed: Draw them slashed, as an acciaccatura.
  ///   - builder: The grace notes.
  public init(main: Note, slashed: Bool = false, @ChordBuilder _ builder: () -> [any ChordComponent]) {
    self.init(main: main as any MeasureComponent, slashed: slashed, graceNotes: builder())
  }

  /// Grace notes before a chord.
  /// - Parameters:
  ///   - main: The chord they lead into.
  ///   - slashed: Draw them slashed, as an acciaccatura.
  ///   - builder: The grace notes.
  public init(main: Chord, slashed: Bool = false, @ChordBuilder _ builder: () -> [any ChordComponent]) {
    self.init(main: main as any MeasureComponent, slashed: slashed, graceNotes: builder())
  }

  init(main: any MeasureComponent, slashed: Bool, graceNotes: [any ChordComponent]) {
    self.main = main
    self.slashed = slashed
    self.graceNotes = graceNotes
  }
}

/// One layer of an ``Overlay``.
public struct Layer: Sendable {
  public let components: [any MeasureComponent]

  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) {
    components = builder()
  }
}

/// Two or more lines of notes on one staff in the same measure. Use it as the measure's whole content; each layer
/// should fill the measure.
///
/// ```swift
/// Measure {
///     Overlay {
///         Layer { Note(.e, octave: 5).half; Note(.d, octave: 5).half }
///         Layer { Note(.c).whole }
///     }
/// }
/// ```
public struct Overlay: MeasureComponent {
  public let layers: [Layer]

  public init(@OverlayBuilder _ builder: () -> [Layer]) {
    layers = builder()
  }

  init(layers: [Layer]) { self.layers = layers }
}

/// Words over the music at this point: `Words("rit.")`. On a note, `.words("dolce")`.
public struct Words: MeasureComponent {
  public let value: String
  public init(_ value: String) { self.value = value }
}

// MARK: - Spans

/// A slur over the notes inside.
public struct Slur: MeasureComponent {
  public let components: [any MeasureComponent]
  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) { components = builder() }
}

/// A crescendo hairpin under the notes inside.
public struct Crescendo: MeasureComponent {
  public let components: [any MeasureComponent]
  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) { components = builder() }
}

/// A decrescendo (diminuendo) hairpin under the notes inside.
public struct Decrescendo: MeasureComponent {
  public let components: [any MeasureComponent]
  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) { components = builder() }
}

/// Another name for ``Decrescendo``.
public typealias Diminuendo = Decrescendo

// MARK: - Navigation

/// The segno sign, the target of ``DalSegno``.
public struct Segno: MeasureComponent {
  public init() {}
}

/// The coda sign.
public struct Coda: MeasureComponent {
  public init() {}
}

/// Where the piece ends after a D.C. or D.S. al Fine.
public struct Fine: MeasureComponent {
  public init() {}
}

/// Where a D.C. or D.S. goes on to after the jump.
public enum JumpTarget: Sendable {
  case fine
  case coda
}

/// Da capo: back to the start.
public struct DaCapo: MeasureComponent {
  let target: JumpTarget?
  public init() { target = nil }
  public init(al target: JumpTarget) { self.target = target }
}

/// Dal segno: back to the ``Segno``.
public struct DalSegno: MeasureComponent {
  let target: JumpTarget?
  public init() { target = nil }
  public init(al target: JumpTarget) { self.target = target }
}

// MARK: - Pitch constants

public extension Pitch {
  /// This pitch flattened. Replaces any accidental already set.
  var flat: Pitch { with(.flat) }
  /// This pitch sharpened. Replaces any accidental already set.
  var sharp: Pitch { with(.sharp) }
  /// This pitch with a written natural. Replaces any accidental already set.
  var natural: Pitch { with(.natural) }
  /// This pitch double-flattened.
  var doubleFlat: Pitch { with(.doubleFlat) }
  /// This pitch double-sharpened.
  var doubleSharp: Pitch { with(.doubleSharp) }

  /// This pitch with `accidental`, for one held in a variable: `Pitch.f4.altered(sign)`; nil for none.
  func altered(_ accidental: Accidental?) -> Pitch { with(accidental) }

  private func with(_ accidental: Accidental?) -> Pitch {
    var copy = self
    copy.accidental = accidental
    return copy
  }
}
