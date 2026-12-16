// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A set of sounding pitches, lowest first, each pitch once: the notes of a chord or a voicing, as a value you can
/// combine and move.
///
/// Two spellings of one sound (C♯4 and D♭4) count as the same pitch; the set keeps the first one it was given.
/// Pitches in different octaves are different members, so C4 and C5 are both kept. For the pitch classes alone, ask
/// for ``pitchClasses``.
///
/// ```swift
/// let cMajor = PitchSet(.c4, .e4, .g4)
/// let aMinor = PitchSet(.a3, .c4, .e4)
/// cMajor.intersection(aMinor)        // C4 E4: the notes they share
/// cMajor + .perfectFifth             // G4 B4 D5
/// Chord(cMajor.union(aMinor)).whole  // A3 C4 E4 G4 as one chord
/// ```
public struct PitchSet: Sendable, Hashable, Sequence {
  /// The pitches, lowest first, each sounding pitch once.
  public let pitches: [Pitch]

  /// The set of `pitches`, in any order; repeats are dropped.
  public init(_ pitches: some Sequence<Pitch>) {
    var seen = Set<Int>()
    self.pitches = pitches.filter { seen.insert($0.midiNoteNumber).inserted }.sorted()
  }

  /// The set of the listed pitches: `PitchSet(.c4, .e4, .g4)`.
  public init(_ pitches: Pitch...) { self.init(pitches) }

  /// How many pitches the set holds.
  public var count: Int { pitches.count }
  /// Whether the set holds no pitches.
  public var isEmpty: Bool { pitches.isEmpty }
  /// The lowest pitch, or `nil` for an empty set.
  public var lowest: Pitch? { pitches.first }
  /// The highest pitch, or `nil` for an empty set.
  public var highest: Pitch? { pitches.last }

  /// The pitch classes the set uses, 0 to 11 (C = 0), ascending, each once: C4, E4 and C5 give `[0, 4]`.
  public var pitchClasses: [Int] { Set(pitches.map(\.chromaticPitchClass)).sorted() }

  /// Whether the set holds `pitch`, in any spelling.
  public func contains(_ pitch: Pitch) -> Bool { pitches.contains { $0.midiNoteNumber == pitch.midiNoteNumber } }

  /// The pitches in either set; where both hold a pitch, this set's spelling is kept.
  public func union(_ other: PitchSet) -> PitchSet { PitchSet(pitches + other.pitches) }

  /// The pitches in both sets, spelled as in this one.
  public func intersection(_ other: PitchSet) -> PitchSet { PitchSet(pitches.filter { other.contains($0) }) }

  /// The pitches in this set and not in `other`.
  public func subtracting(_ other: PitchSet) -> PitchSet { PitchSet(pitches.filter { !other.contains($0) }) }

  /// Every pitch `interval` higher, spelled by the interval: `PitchSet(.c4, .e4) + .majorSecond` is D4 F♯4.
  public static func + (set: PitchSet, interval: Interval) -> PitchSet { PitchSet(set.pitches.map { $0 + interval }) }

  /// Every pitch `interval` lower.
  public static func - (set: PitchSet, interval: Interval) -> PitchSet { PitchSet(set.pitches.map { $0 - interval }) }

  public func makeIterator() -> IndexingIterator<[Pitch]> { pitches.makeIterator() }
}
