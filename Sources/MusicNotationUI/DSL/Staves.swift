// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Staves, staff groups and the system and page structure of a score. Written as ABC's `%%score` line (braces,
// brackets, voices sharing a staff) and as line breaks.

/// Builds the voices of a ``Staff``.
@resultBuilder
public enum StaffBuilder {
  public static func buildExpression(_ voice: Voice) -> [Voice] { [voice] }
  /// An optional voice: nothing when `nil`.
  public static func buildExpression(_ voice: Voice?) -> [Voice] { voice.map { [$0] } ?? [] }
  public static func buildExpression(_ voices: [Voice]) -> [Voice] { voices }
  public static func buildBlock() -> [Voice] { [] }
  public static func buildPartialBlock(first: [Voice]) -> [Voice] { first }
  public static func buildPartialBlock(accumulated: [Voice], next: [Voice]) -> [Voice] { accumulated + next }
  public static func buildOptional(_ component: [Voice]?) -> [Voice] { component ?? [] }
  public static func buildEither(first component: [Voice]) -> [Voice] { component }
  public static func buildEither(second component: [Voice]) -> [Voice] { component }
  public static func buildArray(_ components: [[Voice]]) -> [Voice] { components.flatMap(\.self) }
  public static func buildLimitedAvailability(_ component: [Voice]) -> [Voice] { component }
}

/// Voices drawn on one staff, the first with its stems up and the rest with their stems down: soprano and alto on
/// the treble staff of a hymn. Each voice keeps its own notes, rhythm and sound; only the drawing is shared. Use it
/// on its own or inside a ``GrandStaff`` or ``StaffGroup``.
///
/// ```swift
/// GrandStaff {
///     Staff { Voice("S") { … }; Voice("A") { … } }
///     Staff { Voice("T") { … }; Voice("B") { … } }.clef(.bass)
/// }
/// ```
public struct Staff: ScoreComponent {
  /// The voices on the staff, top voice first.
  public let voices: [Voice]

  /// Creates a staff shared by `voices`.
  public init(@StaffBuilder _ voices: () -> [Voice]) {
    self.voices = voices()
  }

  /// The staff with every voice that sets no clef of its own in `clef`.
  public func clef(_ clef: ClefKind) -> Staff {
    Staff(voices: voices.map { $0.clef == nil ? $0.clef(clef) : $0 })
  }

  init(voices: [Voice]) { self.voices = voices }
}

/// Builds the staves of a ``StaffGroup`` or ``GrandStaff``: a ``Voice`` is a staff of its own, a ``Staff`` a staff
/// shared by its voices.
@resultBuilder
public enum StaffGroupBuilder {
  public static func buildExpression(_ voice: Voice) -> [[Voice]] { [[voice]] }
  public static func buildExpression(_ staff: Staff) -> [[Voice]] { [staff.voices] }
  /// An optional voice: nothing when `nil`.
  public static func buildExpression(_ voice: Voice?) -> [[Voice]] { voice.map { [[$0]] } ?? [] }
  /// An optional staff: nothing when `nil`.
  public static func buildExpression(_ staff: Staff?) -> [[Voice]] { staff.map { [$0.voices] } ?? [] }
  public static func buildExpression(_ voices: [Voice]) -> [[Voice]] { voices.map { [$0] } }
  public static func buildBlock() -> [[Voice]] { [] }
  public static func buildPartialBlock(first: [[Voice]]) -> [[Voice]] { first }
  public static func buildPartialBlock(accumulated: [[Voice]], next: [[Voice]]) -> [[Voice]] { accumulated + next }
  public static func buildOptional(_ component: [[Voice]]?) -> [[Voice]] { component ?? [] }
  public static func buildEither(first component: [[Voice]]) -> [[Voice]] { component }
  public static func buildEither(second component: [[Voice]]) -> [[Voice]] { component }
  public static func buildArray(_ components: [[[Voice]]]) -> [[Voice]] { components.flatMap(\.self) }
  public static func buildLimitedAvailability(_ component: [[Voice]]) -> [[Voice]] { component }
}

/// Staves joined by a brace or a bracket at the start of every line: `%%score`.
///
/// ```swift
/// StaffGroup(.bracket) {          // a choir
///     Voice("S") { … }
///     Voice("A") { … }
/// }
/// ```
///
/// The open edition draws through abcts, whose strict-mode drawing places the brace and bracket left of the
/// staves; see the M3 report for what shows.
public struct StaffGroup: ScoreComponent {
  /// The sign that joins the staves.
  public enum Kind: Sendable, Hashable {
    /// A curly brace, as for a keyboard instrument.
    case brace
    /// A square bracket, as for a choir or a section.
    case bracket
  }

  /// The sign that joins the staves.
  public let kind: Kind
  /// The staves, top first; each holds the voices drawn on it.
  public let staves: [[Voice]]
  /// Every voice in the group, top staff first.
  public var voices: [Voice] { staves.flatMap(\.self) }

  /// Creates a group of staves.
  init(kind: Kind, staves: [[Voice]]) {
    self.kind = kind
    self.staves = staves
  }

  public init(_ kind: Kind = .brace, @StaffGroupBuilder _ builder: () -> [[Voice]]) {
    self.kind = kind
    staves = builder()
  }
}

/// A piano's two staves joined by a brace: ``StaffGroup`` with `.brace`.
///
/// ```swift
/// GrandStaff {
///     Voice("RH") { … }
///     Voice("LH") { … }.octave(3).clef(.bass)
/// }
/// ```
public struct GrandStaff: ScoreComponent {
  /// The staves, top first; each holds the voices drawn on it.
  public let staves: [[Voice]]
  /// Every voice, top staff first.
  public var voices: [Voice] { staves.flatMap(\.self) }

  /// Creates a grand staff.
  init(staves: [[Voice]]) { self.staves = staves }

  public init(@StaffGroupBuilder _ builder: () -> [[Voice]]) {
    staves = builder()
  }
}

/// Measures that make up one system (one line of music): they start a new line, and the music after them starts
/// another. It's the same as a ``SystemBreak`` before and after the measures.
///
/// ```swift
/// Voice("melody") {
///     StaffSystem { Measure { … }; Measure { … } }
///     StaffSystem(barsPerLine: 2) { Measure { … }; Measure { … }; Measure { … }; Measure { … } }
/// }
/// ```
public struct StaffSystem: VoiceComponent {
  /// The measures, and anything else a voice holds.
  public let components: [any VoiceComponent]
  /// Measures per line inside this system, `nil` for the score's.
  public let barsPerLine: Int?

  /// Creates a system.
  /// - Parameters:
  ///   - barsPerLine: Measures per line inside it; `nil` keeps the score's.
  ///   - content: The measures.
  public init(barsPerLine: Int? = nil, @VoiceBuilder content: () -> [any VoiceComponent]) {
    self.barsPerLine = barsPerLine.map { max($0, 1) }
    components = content()
  }
}

/// Starts a new page after the preceding measure, in paged output; on screen and in the one-page PDF it starts a
/// new line. Written as `%%newpage`.
public struct PageBreak: VoiceComponent {
  public init() {}
}
