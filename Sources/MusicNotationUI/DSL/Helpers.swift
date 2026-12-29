// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Writing helpers: each lowers to plain notes before it is written, so abcts draws and plays ordinary ABC.
import Foundation

// MARK: - Transposing and octaves

extension Note {
  /// The pitch the note is written at, with `octave` standing in for an octave the note doesn't state.
  func pitch(defaultOctave octave: Int = ABCWriter.defaultOctave) -> Pitch {
    Pitch(step: step, accidental: accidental, octave: (scientificOctave ?? octave) + octaveShift - Self.middleCOctave)
  }

  /// The note moved to `target`, keeping an unstated octave unstated (the shift is kept relative instead).
  func moved(to target: Pitch) -> Note {
    var copy = self
    let from = pitch()
    copy.step = target.step
    copy.accidental = target.accidental
    if scientificOctave != nil {
      copy.scientificOctave = target.octave + Self.middleCOctave - octaveShift
    } else {
      copy.octaveShift += target.octave - from.octave
    }
    return copy
  }

  /// The note `semitones` up (or down), spelled by the nearest plain interval: up 1 is a minor second, up 6 an
  /// augmented fourth. Spelled from the MIDI number where that would need more than a double accidental.
  public func transposed(by semitones: Int) -> Note {
    guard semitones != 0 else { return self }
    let from = pitch(), target = Note.transpose(from, by: semitones)
    var copy = moved(to: target)
    // A worked-out note is moved for good; one written by hand once its bar and key are known (BarAccidentals).
    if reading != .exact {
      var origin = origin ?? Origin(step: step, accidental: accidental)
      origin.octaves += target.octave - from.octave
      origin.semitones.append(semitones)
      copy.origin = origin
    }
    return copy
  }

  /// The note as worked out by a helper: with no accidental it is a natural, whatever came before it in the bar.
  func exact() -> Note {
    var copy = self
    copy.reading = .exact
    return copy
  }

  /// Letter steps for each semitone count within the octave: the interval a transposition is spelled as.
  private static let letterSteps = [0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6]

  static func transpose(_ pitch: Pitch, by semitones: Int) -> Pitch {
    let up = semitones >= 0
    let size = abs(semitones)
    let letters = (size / 12) * 7 + letterSteps[size % 12]
    guard let interval = Interval(number: letters + 1, semitones: size) else {
      return Pitch(midiNoteNumber: pitch.midiNoteNumber + semitones)
    }
    return up ? pitch + interval : pitch - interval
  }
}

public extension Chord {
  /// The chord `semitones` up (or down), each note as ``Note/transposed(by:)`` moves it.
  func transposed(by semitones: Int) -> Chord { mappingNotes { $0.transposed(by: semitones) } }

  /// The chord in the given scientific octave: its lowest note there, the others kept above it.
  func octave(_ octave: Int) -> Chord {
    guard let lowest = noteList.map({ $0.pitch() }).min() else { return self }
    let shift = octave - (lowest.octave + Note.middleCOctave)
    return mappingNotes { $0.octave(by: shift) }
  }

  /// The chord moved by whole octaves.
  func octave(by shift: Int) -> Chord { mappingNotes { $0.octave(by: shift) } }

  /// The chord's pitches, an unstated octave taken as 4.
  var pitches: [Pitch] { noteList.map { $0.pitch() } }

  /// A chord of `quality` on `root`, as a chord symbol is read: `Chord(.g3, 7)`, `Chord(.c4, .major, .half)`.
  init(_ root: Pitch, _ quality: ChordQuality, _ length: NoteLength? = nil) {
    self.init(notes: quality.pitches(root: root).map { Note($0).exact() }, length: length)
  }

  /// A chord of `quality` on a root letter: `Chord(.a, .m, octave: 3)`. Without an octave, the root
  /// takes the measure's or voice's, and the other notes stack above it.
  init(_ root: Step, _ quality: ChordQuality, _ length: NoteLength? = nil, octave: Int? = nil) {
    self.init(NoteLetter(root), quality, length, octave: octave)
  }

  /// A chord of `quality` on a letter with its accidental: `Chord(.bb, .maj7)`.
  @_disfavoredOverload
  init(_ root: NoteLetter, _ quality: ChordQuality, _ length: NoteLength? = nil, octave: Int? = nil) {
    let base = Pitch(step: root.step, accidental: root.accidental, octave: 0)
    let notes = quality.pitches(root: base).map { pitch -> any ChordComponent in
      let note = Note(pitch.step, accidental: pitch.accidental, octave: octave.map { $0 + pitch.octave }).exact()
      return octave == nil ? note.octave(by: pitch.octave) : note
    }
    self.init(notes: notes, length: length)
  }

  internal var noteList: [Note] { notes.compactMap { $0 as? Note } }

  internal func mappingNotes(_ transform: (Note) -> Note) -> Chord {
    var copy = self
    copy.notes = notes.map { ($0 as? Note).map(transform) ?? $0 }
    return copy
  }
}

public extension Measure {
  /// The measure with every note `semitones` up (or down).
  func transposed(by semitones: Int) -> Measure {
    var copy = self
    copy.components = NoteMapping.map(components) { $0.transposed(by: semitones) }
    return copy
  }

  /// The measure `n` times over, written out bar after bar.
  func copies(_ n: Int) -> RepeatedMeasure { RepeatedMeasure(measure: self, count: max(n, 1)) }
}

public extension Voice {
  /// The voice with every note `semitones` up (or down) from what it sounds in its key. The key signature is not changed.
  func transposed(by semitones: Int) -> Voice {
    var copy = self
    copy.components = NoteMapping.mapVoice(components, .pitch { $0.transposed(by: semitones) })
    return copy
  }
}

/// A change to every note of a group or phrase, and what it means for a chord and a rest.
struct NoteEdit: Sendable {
  var note: @Sendable (Note) -> Note = { $0 }
  var chord: @Sendable (Chord) -> Chord = { $0 }
  var rest: @Sendable (Rest) -> Rest = { $0 }

  /// A change of pitch: it reaches the notes inside a chord.
  static func pitch(_ change: @escaping @Sendable (Note) -> Note) -> NoteEdit {
    NoteEdit(note: change, chord: { $0.mappingNotes(change) })
  }

  /// A change of length, given the written one. A chord has one length, its own, not its notes'.
  static func length(_ change: @escaping @Sendable (NoteLength?) -> NoteLength) -> NoteEdit {
    NoteEdit(note: { $0.length(change($0.duration)) }, chord: { $0.length(change($0.duration)) },
             rest: { $0.length(change($0.duration)) })
  }

  /// Every length times `factor`, a quarter where none is written.
  static func scaled(_ factor: Fraction) -> NoteEdit {
    .length {
      let length = Fraction($0 ?? ABCWriter.defaultLength) * factor
      return .custom(length.num, length.den)
    }
  }

  /// A container's marks on every note and chord, whose own win.
  static func marks(_ marks: [NoteMark]) -> NoteEdit {
    NoteEdit(note: { note in marks.reduce(note) { $0.taking($1, over: note.marks) } },
             chord: { chord in marks.reduce(chord) { $0.taking($1, over: chord.marks) } })
  }

  /// This change, then `next`.
  func then(_ next: NoteEdit) -> NoteEdit {
    NoteEdit(note: { next.note(note($0)) }, chord: { next.chord(chord($0)) }, rest: { next.rest(rest($0)) })
  }
}

/// Applies a change through measure and voice contents: notes, chords, tuplets, spans, grace notes,
/// overlays and the helpers, which are lowered first.
enum NoteMapping {
  static func map(_ components: [any MeasureComponent], _ f: NoteEdit) -> [any MeasureComponent] {
    map(components, note: f.note, chord: f.chord, rest: f.rest)
  }

  /// A change of pitch: `f` on every note, those inside a chord too.
  static func map(_ components: [any MeasureComponent], _ f: (Note) -> Note) -> [any MeasureComponent] {
    map(components, note: f, chord: { $0.mappingNotes(f) }, rest: { $0 })
  }

  private static func map(_ components: [any MeasureComponent], note: (Note) -> Note, chord: (Chord) -> Chord,
                          rest: (Rest) -> Rest) -> [any MeasureComponent] {
    func all(_ inner: [any MeasureComponent]) -> [any MeasureComponent] { map(inner, note: note, chord: chord, rest: rest) }
    return components.flatMap { component -> [any MeasureComponent] in
      switch component {
      case let it as Note: [note(it)]
      case let it as Chord: [chord(it)]
      case let it as Rest: [rest(it)]
      case let tuplet as Tuplet: [Tuplet(tuplet.count, inTimeOf: tuplet.inTimeOf) { all(tuplet.components) }]
      case let slur as Slur: [Slur { all(slur.components) }]
      case let span as Crescendo: [Crescendo { all(span.components) }]
      case let span as Decrescendo: [Decrescendo { all(span.components) }]
      case let grace as Grace:
        [Grace(main: (grace.main as? Note).map(note) ?? (grace.main as? Chord).map(chord) ?? grace.main,
               slashed: grace.slashed, graceNotes: grace.graceNotes.map { ($0 as? Note).map(note) ?? $0 })]
      case let overlay as Overlay: [Overlay(layers: overlay.layers.map { layer in Layer { all(layer.components) } })]
      case let rhythm as RhythmicNotes: [RhythmicNotes(components: all(rhythm.lowered()), problems: rhythm.problems)]
      case let lowering as MeasureLowering: all(lowering.lowered())
      default: [component]
      }
    }
  }

  /// Every length times `factor`, where a note, chord or rest with none takes the one before it, as it is written.
  static func scaled(_ components: [any MeasureComponent], by factor: Fraction) -> [any MeasureComponent] {
    var current = ABCWriter.defaultLength
    return scaled(components, by: factor, after: &current)
  }

  private static func scaled(_ components: [any MeasureComponent], by factor: Fraction,
                             after current: inout NoteLength) -> [any MeasureComponent] {
    var out: [any MeasureComponent] = []
    for component in components {
      switch component {
      case let it as Note:
        current = it.duration ?? current
        out += map([it.length(current)], .scaled(factor))
      case let it as Chord:
        current = it.duration ?? current
        out += map([it.length(current)], .scaled(factor))
      case let it as Rest where it.measures == nil:
        current = it.duration ?? current
        out += map([it.length(current)], .scaled(factor))
      case is Rest: out.append(component)
      case let slur as Slur:
        let inner = scaled(slur.components, by: factor, after: &current)
        out.append(Slur { inner })
      case let span as Crescendo:
        let inner = scaled(span.components, by: factor, after: &current)
        out.append(Crescendo { inner })
      case let span as Decrescendo:
        let inner = scaled(span.components, by: factor, after: &current)
        out.append(Decrescendo { inner })
      case let overlay as Overlay:
        out.append(Overlay(layers: overlay.layers.map { layer in Layer { scaled(layer.components, by: factor) } }))
      case is Tuplet, is Grace: out += map([component], .scaled(factor))  // written with lengths of their own
      case let lowering as MeasureLowering: out += scaled(lowering.lowered(), by: factor, after: &current)
      default: out.append(component)
      }
    }
    return out
  }

  /// `f` on every note, chord and rest in `components`, and `measure` on every measure first.
  static func mapVoice(_ components: [any VoiceComponent], measure g: (Measure) -> Measure = { $0 },
                       _ f: NoteEdit) -> [any VoiceComponent] {
    components.flatMap { component -> [any VoiceComponent] in
      switch component {
      case let measure as Measure:
        var copy = g(measure)
        copy.components = map(copy.components, f)
        return [copy]
      case let section as Repeat: return [Repeat { mapVoice(section.components, measure: g, f) }]
      case let ending as Ending:
        return [Ending(numbers: ending.numbers, components: mapVoice(ending.components, measure: g, f))]
      case let system as StaffSystem:
        return [StaffSystem(barsPerLine: system.barsPerLine) { mapVoice(system.components, measure: g, f) }]
      case let lowering as VoiceLowering: return mapVoice(lowering.lowered(), measure: g, f)
      default: return [component]
      }
    }
  }
}

// MARK: - Scale

/// A scale's pattern of steps from its tonic.
public enum ScaleKind: Sendable, Hashable, CaseIterable {
  case major
  case naturalMinor
  case harmonicMinor
  case melodicMinor
  case ionian
  case dorian
  case phrygian
  case lydian
  case mixolydian
  case aeolian
  case locrian
  case majorPentatonic
  case minorPentatonic
  case blues
  case chromatic
  case wholeTone
  /// Octatonic, half step first: H W H W H W H W.
  case halfWhole
  /// Octatonic, whole step first: W H W H W H W H.
  case wholeHalf

  /// Ascending semitones from the tonic, tonic (0) included, octave left out.
  public var intervals: [Int] {
    switch self {
    case .major, .ionian: [0, 2, 4, 5, 7, 9, 11]
    case .naturalMinor, .aeolian: [0, 2, 3, 5, 7, 8, 10]
    case .harmonicMinor: [0, 2, 3, 5, 7, 8, 11]
    case .melodicMinor: [0, 2, 3, 5, 7, 9, 11]
    case .dorian: [0, 2, 3, 5, 7, 9, 10]
    case .phrygian: [0, 1, 3, 5, 7, 8, 10]
    case .lydian: [0, 2, 4, 6, 7, 9, 11]
    case .mixolydian: [0, 2, 4, 5, 7, 9, 10]
    case .locrian: [0, 1, 3, 5, 6, 8, 10]
    case .majorPentatonic: [0, 2, 4, 7, 9]
    case .minorPentatonic: [0, 3, 5, 7, 10]
    case .blues: [0, 3, 5, 6, 7, 10]
    case .chromatic: Array(0..<12)
    case .wholeTone: [0, 2, 4, 6, 8, 10]
    case .halfWhole: [0, 1, 3, 4, 6, 7, 9, 10]
    case .wholeHalf: [0, 2, 3, 5, 6, 8, 9, 11]
    }
  }

  /// Letter steps above the tonic for each note, so the scale is spelled with one letter a step where it has
  /// seven notes; `nil` for scales spelled from the semitones.
  var letters: [Int]? {
    switch self {
    case .majorPentatonic: [0, 1, 2, 4, 5]
    case .minorPentatonic: [0, 2, 3, 4, 6]
    case .blues: [0, 2, 3, 4, 4, 6]
    default: intervals.count == 7 ? Array(0..<7) : nil
    }
  }
}

public extension ScaleKind {
  /// ``halfWhole``.
  static let hW: ScaleKind = .halfWhole
  /// ``wholeHalf``.
  static let wH: ScaleKind = .wholeHalf
}

/// The way a run of notes goes: a scale, a broken chord or an accompaniment's arpeggio.
public enum Direction: Sendable, Hashable {
  /// Lowest note first, up to the top.
  case up
  /// Highest note first, down to the bottom.
  case down
  /// Up, then back down; the top note is played once.
  case upAndDown
}

/// A degree of a scale, counted from its tonic: `.first` is the tonic.
public enum ScaleDegree: Int, Sendable, Hashable, CaseIterable {
  case first = 1, second, third, fourth, fifth, sixth, seventh, eighth
}

/// How many notes a chord stacked in thirds from a scale has.
public enum ChordSize: Int, Sendable, Hashable, CaseIterable {
  /// Root, third, fifth.
  case triad = 3
  /// A seventh added.
  case seventh = 4
  /// A ninth added.
  case ninth = 5
}

/// A scale written out as notes, one per degree, when placed in a ``Measure``.
///
/// ```swift
/// Measure { Scale(.c, .major).eighth }                 // C D E F G A B C
/// Measure { Scale(.a, .minorPentatonic, octave: 4).quarter.direction(.down).first(4) }
/// ```
public struct Scale: MeasureComponent, Hashable {
  /// The scale's pattern.
  public let kind: ScaleKind
  /// The tonic's letter.
  public let tonic: Step
  /// The tonic's accidental.
  public let accidental: Accidental?
  /// The tonic's scientific octave, or `nil` to take the measure's or voice's.
  public let octave: Int?
  /// Each note's length, or `nil` to take the length before it.
  var duration: NoteLength?
  /// The direction it runs.
  public internal(set) var direction: Direction = .up
  /// Only the first notes, or `nil` for all.
  public internal(set) var limit: Int?
  /// How many octaves it spans.
  public internal(set) var octaveCount = 1
  /// The degree it starts on.
  public internal(set) var startDegree: ScaleDegree = .first
  var semitoneShift = 0
  var marks: [NoteMark] = []

  /// A scale from a tonic pitch: `Scale(.d4, .major)`.
  public init(_ tonic: Pitch, _ kind: ScaleKind) {
    self.init(NoteLetter(tonic.step, tonic.accidental), kind, octave: tonic.octave + Note.middleCOctave)
  }

  /// A scale from a tonic letter: `Scale(.d, .dorian)`.
  public init(_ tonic: Step, _ kind: ScaleKind, octave: Int? = nil) { self.init(NoteLetter(tonic), kind, octave: octave) }

  /// A scale from a letter with its accidental: `Scale(.bb, .major)`.
  @_disfavoredOverload
  public init(_ tonic: NoteLetter, _ kind: ScaleKind, octave: Int? = nil) {
    self.kind = kind
    self.tonic = tonic.step
    accidental = tonic.accidental
    self.octave = octave
  }

  /// The scale with each note this long.
  /// - Parameter length: Each note's length.
  /// - Returns: A copy of the scale with that length.
  public func length(_ length: NoteLength) -> Scale { with { $0.duration = length } }
  /// The direction it runs: `.direction(.down)` from the octave down to the tonic, `.direction(.upAndDown)` up and
  /// back. Up is the default.
  public func direction(_ direction: Direction) -> Scale { with { $0.direction = direction } }
  /// Only the first `n` notes.
  public func first(_ n: Int) -> Scale { with { $0.limit = max(n, 0) } }
  /// Spanning `n` octaves.
  public func octaves(_ n: Int) -> Scale { with { $0.octaveCount = max(n, 1) } }
  /// Starting on `degree`, running the same number of octaves from there. A degree past the scale's size wraps.
  public func from(_ degree: ScaleDegree) -> Scale { with { $0.startDegree = degree } }
  /// The scale `semitones` up (or down), each note as ``Note/transposed(by:)`` moves it.
  public func transposed(by semitones: Int) -> Scale { with { $0.semitoneShift += semitones } }

  /// The scale's pitches, in the order they are written; an unstated octave taken as 4.
  public var pitches: [Pitch] { notes.map { $0.pitch() } }

  /// The chord built on `degree` from the scale's own notes, every other note stacked up: a diatonic chord.
  /// `Scale(.c, .major).chord(on: .fifth, size: .seventh)` is G B D F. It takes the scale's octave and
  /// length; a degree past the scale's size wraps.
  public func chord(on degree: ScaleDegree, size: ChordSize = .triad) -> Chord {
    let count = kind.intervals.count
    let start = (degree.rawValue - 1) % count
    let tones = (0..<size.rawValue).map { degreeNote(start + 2 * $0) }
    return Chord(notes: tones, length: duration)
  }

  /// The written notes, before marks.
  var notes: [Note] {
    let count = kind.intervals.count
    let start = (startDegree.rawValue - 1) % count
    var up = (0...(count * octaveCount)).map { degreeNote(start + $0) }
    switch direction {
    case .up: break
    case .down: up.reverse()
    case .upAndDown: up += up.dropLast().reversed()
    }
    if let limit { up = Array(up.prefix(limit)) }
    return up
  }

  /// The note `index` scale steps above the tonic (past the scale's size, in the octaves above).
  private func degreeNote(_ index: Int) -> Note {
    let count = kind.intervals.count
    let octaves = index / count, step = index % count
    let base = Pitch(step: tonic, accidental: accidental, octave: 0)
    let semitones = octaves * 12 + kind.intervals[step]
    var pitch: Pitch
    if let letters = kind.letters,
       let interval = Interval(number: octaves * 7 + letters[step] + 1, semitones: semitones) {
      pitch = base + interval
    } else {
      pitch = Note.transpose(base, by: semitones)
    }
    if semitoneShift != 0 { pitch = Note.transpose(pitch, by: semitoneShift) }
    let note = Note(pitch.step, accidental: pitch.accidental, octave: octave.map { $0 + pitch.octave }).exact()
    return octave == nil ? note.octave(by: pitch.octave) : note
  }

  private func with(_ change: (inout Scale) -> Void) -> Scale {
    var copy = self
    change(&copy)
    return copy
  }
}

extension Scale: MeasureLowering, NoteMarkable, LengthSettable {
  /// Each note's length as written, or `nil` when it takes the length before it.
  public var writtenLength: NoteLength? { duration }
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> Scale { with { $0.marks.add(mark) } }
  func lowered() -> [any MeasureComponent] { Notes(notes: notes, duration: duration, marks: marks).lowered() }
}

// MARK: - Notes

/// A run of notes written as one: `Notes(.c, .d, .e, .f).eighth`, `Notes(.c4, .e4, .g4)`. Modifiers on the group
/// apply to its notes: a length or articulation to each, a dynamic, chord symbol or text to the first, a tie to the
/// last.
public struct Notes: MeasureComponent {
  var items: [Note]
  /// The notes' length, or `nil` to take the length before them; read it as ``writtenLength``.
  var duration: NoteLength?
  var marks: [NoteMark] = []
  /// Syllables for the notes in turn, set with ``lyrics(_:)``.
  var lyricSyllables: [String]?

  /// Notes on letters, in `octave` or the measure's.
  public init(_ steps: Step..., octave: Int? = nil) { self.init(steps, octave: octave) }

  /// The same from an array: `Notes(steps, octave: 5)`.
  @_disfavoredOverload
  public init(_ steps: [Step], octave: Int? = nil) {
    items = steps.map { Note($0, octave: octave) }
  }

  /// Notes at pitch constants: `Notes(.c4, .e4, .g4)`.
  public init(_ pitches: Pitch...) { self.init(pitches) }

  /// Notes at pitches, in order.
  public init(_ pitches: [Pitch]) { items = pitches.map { Note($0) } }

  /// A scale's notes.
  public init(_ scale: Scale) { self.init(notes: scale.notes, duration: scale.duration, marks: scale.marks) }

  init(notes: [Note], duration: NoteLength? = nil, marks: [NoteMark] = []) {
    items = notes
    self.duration = duration
    self.marks = marks
  }

  /// The notes' pitches; an unstated octave taken as 4.
  public var pitches: [Pitch] { items.map { $0.pitch() } }

  /// The notes with this length.
  /// - Parameter length: Each note's length.
  /// - Returns: A copy of the run with that length.
  public func length(_ length: NoteLength) -> Notes { with { $0.duration = length } }
  /// The run moved so its first note is in scientific octave `octave` (middle C is in octave 4), the others keeping
  /// their distance from it: `Notes(.b4, .c5, .d5).octave(5)` is B5 C6 D6. A note that states no octave counts
  /// as octave 4. To move the run by octaves instead, use ``octave(by:)``.
  /// - Parameter octave: The first note's octave.
  /// - Returns: A copy of the run, every note's octave stated.
  public func octave(_ octave: Int) -> Notes {
    guard let first = pitches.first else { return self }
    let shift = octave - (first.octave + Note.middleCOctave)
    return with {
      $0.items = $0.items.map { note in
        var moved = note
        moved.scientificOctave = note.pitch().octave + Note.middleCOctave + shift
        moved.octaveShift = 0
        return moved
      }
    }
  }
  /// The notes moved by whole octaves.
  public func octave(by shift: Int) -> Notes { with { $0.items = $0.items.map { $0.octave(by: shift) } } }
  /// The notes `semitones` up (or down).
  public func transposed(by semitones: Int) -> Notes {
    with { $0.items = $0.items.map { $0.transposed(by: semitones) } }
  }
  /// The notes backwards.
  public var retrograde: Notes { with { $0.items.reverse() } }
  /// Syllables for the notes in turn: `Notes(.c, .d, .e).lyrics("Twin-", "kle", "twin-")`.
  public func lyrics(_ syllables: String...) -> Notes { lyrics(syllables) }
  /// The same from an array: `.lyrics(syllables)`.
  public func lyrics(_ syllables: [String]) -> Notes { with { $0.lyricSyllables = syllables } }

  fileprivate func with(_ change: (inout Notes) -> Void) -> Notes {
    var copy = self
    change(&copy)
    return copy
  }
}

extension Notes: MeasureLowering, NoteMarkable, LengthSettable {
  /// The notes' length as written, or `nil` when they take the length before them.
  public var writtenLength: NoteLength? { duration }
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> Notes { with { $0.marks.add(mark) } }

  func lowered() -> [any MeasureComponent] {
    var notes = items
    // On every note, not only the first, so a group's `.length(_:)` sees that each states its length.
    if let duration { notes = notes.map { $0.length(duration) } }
    for mark in marks where !notes.isEmpty {
      switch mark.kind {
      case .decoration: notes = notes.map { $0.taking(mark, over: $0.marks) }
      case .tie: notes[notes.count - 1] = notes[notes.count - 1].taking(mark, over: notes[notes.count - 1].marks)
      default: notes[0] = notes[0].marked(mark)
      }
    }
    for (i, syllable) in (lyricSyllables ?? []).enumerated() where i < notes.count {
      notes[i] = notes[i].lyric(syllable)
    }
    return notes
  }
}

// MARK: - Groups and phrases

/// Notes in a measure treated as one, so a modifier reaches all of them: `MusicGroup { … }.staccato()`. For
/// measures treated as one, use ``Phrase``.
///
/// ```swift
/// Measure { MusicGroup { Note(.c); Note(.e); Note(.g) }.length(.eighth).octave(by: 1) }
/// ```
public struct MusicGroup: MeasureComponent {
  /// The notes.
  public let components: [any MeasureComponent]
  private var edit = NoteEdit()
  private var marks: [NoteMark] = []
  private var dynamicMark: Dynamic?

  /// A group of notes, for a ``Measure``.
  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) {
    components = builder()
  }

  /// The length of every note, chord and rest in the group that states none; one with its own length keeps it.
  /// - Parameter length: The length for those without one.
  /// - Returns: A copy of the group.
  public func length(_ length: NoteLength) -> MusicGroup { adding(.length { $0 ?? length }) }
  /// The octave of every note in the group that states none; a note with its own octave keeps it.
  /// - Parameter octave: The scientific octave (middle C is in octave 4) for notes without one.
  /// - Returns: A copy of the group.
  public func octave(_ octave: Int) -> MusicGroup {
    adding(.pitch { $0.scientificOctave == nil ? $0.octave(octave) : $0 })
  }
  /// Every note moved by whole octaves.
  public func octave(by shift: Int) -> MusicGroup { adding(.pitch { $0.octave(by: shift) }) }
  /// Every note `semitones` up (or down).
  public func transposed(by semitones: Int) -> MusicGroup { adding(.pitch { $0.transposed(by: semitones) }) }
  /// A staccato on every note and chord.
  public func staccato(_ isActive: Bool = true) -> MusicGroup { marking(.staccato, isActive) }
  /// An accent on every note and chord.
  public func accent(_ isActive: Bool = true) -> MusicGroup { marking(.accent, isActive) }
  /// A tenuto on every note and chord.
  public func tenuto(_ isActive: Bool = true) -> MusicGroup { marking(.tenuto, isActive) }
  /// A marcato on every note and chord.
  public func marcato(_ isActive: Bool = true) -> MusicGroup { marking(.marcato, isActive) }
  /// A dynamic at the group's first note.
  public func dynamic(_ value: Dynamic) -> MusicGroup {
    var copy = self
    copy.dynamicMark = value
    return copy
  }

  private func marking(_ mark: NoteMark, _ isActive: Bool) -> MusicGroup {
    var copy = self
    copy.marks.add(isActive ? mark : mark.off)
    return copy
  }

  private func adding(_ next: NoteEdit) -> MusicGroup {
    var copy = self
    copy.edit = edit.then(next)
    return copy
  }
}

extension MusicGroup: MeasureLowering {
  func lowered() -> [any MeasureComponent] {
    var notes = NoteMapping.map(components, edit.then(.marks(marks)))
    if let dynamicMark, let i = notes.firstIndex(where: { $0 is Note || $0 is Chord }) {
      notes[i] = (notes[i] as? Note)?.dynamic(dynamicMark) ?? (notes[i] as! Chord).dynamic(dynamicMark)
    }
    return notes
  }
}

/// Measures written as one unit, optionally several times over: `Phrase { … }.copies(2)`. A modifier on the phrase
/// reaches every note in it.
///
/// ```swift
/// Voice("1") {
///     Phrase { Measure { Note(.c); Note(.e); Note(.g).half } }.octave(5).copies(2)
/// }
/// ```
public struct Phrase: VoiceComponent {
  /// The measures.
  public let components: [any VoiceComponent]
  /// How many times it is written out.
  public private(set) var copyCount: Int
  /// The octave for notes that don't state one, set with ``octave(_:)``; `nil` takes the voice's.
  public internal(set) var octave: Int?
  private var edit = NoteEdit()
  private var marks: [NoteMark] = []
  private var dynamicMark: Dynamic?

  /// Creates a phrase.
  /// - Parameter builder: The phrase's measures.
  public init(@VoiceBuilder _ builder: () -> [any VoiceComponent]) {
    self.init(components: builder(), copyCount: 1, octave: nil)
  }

  init(components: [any VoiceComponent], copyCount: Int, octave: Int?) {
    self.components = components
    self.copyCount = copyCount
    self.octave = octave
  }

  /// The phrase written `n` times, one after the other.
  public func copies(_ n: Int) -> Phrase {
    var copy = self
    copy.copyCount = max(n, 1)
    return copy
  }

  /// The length of every note, chord and rest in the phrase that states none; one with its own length keeps it.
  /// - Parameter length: The length for those without one.
  /// - Returns: A copy of the phrase.
  public func length(_ length: NoteLength) -> Phrase { adding(.length { $0 ?? length }) }
  /// The octave of every note in the phrase that states none, in a measure that states none; a note or measure
  /// with its own octave keeps it. The first `.octave(_:)` in a chain wins.
  /// - Parameter octave: The scientific octave (middle C is in octave 4) for notes without one.
  /// - Returns: A copy of the phrase.
  public func octave(_ octave: Int) -> Phrase {
    var copy = self
    if copy.octave == nil { copy.octave = octave }
    return copy
  }
  /// Every note moved by whole octaves.
  public func octave(by shift: Int) -> Phrase { adding(.pitch { $0.octave(by: shift) }) }
  /// Every note `semitones` up (or down), each as ``Note/transposed(by:)`` moves it.
  /// - Parameter semitones: Semitones to move: positive is up.
  /// - Returns: A copy of the phrase.
  public func transposed(by semitones: Int) -> Phrase { adding(.pitch { $0.transposed(by: semitones) }) }
  /// A dynamic at the phrase's first note or chord.
  /// - Parameter value: The dynamic.
  /// - Returns: A copy of the phrase.
  public func dynamic(_ value: Dynamic) -> Phrase {
    var copy = self
    copy.dynamicMark = value
    return copy
  }
  /// A staccato on every note and chord.
  public func staccato(_ isActive: Bool = true) -> Phrase { marking(.staccato, isActive) }
  /// An accent on every note and chord.
  public func accent(_ isActive: Bool = true) -> Phrase { marking(.accent, isActive) }
  /// A tenuto on every note and chord.
  public func tenuto(_ isActive: Bool = true) -> Phrase { marking(.tenuto, isActive) }
  /// A marcato on every note and chord.
  public func marcato(_ isActive: Bool = true) -> Phrase { marking(.marcato, isActive) }

  private func marking(_ mark: NoteMark, _ isActive: Bool) -> Phrase {
    var copy = self
    copy.marks.add(isActive ? mark : mark.off)
    return copy
  }

  private func adding(_ next: NoteEdit) -> Phrase {
    var copy = self
    copy.edit = edit.then(next)
    return copy
  }
}

extension Phrase: VoiceLowering {
  func lowered() -> [any VoiceComponent] {
    let octave = self.octave
    // The phrase's octave stands in for the voice's: measures that state their own keep it.
    let once = NoteMapping.mapVoice(components, measure: { measure in
      guard let octave, measure.octave == nil else { return measure }
      return measure.octave(octave)
    }, edit.then(.marks(marks)))
    var measures = Array(repeating: once, count: copyCount).flatMap(\.self)
    if let dynamicMark, let i = measures.firstIndex(where: { $0 is Measure }), var first = measures[i] as? Measure {
      first.components = MusicGroup { first.components }.dynamic(dynamicMark).lowered()
      measures[i] = first
    }
    return measures
  }
}

/// A measure written out `count` times: `Measure { … }.copies(4)`.
public struct RepeatedMeasure: VoiceComponent {
  /// The measure.
  public let measure: Measure
  /// How many times.
  public let count: Int
}

extension RepeatedMeasure: VoiceLowering {
  func lowered() -> [any VoiceComponent] { Array(repeating: measure, count: count) }
}

// MARK: - Broken chords

/// A rolled chord: struck from the bottom up, drawn with a wavy line before it.
public struct ArpeggiatedChord: MeasureComponent {
  /// The chord.
  public let chord: Chord
  /// Not used in this edition: the chord's notes sound together.
  public var step: NoteLength? = nil
}

extension ArpeggiatedChord: MeasureLowering {
  func lowered() -> [any MeasureComponent] { [chord.marked(NoteMark(.decoration("arpeggio")))] }
}

public extension Chord {
  /// The chord rolled, bottom note first, with a wavy line before it. For its notes one after another, give a direction:
  /// ``arpeggio(_:_:)``.
  func arpeggio(step: NoteLength? = nil) -> ArpeggiatedChord { ArpeggiatedChord(chord: self, step: step) }

  /// The chord written out as single notes, one after another, in `direction`: an arpeggio.
  /// `Chord(.c4, .major).arpeggio(.up, .eighth)` is C4 E4 G4 in eighths.
  /// - Parameters:
  ///   - direction: ``Direction/up`` from the lowest note, ``Direction/down`` from the highest, or
  ///     ``Direction/upAndDown`` up and back with the top note once.
  ///   - length: Each note's length.
  /// - Returns: The notes, which take every modifier a ``Notes`` run does (`.staccato()`, `.lyrics(_:)`, …).
  func arpeggio(_ direction: Direction, _ length: NoteLength) -> Notes {
    let up = noteList.sorted { $0.pitch() < $1.pitch() }
    let order: [Note] = switch direction {
    case .up: up
    case .down: up.reversed()
    case .upAndDown: up + up.dropLast().reversed()
    }
    return Notes(notes: order, duration: length)
  }
}

// MARK: - Motif transforms

public extension Array where Element == Note {
  /// The notes backwards.
  var retrograde: [Note] { reversed() }

  /// Each note `steps` letter names up (or down) in `key`; the key signature gives the accidentals.
  func transposed(steps: Int, in key: KeySignature) -> [Note] {
    map { note in note.moved(to: Pitch(diatonicIndex: note.pitch().diatonicIndex + steps)).keyAccidental() }
  }

  /// Each note mirrored around `axis` by letter names in `key`: a step up becomes a step down.
  func inverted(around axis: Pitch, in key: KeySignature) -> [Note] {
    map { note in
      note.moved(to: Pitch(diatonicIndex: 2 * axis.diatonicIndex - note.pitch().diatonicIndex)).keyAccidental()
    }
  }

  /// Every length times `factor`. A note with no length takes the one before it (a quarter at the start).
  func augmented(by factor: Int = 2) -> [Note] { scaled(Fraction(Swift.max(factor, 1), 1)) }

  /// Every length divided by `factor`.
  func diminished(by factor: Int = 2) -> [Note] { scaled(Fraction(1, Swift.max(factor, 1))) }

  private func scaled(_ factor: Fraction) -> [Note] {
    var current = ABCWriter.defaultLength
    return map { note in
      current = note.duration ?? current
      let length = Fraction(current) * factor
      return note.length(.custom(length.num, length.den))
    }
  }
}

public extension Array where Element == any MeasureComponent {
  /// The notes backwards (other components keep their places among them).
  var retrograde: [any MeasureComponent] { reversed() }

  /// Each note `steps` letter names up (or down) in `key`.
  func transposed(steps: Int, in key: KeySignature) -> [any MeasureComponent] {
    NoteMapping.map(self) { [$0].transposed(steps: steps, in: key)[0] }
  }

  /// Each note mirrored around `axis` in `key`.
  func inverted(around axis: Pitch, in key: KeySignature) -> [any MeasureComponent] {
    NoteMapping.map(self) { [$0].inverted(around: axis, in: key)[0] }
  }

  /// The length of every note, chord and rest times `factor`.
  func augmented(by factor: Int = 2) -> [any MeasureComponent] {
    NoteMapping.scaled(self, by: Fraction(Swift.max(factor, 1), 1))
  }

  /// The length of every note, chord and rest divided by `factor`.
  func diminished(by factor: Int = 2) -> [any MeasureComponent] {
    NoteMapping.scaled(self, by: Fraction(1, Swift.max(factor, 1)))
  }
}

public extension Notes {
  /// Each note `steps` letter names up (or down) in `key`.
  func transposed(steps: Int, in key: KeySignature) -> Notes {
    with { $0.items = $0.items.transposed(steps: steps, in: key) }
  }
  /// Each note mirrored around `axis` in `key`.
  func inverted(around axis: Pitch, in key: KeySignature) -> Notes {
    with { $0.items = $0.items.inverted(around: axis, in: key) }
  }
  /// Every length times `factor`.
  func augmented(by factor: Int = 2) -> Notes {
    Notes(notes: lowered().compactMap { $0 as? Note }.augmented(by: factor))
  }
  /// Every length divided by `factor`.
  func diminished(by factor: Int = 2) -> Notes {
    Notes(notes: lowered().compactMap { $0 as? Note }.diminished(by: factor))
  }
}

extension Note {
  /// The note with no written accidental, so the key signature gives it, whatever came before it in the bar.
  func keyAccidental() -> Note {
    var copy = self
    copy.accidental = nil
    copy.origin = nil
    copy.reading = .inKey
    return copy
  }
}

// MARK: - Key from text

extension Key: ExpressibleByStringLiteral {
  /// A key from its name: `"G"`, `"F#m"`, `"Bb major"`, `"D dorian"`, `"E minor"`. Text that isn't a key name is
  /// C major.
  public init(stringLiteral text: String) {
    self.init(KeyName.parse(text) ?? .cMajor)
  }
}

/// Reads a key name: a letter, an optional accidental (`#`, `b`, `♯`, `♭`), an optional mode.
enum KeyName {
  static let modes: [(names: [String], mode: Mode)] = [
    (["", "maj", "major", "ion", "ionian"], .ionian),
    (["m", "min", "minor", "aeo", "aeolian"], .aeolian),
    (["dor", "dorian"], .dorian),
    (["phr", "phrygian"], .phrygian),
    (["lyd", "lydian"], .lydian),
    (["mix", "mixolydian"], .mixolydian),
    (["loc", "locrian"], .locrian),
  ]

  static func parse(_ text: String) -> KeySignature? {
    var rest = Substring(text.trimmingCharacters(in: .whitespaces))
    guard let letter = rest.first.flatMap({ Step(letter: Character($0.lowercased())) }) else { return nil }
    rest = rest.dropFirst()
    var accidental = 0
    if let first = rest.first {
      switch first {
      case "#", "♯": accidental = 1; rest = rest.dropFirst()
      case "b", "♭": accidental = -1; rest = rest.dropFirst()
      default: break
      }
    }
    let word = rest.trimmingCharacters(in: .whitespaces)
    // "m" is minor, "M" or nothing is major; longer names in any case.
    let name = word == "m" ? "m" : word.lowercased() == "m" ? "" : word.lowercased()
    guard let mode = modes.first(where: { $0.names.contains(name) })?.mode else { return nil }
    let key = KeySignature(tonic: NoteName(step: letter, accidental: accidental), mode: mode)
    guard let fifths = key.fifths, abs(fifths) <= 7 else { return nil }
    return key
  }
}
