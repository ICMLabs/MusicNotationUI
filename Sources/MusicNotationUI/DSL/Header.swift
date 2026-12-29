// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import Foundation

/// The tune's reference number.
public struct ReferenceNumber: HeaderComponent {
  public let value: Int
  public init(_ value: Int) { self.value = value }
}

/// The title, drawn above the music.
public struct Title: HeaderComponent {
  public let value: String
  public init(_ value: some StringProtocol) { self.value = String(value) }
  public init(_ key: LocalizedStringResource) { value = String(localized: key) }
}

/// A second title line.
public struct Subtitle: HeaderComponent {
  public let value: String
  public init(_ value: some StringProtocol) { self.value = String(value) }
  public init(_ key: LocalizedStringResource) { value = String(localized: key) }
}

/// The composer, drawn at the right above the music.
public struct Composer: HeaderComponent {
  public let value: String
  public init(_ value: some StringProtocol) { self.value = String(value) }
  public init(_ key: LocalizedStringResource) { value = String(localized: key) }
}

/// A text about the tune: `Credit(.origin, "Ireland")` says where it comes from.
public struct Credit: HeaderComponent {
  /// What a ``Credit`` says.
  public enum Kind: String, Sendable, Hashable, CaseIterable {
    /// Where the tune comes from.
    case origin
  }

  /// What it says.
  public let kind: Kind
  /// The text.
  public let text: String

  /// Creates the credit from text used as written.
  public init(_ kind: Kind, _ text: some StringProtocol) { (self.kind, self.text) = (kind, String(text)) }
  /// Creates the credit from your app's string catalog, as `Text("…")` looks a literal up.
  public init(_ kind: Kind, _ key: LocalizedStringResource) { self.init(kind, String(localized: key)) }
}

/// The tune's type: a jig, a reel, a waltz.
public struct Rhythm: HeaderComponent {
  public let value: String
  public init(_ value: String) { self.value = value }
  public init(_ style: RhythmStyle) { value = style.rawValue }
}

/// Common tune types for ``Rhythm``.
public enum RhythmStyle: String, Sendable, CaseIterable {
  case jig
  case slipJig = "slip jig"
  case reel
  case hornpipe
  case strathspey
  case polka
  case march
  case waltz
  case mazurka
  case minuet
  case air
  case ballad
  case song
}

/// The time signature: `TimeSignature(6, 8)`, `TimeSignature(.commonTime)`.
///
/// In a ``Voice``, between measures, it changes the meter from the next measure on.
public struct TimeSignature: HeaderComponent {
  public let value: Meter
  public init(_ numerator: Int, _ denominator: Int) { value = .fractional(numerator, denominator) }
  public init(_ value: Meter) { self.value = value }
}

/// The length of a note written without one when nothing before it in the bar gives one. Without it, a quarter.
public struct DefaultNoteLength: HeaderComponent {
  /// The default length.
  public let value: NoteLength
  /// Creates the default note length: `DefaultNoteLength(.eighth)`.
  /// - Parameter value: The length of a note that states none, first in its bar.
  public init(_ value: NoteLength) { self.value = value }
}

/// The key signature. In a ``Voice``, between measures, it changes the key from the next measure on.
public struct Key: HeaderComponent {
  public let value: KeySignature
  public init(_ value: KeySignature) { self.value = value }
}

/// The tempo: `Tempo(120)`, or `Tempo(116, beat: .dottedQuarter)` for a jig.
public struct Tempo: HeaderComponent {
  let bpm: Int
  let beat: NoteLength

  public init(_ bpm: Int, beat: NoteLength = .quarter) {
    self.bpm = bpm
    self.beat = beat
  }
}

/// The clef: in the score, every voice's clef unless a voice sets its own; in a ``Voice``, between measures, a
/// clef change from the next measure on.
public struct Clef: HeaderComponent {
  public let value: ClefKind
  public init(_ value: ClefKind) { self.value = value }
}

extension Key: VoiceComponent {}
extension TimeSignature: VoiceComponent {}
extension Tempo: VoiceComponent {}
extension Clef: VoiceComponent {}
