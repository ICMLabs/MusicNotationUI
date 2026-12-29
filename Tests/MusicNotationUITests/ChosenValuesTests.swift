// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Each choice an app might offer, written with the choice in a variable. This file compiling is the test: a line that
// doesn't is a choice only a fixed name can make. Add a line with every new choice. Not @testable: only the public forms count.
import MusicNotationUI

private enum ChosenValues {
  /// Inversion number.
  static func choice1(n: Int) -> Chord { Chord(.c, .major).inv(n) }
  /// Chord quality chosen.
  static func choice2(q: ChordQuality) -> Chord { Chord(.c, q) }
  /// Chord notes, list.
  static func choice3(p: [Pitch]) -> Chord { Chord(p) }
  /// Accidental on a note.
  static func choice4(a: Accidental) -> Note { Note(.c4).altered(a) }
  /// Accidental on a pitch.
  static func choice5(a: Accidental) -> Pitch { Pitch.c4.altered(a) }
  /// Accidental on a letter.
  static func choice6(a: Accidental) -> NoteLetter { NoteLetter(.c, a) }
  /// Length chosen.
  static func choice7(l: NoteLength) -> Note { Note(.c4).length(l) }
  /// Number of dots.
  static func choice8(n: Int) -> NoteLength { NoteLength.quarter.dots(n) }
  /// Dynamic chosen, note.
  static func choice9(d: Dynamic) -> Note { Note(.c4).dynamic(d) }
  /// Mark chosen.
  static func choice10(m: NoteMark) -> Note { Note(.c4).marked(m) }
  /// Mark on or off.
  static func choice11(m: NoteMark, b: Bool) -> Note { Note(.c4).marked(m, b) }
  /// Marks, list.
  static func choice12(m: [NoteMark]) -> Note { Note(.c4).marked(m) }
  /// Lyrics list.
  static func choice13(w: [String]) -> Notes { Notes(.c, .d).lyrics(w) }
  /// Grace notes list.
  static func choice14(p: [Pitch]) -> Grace { Note(.c4).grace(p) }
  /// Notes list.
  static func choice15(p: [Pitch]) -> Notes { Notes(p) }
  /// Note letters list.
  static func choice16(p: [NoteLetter]) -> Notes { Notes(p) }
  /// Steps list.
  static func choice17(p: [Step]) -> Notes { Notes(p) }
  /// Bar from a list.
  static func choice18(p: [Pitch]) -> Measure { Measure(p) }
  /// Ending numbers list.
  static func choice19(n: [Int]) -> Ending { Ending(n) { Measure { Rest(.whole) } } }
  /// Font for texts, list.
  static func choice20(t: [ScoreText], s: Score) -> Score { s.font("Georgia", for: t) }
  /// Tuplet by numbers.
  static func choice21(a: Int, b: Int) -> Tuplet { Tuplet(a, inTimeOf: b) { Note(.c4) } }
  /// List all dynamics.
  static func choice22() -> [Dynamic] { Dynamic.allCases }
  /// List all accidentals.
  static func choice23() -> [Accidental] { Accidental.allCases }
  /// List all note marks.
  static func choice24() -> [NoteMark] { NoteMark.allCases }
  /// List plain note lengths.
  static func choice25() -> [NoteLength] { NoteLength.allCases }
  /// List chord kinds.
  static func choice26() -> [ChordQuality] { ChordQuality.allCases }
  /// Number of dots, note.
  static func choice27(n: Int) -> Note { Note(.c4).dots(n) }
  /// Grace letters list.
  static func choice28(p: [NoteLetter]) -> Grace { Chord([.c4, .e4]).grace(p) }
  /// Grace steps list.
  static func choice29(p: [Step]) -> Grace { Note(.c4).grace(p) }
  /// Steps list with an octave.
  static func choice30(p: [Step], n: Int?) -> Notes { Notes(p, octave: n) }
  /// Bar from letters.
  static func choice31(p: [NoteLetter]) -> Measure { Measure(p) }
  /// Bar from steps.
  static func choice32(p: [Step]) -> Measure { Measure(p) }
  /// An accidental or none.
  static func choice33(a: Accidental?) -> Note { Note(.c4).altered(a) }
  /// Letter chosen.
  static func choice34(l: NoteLetter) -> Note { Note(l, .quarter) }
  /// Number of bars of rest.
  static func choice35(n: Int) -> Rest { Rest(n) }
  /// Grace style.
  static func choice36(s: GraceStyle) -> Grace { Note(.c4).grace(s) { Note(.b3) } }
  /// List all credit kinds.
  static func choice37(k: Credit.Kind) -> Credit { Credit(k, "x") }
}
