// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// Something written on a note: an articulation, ornament, dynamic, tie, chord symbol or lyric.
/// The ``NoteMarkable`` modifiers (`.staccato()`, `.mf`, `.chordSymbol("G")`) write one for you. To choose a mark as the
/// app runs, hold it in a variable and give it to ``NoteMarkable/marked(_:)``.
///
/// ```swift
/// let mark = NoteMark.staccato
/// Note(.c5).marked(mark)         // the same as .staccato()
/// Note(.c5).marked(mark, isOn)   // the same as .staccato(isOn)
/// ```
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
  /// Set for a mark taken away, `.staccato(false)`: a container's own doesn't put it back.
  private(set) var isOff = false

  init(_ kind: Kind) { self.kind = kind }

  /// This mark, taken away.
  var off: NoteMark {
    var copy = self
    copy.isOff = true
    return copy
  }
}

extension [NoteMark] {
  /// Adds the next mark of a chain, which wins over the ones before it.
  mutating func add(_ mark: NoteMark) {
    removeAll { $0.kind == mark.kind && (mark.isOff || $0.isOff) }
    append(mark)
  }
}

extension NoteMarkable {
  /// This element with a container's `mark`, unless `marks`, its own, say otherwise.
  func taking(_ mark: NoteMark, over marks: [NoteMark]) -> Self {
    marks.contains { $0.kind == mark.kind && (mark.isOff || $0.isOff) } ? self : marked(mark)
  }
}

public extension NoteMark {
  /// A staccato dot.
  static let staccato = NoteMark(.decoration("staccato"))
  /// An accent (>).
  static let accent = NoteMark(.decoration("accent"))
  /// A tenuto line.
  static let tenuto = NoteMark(.decoration("tenuto"))
  /// A fermata.
  static let fermata = NoteMark(.decoration("fermata"))
  /// A marcato (^).
  static let marcato = NoteMark(.decoration("marcato"))
  /// An up-bow mark.
  static let upBow = NoteMark(.decoration("upbow"))
  /// A down-bow mark.
  static let downBow = NoteMark(.decoration("downbow"))
  /// A breath mark after the note.
  static let breathMark = NoteMark(.decoration("breath"))
  /// A trill.
  static let trill = NoteMark(.decoration("trill"))
  /// A mordent.
  static let mordent = NoteMark(.decoration("mordent"))
  /// A turn.
  static let turn = NoteMark(.decoration("turn"))
  /// A roll (Irish ornament).
  static let roll = NoteMark(.decoration("roll"))

  /// Every mark that is on or off, for a picker. Each one's ``description`` names it.
  static let allCases: [NoteMark] = [
    .staccato, .accent, .tenuto, .marcato, .fermata, .breathMark, .trill, .mordent, .turn, .roll, .upBow, .downBow,
  ]
}

extension NoteMark: CustomStringConvertible {
  /// A mark of ``allCases`` by its name in code, `upBow`; anything else by what it sets.
  public var description: String {
    switch kind {
    case .decoration("upbow"): "upBow"
    case .decoration("downbow"): "downBow"
    case .decoration("breath"): "breathMark"
    case .decoration(let name): name
    default: "\(kind)"
    }
  }
}

/// A note or chord that takes articulations, ornaments, dynamics, ties, chord symbols and lyrics.
public protocol NoteMarkable: Sendable {
  /// This element with `mark` added, for a mark held in a variable: `Note(.c5).marked(choice)`. The modifiers call it.
  func marked(_ mark: NoteMark) -> Self
}

public extension NoteMarkable {
  /// This element with `mark` when `isActive` is true and without it when it's false: `.marked(.trill, isOn)` is `.trill(isOn)`.
  /// On a note or chord, false also wins over the mark of the run, group or phrase around it.
  func marked(_ mark: NoteMark, _ isActive: Bool) -> Self { marked(isActive ? mark : mark.off) }
  /// This element with every one of `marks`: `.marked([.accent, .trill])`.
  func marked(_ marks: [NoteMark]) -> Self { marks.reduce(self) { $0.marked($1) } }

  /// A staccato dot.
  func staccato(_ isActive: Bool = true) -> Self { marked(.staccato, isActive) }
  /// An accent (>).
  func accent(_ isActive: Bool = true) -> Self { marked(.accent, isActive) }
  /// A tenuto line.
  func tenuto(_ isActive: Bool = true) -> Self { marked(.tenuto, isActive) }
  /// A fermata.
  func fermata(_ isActive: Bool = true) -> Self { marked(.fermata, isActive) }
  /// A marcato (^).
  func marcato(_ isActive: Bool = true) -> Self { marked(.marcato, isActive) }
  /// An up-bow mark.
  func upBow(_ isActive: Bool = true) -> Self { marked(.upBow, isActive) }
  /// A down-bow mark.
  func downBow(_ isActive: Bool = true) -> Self { marked(.downBow, isActive) }
  /// A breath mark after the note.
  func breathMark(_ isActive: Bool = true) -> Self { marked(.breathMark, isActive) }
  /// A trill.
  func trill(_ isActive: Bool = true) -> Self { marked(.trill, isActive) }
  /// A mordent.
  func mordent(_ isActive: Bool = true) -> Self { marked(.mordent, isActive) }
  /// A turn.
  func turn(_ isActive: Bool = true) -> Self { marked(.turn, isActive) }
  /// A roll (Irish ornament).
  func roll(_ isActive: Bool = true) -> Self { marked(.roll, isActive) }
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
  func tied(_ isActive: Bool = true) -> Self { marked(NoteMark(.tie), isActive) }
  /// A chord symbol above the note: `"G"`, `"Am7"`.
  func chordSymbol(_ text: String) -> Self { marked(NoteMark(.chordSymbol(text))) }
  /// A lyric syllable under the note, spaces included; an empty one leaves the note without. Notes without one in the
  /// voice get none.
  func lyric(_ text: String) -> Self { marked(NoteMark(.lyric(text))) }
}

extension Note: NoteMarkable {
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> Note {
    var copy = self
    copy.marks.add(mark)
    return copy
  }
}

extension Chord: NoteMarkable {
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> Chord {
    var copy = self
    copy.marks.add(mark)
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
  /// The written length with `count` dots, for a count held in a variable: `Note(.c).half.dots(2)`; 0 takes a dot away.
  /// Unchanged when no length is written.
  func dots(_ count: Int) -> Self { writtenLength.map { length($0.dots(count)) } ?? self }
  var dottedWhole: Self { length(.dottedWhole) }
  var dottedHalf: Self { length(.dottedHalf) }
  var dottedQuarter: Self { length(.dottedQuarter) }
  var dottedEighth: Self { length(.dottedEighth) }
  var dottedSixteenth: Self { length(.dottedSixteenth) }
}

extension Note: LengthSettable { public var writtenLength: NoteLength? { duration } }
extension Chord: LengthSettable { public var writtenLength: NoteLength? { duration } }
extension Rest: LengthSettable { public var writtenLength: NoteLength? { duration } }
