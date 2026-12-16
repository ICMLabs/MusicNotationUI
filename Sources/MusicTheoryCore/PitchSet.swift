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

// MARK: - Neo-Riemannian transforms

/// The three moves between major and minor triads that change one note by a step and keep the other two: film
/// music's favorite chord changes. Each returns nil unless the set is a major or minor triad (in any voicing and
/// octave), and moves only the note that changes, so the voicing is kept.
///
/// ```swift
/// let c = PitchSet(.c4, .e4, .g4)
/// c.parallel             // C minor: C4 E♭4 G4
/// c.relative             // A minor: C4 E4 A4
/// c.leadingToneExchange  // E minor: B3 E4 G4
/// ```
public extension PitchSet {
  /// P: major to minor on the same root, or back, by moving the third a half step.
  var parallel: PitchSet? {
    transformed { role, isMajor in role == .third ? (isMajor ? (Interval.augmentedUnison, -1) : (.augmentedUnison, 1)) : nil }
  }

  /// R: a major triad to its relative minor (C to Am, the fifth up a whole step), or a minor triad to its relative
  /// major (Am to C, the root down a whole step).
  var relative: PitchSet? {
    transformed { role, isMajor in
      isMajor ? (role == .fifth ? (Interval.majorSecond, 1) : nil) : (role == .root ? (.majorSecond, -1) : nil)
    }
  }

  /// L: a major triad to the minor triad on its third (C to Em, the root down a half step), or a minor triad to the
  /// major triad a major third below (Em to C, the fifth up a half step).
  var leadingToneExchange: PitchSet? {
    transformed { role, isMajor in
      isMajor ? (role == .root ? (Interval.minorSecond, -1) : nil) : (role == .fifth ? (.minorSecond, 1) : nil)
    }
  }
}

private enum TriadRole { case root, third, fifth }

extension PitchSet {
  /// The set with each note moved by `move` (an interval and a direction, +1 up or −1 down) for its role in the
  /// triad; nil when the set isn't a major or minor triad.
  private func transformed(_ move: (TriadRole, Bool) -> (Interval, Int)?) -> PitchSet? {
    let classes = Set(pitchClasses)
    guard classes.count == 3, let (root, isMajor) = classes.lazy.compactMap({ r -> (Int, Bool)? in
      if classes == [r, (r + 4) % 12, (r + 7) % 12] { return (r, true) }
      if classes == [r, (r + 3) % 12, (r + 7) % 12] { return (r, false) }
      return nil
    }).first else { return nil }
    return PitchSet(pitches.map { pitch in
      let role: TriadRole = switch (pitch.chromaticPitchClass - root + 12) % 12 {
      case 0: .root
      case 7: .fifth
      default: .third
      }
      guard let (interval, direction) = move(role, isMajor) else { return pitch }
      return direction > 0 ? pitch + interval : pitch - interval
    })
  }
}
