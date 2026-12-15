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
    return moved(to: Note.transpose(pitch(), by: semitones))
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

  /// A chord of `quality` on `root`: `Chord(.dom7, root: .g3)`.
  init(_ quality: ChordQuality, root: Pitch, length: NoteLength? = nil) {
    self.init(notes: quality.pitches(root: root).map { Note($0) }, length: length)
  }

  /// A chord of `quality` on a root letter: `Chord(.minor, root: .a, octave: 3)`. Without an octave, the root
  /// takes the measure's or voice's, and the other notes stack above it.
  init(_ quality: ChordQuality, root: Step, accidental: Accidental? = nil, octave: Int? = nil,
       length: NoteLength? = nil) {
    let base = Pitch(step: root, accidental: accidental, octave: 0)
    let notes = quality.pitches(root: base).map { pitch -> any ChordComponent in
      let note = Note(pitch.step, accidental: pitch.accidental, octave: octave.map { $0 + pitch.octave })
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
  /// The voice with every note `semitones` up (or down). The key signature is not changed.
  func transposed(by semitones: Int) -> Voice {
    var copy = Voice(id, octave: octave) { NoteMapping.mapVoice(components) { $0.transposed(by: semitones) } }
    copy.clef = clef
    copy.program = program
    return copy
  }
}

/// Applies a note transform through measure and voice contents: notes, chords, tuplets, spans, grace notes,
/// overlays and the helpers, which are lowered first.
enum NoteMapping {
  static func map(_ components: [any MeasureComponent], _ f: (Note) -> Note) -> [any MeasureComponent] {
    components.flatMap { component -> [any MeasureComponent] in
      switch component {
      case let note as Note: [f(note)]
      case let chord as Chord: [chord.mappingNotes(f)]
      case let tuplet as Tuplet: [Tuplet(tuplet.count, inTimeOf: tuplet.inTimeOf) { map(tuplet.components, f) }]
      case let slur as Slur: [Slur { map(slur.components, f) }]
      case let span as Crescendo: [Crescendo { map(span.components, f) }]
      case let span as Decrescendo: [Decrescendo { map(span.components, f) }]
      case let grace as Grace:
        [Grace(main: f(grace.main)) { grace.graceNotes.map { ($0 as? Note).map(f) ?? $0 } }]
      case let overlay as Overlay: [Overlay(layers: overlay.layers.map { layer in Layer { map(layer.components, f) } })]
      case let lowering as MeasureLowering: map(lowering.lowered(), f)
      default: [component]
      }
    }
  }

  static func mapVoice(_ components: [any VoiceComponent], _ f: (Note) -> Note) -> [any VoiceComponent] {
    components.flatMap { component -> [any VoiceComponent] in
      switch component {
      case let measure as Measure:
        var copy = measure
        copy.components = map(measure.components, f)
        return [copy]
      case let section as Repeat: return [Repeat { mapVoice(section.components, f) }]
      case let ending as Ending: return [Ending(numbers: ending.numbers, components: mapVoice(ending.components, f))]
      case let system as StaffSystem:
        return [StaffSystem(barsPerLine: system.barsPerLine) { mapVoice(system.components, f) }]
      case let lowering as VoiceLowering: return mapVoice(lowering.lowered(), f)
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

/// The direction a scale runs.
public enum ScaleDirection: Sendable, Hashable {
  /// Tonic up to the octave.
  case ascending
  /// Octave down to the tonic.
  case descending
  /// Up, then back down; the top note is shared.
  case roundTrip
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
/// Measure { Scale(.major, tonic: .c).eighth }                 // C D E F G A B C
/// Measure { Scale(.minorPentatonic, tonic: .a, octave: 4).quarter.descending.first(4) }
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
  public var duration: NoteLength?
  /// The direction it runs.
  public var direction: ScaleDirection = .ascending
  /// Only the first notes, or `nil` for all.
  public var limit: Int?
  /// How many octaves it spans.
  public var octaveCount = 1
  /// The degree it starts on.
  public var startDegree: ScaleDegree = .first
  var semitoneShift = 0
  var marks: [NoteMark] = []

  /// A scale from a tonic pitch: `Scale(.major, tonic: .d4)`.
  public init(_ kind: ScaleKind, tonic: Pitch) {
    self.init(kind, tonic: tonic.step, accidental: tonic.accidental, octave: tonic.octave + Note.middleCOctave)
  }

  /// A scale from a tonic letter: `Scale(.dorian, tonic: .d)`.
  public init(_ kind: ScaleKind, tonic: Step, accidental: Accidental? = nil, octave: Int? = nil) {
    self.kind = kind
    self.tonic = tonic
    self.accidental = accidental
    self.octave = octave
  }

  /// The scale with each note this long.
  public func length(_ d: NoteLength) -> Scale { with { $0.duration = d } }
  /// Tonic up to the octave.
  public var ascending: Scale { with { $0.direction = .ascending } }
  /// Octave down to the tonic.
  public var descending: Scale { with { $0.direction = .descending } }
  /// Up, then back down.
  public var roundTrip: Scale { with { $0.direction = .roundTrip } }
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
  /// `Scale(.major, tonic: .c).chord(on: .fifth, size: .seventh)` is G B D F. It takes the scale's octave and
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
    case .ascending: break
    case .descending: up.reverse()
    case .roundTrip: up += up.dropLast().reversed()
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
    let note = Note(pitch.step, accidental: pitch.accidental, octave: octave.map { $0 + pitch.octave })
    return octave == nil ? note.octave(by: pitch.octave) : note
  }

  private func with(_ change: (inout Scale) -> Void) -> Scale {
    var copy = self
    change(&copy)
    return copy
  }
}

extension Scale: MeasureLowering, NoteMarkable, LengthSettable {
  public var writtenLength: NoteLength? { duration }
  public func marked(_ mark: NoteMark) -> Scale { with { $0.marks.append(mark) } }
  func lowered() -> [any MeasureComponent] { Notes(notes: notes, duration: duration, marks: marks).lowered() }
}

// MARK: - Notes

/// A run of notes written as one: `Notes(.c, .d, .e, .f).eighth`, `Notes(.c4, .e4, .g4)`. Modifiers on the group
/// apply to its notes: a length or articulation to each, a dynamic, chord symbol or text to the first, a tie to the
/// last.
public struct Notes: MeasureComponent {
  var items: [Note]
  /// The notes' length, or `nil` to take the length before them.
  public var duration: NoteLength?
  var marks: [NoteMark] = []
  /// Syllables for the notes in turn, set with ``lyrics(_:)``.
  public var lyricSyllables: [String]?

  /// Notes on letters, in `octave` or the measure's.
  public init(_ steps: Step..., octave: Int? = nil) {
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
  public func length(_ d: NoteLength) -> Notes { with { $0.duration = d } }
  /// The notes in scientific octave `octave` (each letter there).
  public func octave(_ octave: Int) -> Notes { with { $0.items = $0.items.map { $0.octave(octave) } } }
  /// The notes moved by whole octaves.
  public func octave(by shift: Int) -> Notes { with { $0.items = $0.items.map { $0.octave(by: shift) } } }
  /// The notes `semitones` up (or down).
  public func transposed(by semitones: Int) -> Notes {
    with { $0.items = $0.items.map { $0.transposed(by: semitones) } }
  }
  /// The notes backwards.
  public var retrograde: Notes { with { $0.items.reverse() } }
  /// Syllables for the notes in turn: `Notes(.c, .d, .e).lyrics("Twin-", "kle", "twin-")`.
  public func lyrics(_ syllables: String...) -> Notes { with { $0.lyricSyllables = syllables } }
  /// The notes' pitches in `pattern`'s rhythm: `Notes(.c, .d, .e, .g).rhythm(clave)`.
  public func rhythm(_ pattern: RhythmPattern) -> RhythmicNotes { pattern.notes(items.map { $0.length(.quarter) }) }

  private func with(_ change: (inout Notes) -> Void) -> Notes {
    var copy = self
    change(&copy)
    return copy
  }
}

extension Notes: MeasureLowering, NoteMarkable, LengthSettable {
  public var writtenLength: NoteLength? { duration }
  public func marked(_ mark: NoteMark) -> Notes { with { $0.marks.append(mark) } }

  func lowered() -> [any MeasureComponent] {
    var notes = items
    if let duration, !notes.isEmpty { notes[0] = notes[0].length(duration) }
    for mark in marks where !notes.isEmpty {
      switch mark.kind {
      case .decoration: notes = notes.map { $0.marked(mark) }
      case .tie: notes[notes.count - 1] = notes[notes.count - 1].marked(mark)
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

/// Notes (or measures) treated as one, so a modifier reaches all of them: `MusicGroup { … }.staccato()`.
///
/// ```swift
/// Measure { MusicGroup { Note(.c); Note(.e); Note(.g) }.eighth.octave(by: 1) }
/// MusicGroup(measures: { Measure { … }; Measure { … } }).transposed(by: 2)   // in a Voice
/// ```
public struct MusicGroup: MeasureComponent, VoiceComponent {
  /// The notes, or the measures.
  public let components: [any Sendable]
  private let isMeasures: Bool
  private var transforms: [@Sendable (Note) -> Note] = []
  private var lengthChange: NoteLength?
  private var dynamicMark: Dynamic?

  /// A group of notes, for a ``Measure``.
  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) {
    components = builder()
    isMeasures = false
  }

  /// A group of measures, for a ``Voice``.
  public init(@VoiceBuilder measures builder: () -> [any VoiceComponent]) {
    components = builder()
    isMeasures = true
  }

  /// Every note this long.
  public func length(_ value: NoteLength) -> MusicGroup {
    var copy = self
    copy.lengthChange = value
    return copy
  }
  /// Every note in scientific octave `octave`.
  public func octave(_ octave: Int) -> MusicGroup { adding { $0.octave(octave) } }
  /// Every note moved by whole octaves.
  public func octave(by shift: Int) -> MusicGroup { adding { $0.octave(by: shift) } }
  /// Every note `semitones` up (or down).
  public func transposed(by semitones: Int) -> MusicGroup { adding { $0.transposed(by: semitones) } }
  /// A staccato on every note.
  public func staccato(_ isActive: Bool = true) -> MusicGroup { isActive ? adding { $0.staccato() } : self }
  /// An accent on every note.
  public func accent(_ isActive: Bool = true) -> MusicGroup { isActive ? adding { $0.accent() } : self }
  /// A tenuto on every note.
  public func tenuto(_ isActive: Bool = true) -> MusicGroup { isActive ? adding { $0.tenuto() } : self }
  /// A marcato on every note.
  public func marcato(_ isActive: Bool = true) -> MusicGroup { isActive ? adding { $0.marcato() } : self }
  /// A dynamic at the group's first note.
  public func dynamic(_ value: Dynamic) -> MusicGroup {
    var copy = self
    copy.dynamicMark = value
    return copy
  }

  private func adding(_ transform: @escaping @Sendable (Note) -> Note) -> MusicGroup {
    var copy = self
    copy.transforms.append(transform)
    return copy
  }

  fileprivate func apply(_ note: Note) -> Note {
    var note = note
    if let lengthChange { note = note.length(lengthChange) }
    return transforms.reduce(note) { $1($0) }
  }
}

extension MusicGroup: MeasureLowering, VoiceLowering {
  func lowered() -> [any MeasureComponent] {
    guard !isMeasures else { return [] }
    var notes = NoteMapping.map(components.compactMap { $0 as? any MeasureComponent }, apply)
    if let dynamicMark, let i = notes.firstIndex(where: { $0 is Note || $0 is Chord }) {
      notes[i] = (notes[i] as? Note)?.dynamic(dynamicMark) ?? (notes[i] as! Chord).dynamic(dynamicMark)
    }
    return notes
  }

  func lowered() -> [any VoiceComponent] {
    let voice = isMeasures ? components.compactMap { $0 as? any VoiceComponent } : []
    var measures = NoteMapping.mapVoice(voice, apply)
    if let dynamicMark, let i = measures.firstIndex(where: { $0 is Measure }), var first = measures[i] as? Measure {
      first.components = MusicGroup { first.components }.dynamic(dynamicMark).lowered()
      measures[i] = first
    }
    return measures
  }
}

/// Measures written as one unit, optionally several times over: `Phrase { … }.copies(2)`.
///
/// ```swift
/// Voice("1") {
///     Phrase(octave: 5) { Measure { Note(.c); Note(.e); Note(.g).half } }.copies(2)
/// }
/// ```
public struct Phrase: VoiceComponent {
  /// The measures.
  public let components: [any VoiceComponent]
  /// How many times it is written out.
  public let count: Int
  /// The octave for notes that don't state one, or `nil` for the voice's.
  public let octave: Int?
  private var transforms: [@Sendable (Note) -> Note] = []

  /// Creates a phrase.
  public init(octave: Int? = nil, @VoiceBuilder _ builder: () -> [any VoiceComponent]) {
    self.init(components: builder(), count: 1, octave: octave)
  }

  init(components: [any VoiceComponent], count: Int, octave: Int?) {
    self.components = components
    self.count = count
    self.octave = octave
  }

  /// The phrase written `n` times, one after the other.
  public func copies(_ n: Int) -> Phrase {
    var copy = Phrase(components: components, count: max(n, 1), octave: octave)
    copy.transforms = transforms
    return copy
  }

  /// Every note this long.
  public func length(_ value: NoteLength) -> Phrase { adding { $0.length(value) } }
  /// Every note in scientific octave `octave`.
  public func octave(_ octave: Int) -> Phrase { adding { $0.octave(octave) } }
  /// Every note moved by whole octaves.
  public func octave(by shift: Int) -> Phrase { adding { $0.octave(by: shift) } }
  /// A staccato on every note.
  public func staccato(_ isActive: Bool = true) -> Phrase { isActive ? adding { $0.staccato() } : self }
  /// An accent on every note.
  public func accent(_ isActive: Bool = true) -> Phrase { isActive ? adding { $0.accent() } : self }
  /// A tenuto on every note.
  public func tenuto(_ isActive: Bool = true) -> Phrase { isActive ? adding { $0.tenuto() } : self }
  /// A marcato on every note.
  public func marcato(_ isActive: Bool = true) -> Phrase { isActive ? adding { $0.marcato() } : self }

  private func adding(_ transform: @escaping @Sendable (Note) -> Note) -> Phrase {
    var copy = self
    copy.transforms.append(transform)
    return copy
  }
}

extension Phrase: VoiceLowering {
  func lowered() -> [any VoiceComponent] {
    let octave = self.octave
    let transforms = self.transforms
    // The phrase's octave stands in for the voice's: measures that state their own keep it.
    let measures = components.map { component -> any VoiceComponent in
      guard let octave, let measure = component as? Measure, measure.octave == nil else { return component }
      return Measure(octave: octave) { measure.components }
    }
    let once = NoteMapping.mapVoice(measures) { note in transforms.reduce(note) { $1($0) } }
    return Array(repeating: once, count: count).flatMap(\.self)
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

/// A rolled chord: struck from the bottom up, drawn with a wavy line before it (`!arpeggio!`).
public struct ArpeggiatedChord: MeasureComponent {
  /// The chord.
  public let chord: Chord
  /// Not used by the open edition: abcts rolls the chord at its own speed.
  public var step: NoteLength? = nil
}

extension ArpeggiatedChord: MeasureLowering {
  func lowered() -> [any MeasureComponent] { [chord.marked(NoteMark(.decoration("arpeggio")))] }
}

/// A chord written out as single notes, one after another: an arpeggio.
public struct ArpeggioFlattened: MeasureComponent {
  /// The chord.
  public let chord: Chord
  /// Which way it runs.
  public let direction: ArpeggioDirection
  /// Each note's length.
  public let noteDuration: NoteLength
}

extension ArpeggioFlattened: MeasureLowering {
  func lowered() -> [any MeasureComponent] {
    let up = chord.noteList.sorted { $0.pitch() < $1.pitch() }
    let order: [Note] = switch direction {
    case .up: up
    case .down: up.reversed()
    case .upDown: up + up.dropLast().reversed()
    }
    return order.map { $0.length(noteDuration) }
  }
}

public extension Chord {
  /// The chord rolled, bottom note first, with a wavy line before it.
  func arpeggiate(step: NoteLength? = nil) -> ArpeggiatedChord { ArpeggiatedChord(chord: self, step: step) }
  /// The chord as single notes from the bottom up, each `duration` long.
  func arpeggiateUp(_ duration: NoteLength) -> ArpeggioFlattened { arpeggio(.up, duration) }
  /// The chord as single notes from the top down, each `duration` long.
  func arpeggiateDown(_ duration: NoteLength) -> ArpeggioFlattened { arpeggio(.down, duration) }
  /// The chord as single notes in `direction`, each `duration` long.
  func arpeggio(_ direction: ArpeggioDirection, _ duration: NoteLength) -> ArpeggioFlattened {
    ArpeggioFlattened(chord: self, direction: direction, noteDuration: duration)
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

  /// Every note's length times `factor`.
  func augmented(by factor: Int = 2) -> [any MeasureComponent] {
    NoteMapping.map(self) { [$0].augmented(by: factor)[0] }
  }

  /// Every note's length divided by `factor`.
  func diminished(by factor: Int = 2) -> [any MeasureComponent] {
    NoteMapping.map(self) { [$0].diminished(by: factor)[0] }
  }
}

public extension Notes {
  /// Each note `steps` letter names up (or down) in `key`.
  func transposed(steps: Int, in key: KeySignature) -> Notes {
    Notes(notes: items.transposed(steps: steps, in: key), duration: duration, marks: marks)
  }
  /// Each note mirrored around `axis` in `key`.
  func inverted(around axis: Pitch, in key: KeySignature) -> Notes {
    Notes(notes: items.inverted(around: axis, in: key), duration: duration, marks: marks)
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
  /// The note with no written accidental, so the key signature gives it.
  func keyAccidental() -> Note {
    var copy = self
    copy.accidental = nil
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
