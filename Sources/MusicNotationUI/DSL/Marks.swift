// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// Something written on a note: an articulation, ornament, dynamic, tie, chord symbol or lyric.
/// Made by the ``NoteMarkable`` modifiers (`.staccato()`, `.mf`, `.chordSymbol("G")`).
public struct NoteMark: Sendable, Hashable {
  enum Kind: Sendable, Hashable {
    /// An ABC 2.1 decoration name, written `!name!`.
    case decoration(String)
    case dynamic(Dynamic)
    case tie
    case chordSymbol(String)
    /// Text above the note.
    case text(String)
    case lyric(String)
  }

  let kind: Kind

  init(_ kind: Kind) { self.kind = kind }
}

/// A note or chord that takes articulations, ornaments, dynamics, ties, chord symbols and lyrics.
public protocol NoteMarkable: Sendable {
  /// This element with `mark` added. The modifiers call it; it is not meant to be called directly, so it is left
  /// out of the documentation.
  @_documentation(visibility: internal)
  func marked(_ mark: NoteMark) -> Self
}

public extension NoteMarkable {
  /// A staccato dot.
  func staccato(_ isActive: Bool = true) -> Self { decorated("staccato", isActive) }
  /// An accent (>).
  func accent(_ isActive: Bool = true) -> Self { decorated("accent", isActive) }
  /// A tenuto line.
  func tenuto(_ isActive: Bool = true) -> Self { decorated("tenuto", isActive) }
  /// A fermata.
  func fermata(_ isActive: Bool = true) -> Self { decorated("fermata", isActive) }
  /// A marcato (^).
  func marcato(_ isActive: Bool = true) -> Self { decorated("marcato", isActive) }
  /// An up-bow mark.
  func upBow(_ isActive: Bool = true) -> Self { decorated("upbow", isActive) }
  /// A down-bow mark.
  func downBow(_ isActive: Bool = true) -> Self { decorated("downbow", isActive) }
  /// A breath mark after the note.
  func breathMark(_ isActive: Bool = true) -> Self { decorated("breath", isActive) }
  /// A trill.
  func trill(_ isActive: Bool = true) -> Self { decorated("trill", isActive) }
  /// A mordent.
  func mordent(_ isActive: Bool = true) -> Self { decorated("mordent", isActive) }
  /// A turn.
  func turn(_ isActive: Bool = true) -> Self { decorated("turn", isActive) }
  /// A roll (Irish ornament).
  func roll(_ isActive: Bool = true) -> Self { decorated("roll", isActive) }
  /// Words above the note: `.words("dolce")`.
  func words(_ text: String) -> Self { marked(NoteMark(.text(text))) }

  /// A dynamic marking under the note.
  func dynamic(_ dynamic: Dynamic) -> Self { marked(NoteMark(.dynamic(dynamic))) }
  var pppp: Self { dynamic(.pppp) }
  var ppp: Self { dynamic(.ppp) }
  var pp: Self { dynamic(.pp) }
  var p: Self { dynamic(.p) }
  var mp: Self { dynamic(.mp) }
  var mf: Self { dynamic(.mf) }
  var f: Self { dynamic(.f) }
  var ff: Self { dynamic(.ff) }
  var fff: Self { dynamic(.fff) }
  var ffff: Self { dynamic(.ffff) }
  var sfz: Self { dynamic(.sfz) }

  /// Ties the note to the next one.
  func tied(_ isActive: Bool = true) -> Self { isActive ? marked(NoteMark(.tie)) : self }
  /// A chord symbol above the note: `"G"`, `"Am7"`.
  func chordSymbol(_ text: String) -> Self { marked(NoteMark(.chordSymbol(text))) }
  /// A lyric syllable under the note, spaces included; an empty one leaves the note without. Notes without one in the
  /// voice get none.
  func lyric(_ text: String) -> Self { marked(NoteMark(.lyric(text))) }

  private func decorated(_ name: String, _ isActive: Bool) -> Self {
    isActive ? marked(NoteMark(.decoration(name))) : self
  }
}

extension Note: NoteMarkable {
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> Note {
    var copy = self
    copy.marks.append(mark)
    return copy
  }
}

extension Chord: NoteMarkable {
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> Chord {
    var copy = self
    copy.marks.append(mark)
    return copy
  }
}

/// A note, chord, rest, run of notes or measure whose length can be set with `.quarter`, `.dotted` and the like.
public protocol LengthSettable: Sendable {
  /// This element with the given length.
  func length(_ length: NoteLength) -> Self
  /// The length as written, or `nil` when it takes the length before it.
  var writtenLength: NoteLength? { get }
}

public extension LengthSettable {
  var whole: Self { length(.whole) }
  var half: Self { length(.half) }
  var quarter: Self { length(.quarter) }
  var eighth: Self { length(.eighth) }
  var sixteenth: Self { length(.sixteenth) }
  var thirtySecond: Self { length(.thirtySecond) }
  /// The written length with a dot; unchanged when no length is written.
  var dotted: Self { writtenLength.map { length($0.dotted) } ?? self }
  var dottedWhole: Self { length(.dottedWhole) }
  var dottedHalf: Self { length(.dottedHalf) }
  var dottedQuarter: Self { length(.dottedQuarter) }
  var dottedEighth: Self { length(.dottedEighth) }
  var dottedSixteenth: Self { length(.dottedSixteenth) }
}

extension Note: LengthSettable { public var writtenLength: NoteLength? { duration } }
extension Chord: LengthSettable { public var writtenLength: NoteLength? { duration } }
extension Rest: LengthSettable { public var writtenLength: NoteLength? { duration } }
