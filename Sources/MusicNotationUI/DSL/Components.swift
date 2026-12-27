// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import Foundation

/// A component that can appear at the top level of a ``Score`` builder.
public protocol ScoreComponent: Sendable {}

/// A score-wide item placed straight in a ``Score``, next to its voices: ``Title``, ``Key``, ``TimeSignature`` and
/// the like. Where one appears twice, the last wins.
public protocol HeaderComponent: ScoreComponent {}

/// A component that can appear inside a ``Voice`` builder.
public protocol VoiceComponent: Sendable {}

/// A component that can appear inside a ``Measure`` builder.
public protocol MeasureComponent: Sendable {}

/// A component that can appear inside a ``Chord`` (or ``Grace``) builder.
public protocol ChordComponent: Sendable {}

/// A component made of other components, the way a SwiftUI view is made of views: give it a `body` and it stands
/// for that body wherever it is placed. Write the body with the builder of the level it sits at, as SwiftUI's
/// `body` is a `@ViewBuilder`:
///
/// ```swift
/// struct Cadence: MeasureComponent, ComposedComponent {
///     var into: Pitch = .c5
///
///     @MeasureBuilder var body: some MeasureComponent {
///         Note(.g4).half
///         Note(into).half
///     }
/// }
///
/// Measure { Cadence(); Cadence(into: .e5) }
/// ```
///
/// Adopt the level protocol it belongs at (``MeasureComponent``, ``VoiceComponent``, ``ScoreComponent`` or
/// ``ChordComponent``) as well. A body that doesn't suit that level is reported as an `unsupported-component`
/// diagnostic and left out.
public protocol ComposedComponent: Sendable {
  /// What this component is made of.
  associatedtype Body: Sendable
  /// The components this one stands for.
  var body: Body { get }
}

// An array of components is a component at its own level, so a builder's result can be a `body`.
extension Array: ScoreComponent where Element == any ScoreComponent {}
extension Array: VoiceComponent where Element == any VoiceComponent {}
extension Array: MeasureComponent where Element == any MeasureComponent {}
extension Array: ChordComponent where Element == any ChordComponent {}

/// `component` as the components of its level it stands for: a composed component's body and an array's elements,
/// spread out; anything else as it is. A body of the wrong level keeps its component, which the writer reports.
func flattened<C>(_ component: C, as level: C.Type) -> [C] {
  if let composed = component as? any ComposedComponent {
    let body = composed.body
    if let parts = body as? [C] { return parts.flatMap { flattened($0, as: level) } }
    if let part = body as? C { return flattened(part, as: level) }
    return [component]
  }
  if let parts = component as? [C] { return parts.flatMap { flattened($0, as: level) } }
  return [component]
}

/// A score component that stands for others: the writer writes what `lowered()` returns.
protocol ScoreLowering: ScoreComponent {
  func lowered() -> [any ScoreComponent]
}

/// A voice component that stands for others (a phrase, copies of a measure).
protocol VoiceLowering: VoiceComponent {
  func lowered() -> [any VoiceComponent]
}

/// A measure component that stands for plain notes (a scale, a group, a broken chord).
protocol MeasureLowering: MeasureComponent {
  func lowered() -> [any MeasureComponent]
}

// MARK: - Structure

/// A named voice: a line of music on its own staff.
///
/// ```swift
/// Voice("soprano") {
///     Measure { Note(.c, octave: 5); Note(.d, octave: 5) }
/// }
/// ```
public struct Voice: ScoreComponent {
  /// The voice identifier. A voice made with ``init(_:)`` is numbered when the score is built: "1", "2", … in
  /// score order, skipping a number another voice is named.
  public internal(set) var id: String
  /// Whether the voice was made without a name, to be numbered.
  var isUnnamed = false
  /// The measures and other voice components.
  public internal(set) var components: [any VoiceComponent]
  /// The voice's opening clef, set with ``clef(_:)``.
  public internal(set) var clef: ClefKind?
  /// Default scientific octave (middle C = 4) for notes in this voice that don't state one, set with ``octave(_:)``.
  public internal(set) var octave: Int?
  /// The General MIDI program, set with ``instrument(program:)``.
  var program: Int?
  /// The range its notes are checked against, set with ``playableRange(_:)``; else the instrument's.
  var playableRange: ClosedRange<Pitch>?

  /// Creates a voice.
  /// - Parameters:
  ///   - id: The voice identifier.
  ///   - builder: The voice's measures.
  public init(_ id: String, @VoiceBuilder _ builder: () -> [any VoiceComponent]) {
    self.id = id
    components = builder()
  }

  /// Creates a voice without a name; the score numbers it: `Score { Voice { Measure { … } } }`.
  /// - Parameter builder: The voice's measures.
  public init(@VoiceBuilder _ builder: () -> [any VoiceComponent]) {
    self.init("", builder)
    isUnnamed = true
  }

  /// The voice with a default octave for its notes that state none: `Voice("1") { … }.octave(5)`. A measure or
  /// note with its own octave keeps it.
  /// - Parameter octave: The scientific octave (middle C is in octave 4).
  /// - Returns: A copy of the voice.
  public func octave(_ octave: Int) -> Voice {
    var copy = self
    copy.octave = octave
    return copy
  }

  /// The voice with its opening clef set.
  public func clef(_ kind: ClefKind) -> Voice {
    var copy = self
    copy.clef = kind
    return copy
  }
}

/// One measure (bar) of music.
///
/// ```swift
/// Measure { Note(.c).quarter; Note(.e); Note(.g); Rest() }
/// ```
public struct Measure: VoiceComponent {
  /// The measure's notes, rests and other components.
  public internal(set) var components: [any MeasureComponent]
  /// Default scientific octave (middle C = 4) for notes in this measure that don't state one, set with
  /// ``octave(_:)``; `nil` takes the voice's.
  public internal(set) var octave: Int?

  /// Creates a measure.
  /// - Parameter builder: The measure's contents.
  public init(@MeasureBuilder _ builder: () -> [any MeasureComponent]) {
    components = builder()
  }

  /// The measure with a default octave for its notes that state none: `Measure { … }.octave(5)`. A note with its
  /// own octave keeps it.
  /// - Parameter octave: The scientific octave (middle C is in octave 4).
  /// - Returns: A copy of the measure.
  public func octave(_ octave: Int) -> Measure {
    var copy = self
    copy.octave = octave
    return copy
  }

  /// Ends this measure with a bar line of the given type instead of a plain one.
  public func barline(_ type: BarlineModel) -> Measure {
    var copy = self
    if copy.components.last is Barline { copy.components.removeLast() }
    copy.components.append(Barline(type))
    return copy
  }
}

/// Measures played twice, between repeat signs. A repeat at the very start of a voice has no start sign.
///
/// ```swift
/// Repeat { Measure { … }; Measure { … } }
/// ```
public struct Repeat: VoiceComponent {
  /// The measures between the signs.
  public let components: [any VoiceComponent]

  /// Creates a repeated passage.
  public init(@VoiceBuilder content: () -> [any VoiceComponent]) {
    components = content()
  }
}

/// A numbered ending (volta). An ending that another ending follows closes with a repeat sign, and
/// `Repeat { … }; Ending(1) { … }` puts the repeat's end sign at the end of the first ending.
///
/// ```swift
/// Repeat { Measure { … } }
/// Ending(1) { Measure { … } }
/// Ending(2) { Measure { … }.barline(.final) }
/// ```
///
/// Endings written last inside the `Repeat` play the same.
public struct Ending: VoiceComponent {
  /// The ending numbers under this bracket.
  public let numbers: [Int]
  /// The measures inside the ending.
  public let components: [any VoiceComponent]

  /// Creates a numbered ending: `Ending(1)`, or `Ending(1, 3)` for one bracket over two passes.
  public init(_ numbers: Int..., @VoiceBuilder content: () -> [any VoiceComponent]) {
    self.init(numbers, content: content)
  }

  /// The same with the numbers in an array: `Ending(passes) { … }`.
  public init(_ numbers: [Int], @VoiceBuilder content: () -> [any VoiceComponent]) {
    self.init(numbers: numbers, components: content())
  }

  init(numbers: [Int], components: [any VoiceComponent]) {
    self.numbers = numbers
    self.components = components
  }
}

/// Starts a new line of music (system) after the preceding measure.
public struct SystemBreak: VoiceComponent {
  public init() {}
}

/// A verse of lyrics under the voice's notes: `-` splits a word across notes, `*` skips a
/// note, `_` holds a syllable over the next note, `|` moves on to the next bar.
///
/// ```swift
/// Voice("melody") {
///     Measure { … }
///     Lyrics("Twin-kle twin-kle lit-tle star")
/// }
/// ```
public struct Lyrics: VoiceComponent {
  /// The verse text.
  public let text: String

  /// Creates a verse.
  public init(_ text: String) {
    self.text = text
  }
}

/// Verses printed after the music, below the tune rather than under its notes (for words under the notes, use
/// ``Lyrics``). Each `\n` starts a line.
public struct Verses: VoiceComponent {
  /// The verses' text.
  public let text: String

  /// Creates verses printed after the music.
  /// - Parameter text: The text; each `\n` starts a line.
  public init(_ text: String) { self.text = text }
}
