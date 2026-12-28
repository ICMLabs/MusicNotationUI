// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A piece of music built with the DSL: show it with ``ScoreView``, play it with ``ScorePlayer``, export it as SVG,
/// MIDI or PDF.
///
/// ```swift
/// let score = Score {
///     Title("Twinkle Twinkle"); Key(.cMajor); TimeSignature(4, 4)
///     Voice("melody") {
///         Measure { Note(.c); Note(.c); Note(.g); Note(.g) }
///         Measure { Note(.a); Note(.a); Note(.g).half }
///     }
/// }
/// ```
///
/// A score is a finished value: it holds what was built and how it is written for the engine.
public struct Score: Sendable {
  /// The tree as built.
  let components: [any ScoreComponent]
  /// The tune as the engine reads it (ABC 2.1). Not public: the DSL is the public surface.
  package let abc: String
  private let found: [DSLDiagnostic]
  /// The voice IDs in the order the engine numbers voices (for muting by name).
  package let voiceIDs: [String]
  /// Each voice's lowest and highest pitch.
  private let ranges: [String: ClosedRange<Pitch>]

  /// Creates a score from a declarative builder.
  public init(@ScoreBuilder _ builder: () -> [any ScoreComponent]) {
    self.init(components: builder())
  }

  init(components: [any ScoreComponent]) {
    self.components = components
    let output = ABCWriter.write(components)
    abc = output.abc
    found = output.diagnostics + Setting.missingFonts(in: components)
    voiceIDs = output.voiceIDs
    ranges = output.ranges
  }

  /// What the writer noticed that is probably not what you meant: a measure that doesn't fill its meter, a
  /// component it can't place. Never stops the score from being drawn. Empty for a clean score.
  public var diagnostics: [DSLDiagnostic] { found }

  /// The lowest and highest pitch that `voice` sounds (its ambitus), or the whole score's when `voice` is nil;
  /// nil when there are no notes. Chord tones, grace notes and overlay layers count.
  ///
  /// ```swift
  /// score.range(of: "melody")       // D4...G5
  /// ```
  public func range(of voice: String? = nil) -> ClosedRange<Pitch>? {
    let ranges = voice.map { id in self.ranges[id].map { [$0] } ?? [] } ?? Array(self.ranges.values)
    guard let low = ranges.map(\.lowerBound).min(), let high = ranges.map(\.upperBound).max() else { return nil }
    return low...high
  }
}

extension Score: Equatable {
  /// Two scores are equal when they write the same music.
  public static func == (lhs: Score, rhs: Score) -> Bool { lhs.abc == rhs.abc }
}

/// A finding from building a ``Score``.
public struct DSLDiagnostic: Error, Hashable, Sendable, CustomStringConvertible {
  /// How serious the finding is.
  public enum Severity: String, Sendable, Hashable {
    case info
    case warning
  }

  /// The stable code of a finding: `diagnostic.code == .measureLength`.
  public struct Code: RawRepresentable, Hashable, Sendable, CustomStringConvertible {
    /// The code's text, as `"measure-duration"`.
    public let rawValue: String
    /// Creates a code from its text.
    /// - Parameter rawValue: The code's text.
    public init(rawValue: String) { self.rawValue = rawValue }
    public var description: String { rawValue }

    /// A measure's notes don't add up to its time signature.
    public static let measureLength = Code(rawValue: "measure-duration")
    /// A component was placed where it can't be written, and was dropped.
    public static let unsupportedComponent = Code(rawValue: "unsupported-component")
    /// A rhythm pattern's text couldn't all be read, or it was given more pitches than it has hits.
    public static let rhythmPattern = Code(rawValue: "rhythm-pattern")
    /// A note is outside the range of the voice's instrument (``InstrumentSound/range``).
    public static let outOfRange = Code(rawValue: "out-of-range")
    /// An inversion the chord has too few notes for, so the nearest one is used (``Chord/inv(_:)``).
    public static let voicingSkipped = Code(rawValue: "voicing-skipped")
    /// A font family that isn't installed, so the usual font is drawn (``FontSpec/installedFamilies``).
    public static let missingFont = Code(rawValue: "missing-font")
    /// A tuplet that abcjs plays out of time (Docs/KNOWN-ABCJS-ISSUES.md).
    static let tupletTiming = Code(rawValue: "tuplet-timing")
    /// A value music can't have: a tempo or length of 0, an empty chord, two voices of one name.
    static let invalidValue = Code(rawValue: "invalid-value")
    /// A dotted bar line, which is drawn plain (Docs/KNOWN-ABCJS-ISSUES.md).
    static let dottedBarline = Code(rawValue: "dotted-barline")
  }

  /// How serious the finding is.
  public let severity: Severity
  /// What kind of finding it is.
  public let code: Code
  public let message: String
  /// The voice the finding is in, if any.
  public var voice: String?
  /// The measure (1-based, per voice) the finding is in, if any.
  public var measure: Int?

  /// Creates a finding.
  /// - Parameters:
  ///   - severity: How serious it is.
  ///   - code: What kind of finding it is.
  ///   - message: A sentence for a developer.
  ///   - voice: The voice it is in, if any.
  ///   - measure: The measure it is in, if any.
  public init(severity: Severity, code: Code, message: String, voice: String? = nil, measure: Int? = nil) {
    self.severity = severity
    self.code = code
    self.message = message
    self.voice = voice
    self.measure = measure
  }

  public var description: String {
    let place = [voice.map { "voice \($0)" }, measure.map { "measure \($0)" }].compactMap(\.self)
    return "\(severity.rawValue): \(message)" + (place.isEmpty ? "" : " (\(place.joined(separator: ", ")))")
  }
}
