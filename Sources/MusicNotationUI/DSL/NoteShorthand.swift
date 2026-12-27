// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Note shorthand: a pitch name stands for a note of that pitch wherever a note fits, as SwiftUI's
// `.buttonStyle(.bordered)` does, so a measure reads as the music does:
//
//     Measure { .c4; .e4.half; .f4.sharp; .rest(.quarter); .chord(.c4, .e4, .g4) }
//     Chord { .c4; .e4; .g4 }
//
// Generated from the pitch constants: one name per white key, C0…B8. Each name is declared on `Note` and on both
// builder protocols, so `Note.c4`, `[Note] = [.c4]`, a measure and a chord all find it.

import SwiftUI

/// Notes named by pitch: `Note.c4` is `Note(.c4)`.
public extension Note {
  /// A C0 note.
  static var c0: Note { Note(.c0) }
  /// A D0 note.
  static var d0: Note { Note(.d0) }
  /// A E0 note.
  static var e0: Note { Note(.e0) }
  /// A F0 note.
  static var f0: Note { Note(.f0) }
  /// A G0 note.
  static var g0: Note { Note(.g0) }
  /// A A0 note.
  static var a0: Note { Note(.a0) }
  /// A B0 note.
  static var b0: Note { Note(.b0) }
  /// A C1 note.
  static var c1: Note { Note(.c1) }
  /// A D1 note.
  static var d1: Note { Note(.d1) }
  /// A E1 note.
  static var e1: Note { Note(.e1) }
  /// A F1 note.
  static var f1: Note { Note(.f1) }
  /// A G1 note.
  static var g1: Note { Note(.g1) }
  /// A A1 note.
  static var a1: Note { Note(.a1) }
  /// A B1 note.
  static var b1: Note { Note(.b1) }
  /// A C2 note.
  static var c2: Note { Note(.c2) }
  /// A D2 note.
  static var d2: Note { Note(.d2) }
  /// A E2 note.
  static var e2: Note { Note(.e2) }
  /// A F2 note.
  static var f2: Note { Note(.f2) }
  /// A G2 note.
  static var g2: Note { Note(.g2) }
  /// A A2 note.
  static var a2: Note { Note(.a2) }
  /// A B2 note.
  static var b2: Note { Note(.b2) }
  /// A C3 note.
  static var c3: Note { Note(.c3) }
  /// A D3 note.
  static var d3: Note { Note(.d3) }
  /// A E3 note.
  static var e3: Note { Note(.e3) }
  /// A F3 note.
  static var f3: Note { Note(.f3) }
  /// A G3 note.
  static var g3: Note { Note(.g3) }
  /// A A3 note.
  static var a3: Note { Note(.a3) }
  /// A B3 note.
  static var b3: Note { Note(.b3) }
  /// A C4 note.
  static var c4: Note { Note(.c4) }
  /// A D4 note.
  static var d4: Note { Note(.d4) }
  /// A E4 note.
  static var e4: Note { Note(.e4) }
  /// A F4 note.
  static var f4: Note { Note(.f4) }
  /// A G4 note.
  static var g4: Note { Note(.g4) }
  /// A A4 note.
  static var a4: Note { Note(.a4) }
  /// A B4 note.
  static var b4: Note { Note(.b4) }
  /// A C5 note.
  static var c5: Note { Note(.c5) }
  /// A D5 note.
  static var d5: Note { Note(.d5) }
  /// A E5 note.
  static var e5: Note { Note(.e5) }
  /// A F5 note.
  static var f5: Note { Note(.f5) }
  /// A G5 note.
  static var g5: Note { Note(.g5) }
  /// A A5 note.
  static var a5: Note { Note(.a5) }
  /// A B5 note.
  static var b5: Note { Note(.b5) }
  /// A C6 note.
  static var c6: Note { Note(.c6) }
  /// A D6 note.
  static var d6: Note { Note(.d6) }
  /// A E6 note.
  static var e6: Note { Note(.e6) }
  /// A F6 note.
  static var f6: Note { Note(.f6) }
  /// A G6 note.
  static var g6: Note { Note(.g6) }
  /// A A6 note.
  static var a6: Note { Note(.a6) }
  /// A B6 note.
  static var b6: Note { Note(.b6) }
  /// A C7 note.
  static var c7: Note { Note(.c7) }
  /// A D7 note.
  static var d7: Note { Note(.d7) }
  /// A E7 note.
  static var e7: Note { Note(.e7) }
  /// A F7 note.
  static var f7: Note { Note(.f7) }
  /// A G7 note.
  static var g7: Note { Note(.g7) }
  /// A A7 note.
  static var a7: Note { Note(.a7) }
  /// A B7 note.
  static var b7: Note { Note(.b7) }
  /// A C8 note.
  static var c8: Note { Note(.c8) }
  /// A D8 note.
  static var d8: Note { Note(.d8) }
  /// A E8 note.
  static var e8: Note { Note(.e8) }
  /// A F8 note.
  static var f8: Note { Note(.f8) }
  /// A G8 note.
  static var g8: Note { Note(.g8) }
  /// A A8 note.
  static var a8: Note { Note(.a8) }
  /// A B8 note.
  static var b8: Note { Note(.b8) }
}

public extension Note {
  /// This note sharpened. Replaces any accidental already set: `.f4.sharp`.
  var sharp: Note { withAccidental(.sharp) }
  /// This note flattened. Replaces any accidental already set: `.f4.sharp`.
  var flat: Note { withAccidental(.flat) }
  /// This note with a written natural. Replaces any accidental already set: `.f4.sharp`.
  var natural: Note { withAccidental(.natural) }
  /// This note double-sharpened. Replaces any accidental already set: `.f4.sharp`.
  var doubleSharp: Note { withAccidental(.doubleSharp) }
  /// This note double-flattened. Replaces any accidental already set: `.f4.sharp`.
  var doubleFlat: Note { withAccidental(.doubleFlat) }
  /// This note with `accidental`, for one held in a variable: `Note(.f4).altered(sign)`; nil for none.
  func altered(_ accidental: Accidental?) -> Note { withAccidental(accidental) }
}

/// A note named by its pitch inside a measure: `Measure { .c4; .e4.half }`.
public extension MeasureComponent where Self == Note {
  /// A C0 note.
  static var c0: Note { Note(.c0) }
  /// A D0 note.
  static var d0: Note { Note(.d0) }
  /// A E0 note.
  static var e0: Note { Note(.e0) }
  /// A F0 note.
  static var f0: Note { Note(.f0) }
  /// A G0 note.
  static var g0: Note { Note(.g0) }
  /// A A0 note.
  static var a0: Note { Note(.a0) }
  /// A B0 note.
  static var b0: Note { Note(.b0) }
  /// A C1 note.
  static var c1: Note { Note(.c1) }
  /// A D1 note.
  static var d1: Note { Note(.d1) }
  /// A E1 note.
  static var e1: Note { Note(.e1) }
  /// A F1 note.
  static var f1: Note { Note(.f1) }
  /// A G1 note.
  static var g1: Note { Note(.g1) }
  /// A A1 note.
  static var a1: Note { Note(.a1) }
  /// A B1 note.
  static var b1: Note { Note(.b1) }
  /// A C2 note.
  static var c2: Note { Note(.c2) }
  /// A D2 note.
  static var d2: Note { Note(.d2) }
  /// A E2 note.
  static var e2: Note { Note(.e2) }
  /// A F2 note.
  static var f2: Note { Note(.f2) }
  /// A G2 note.
  static var g2: Note { Note(.g2) }
  /// A A2 note.
  static var a2: Note { Note(.a2) }
  /// A B2 note.
  static var b2: Note { Note(.b2) }
  /// A C3 note.
  static var c3: Note { Note(.c3) }
  /// A D3 note.
  static var d3: Note { Note(.d3) }
  /// A E3 note.
  static var e3: Note { Note(.e3) }
  /// A F3 note.
  static var f3: Note { Note(.f3) }
  /// A G3 note.
  static var g3: Note { Note(.g3) }
  /// A A3 note.
  static var a3: Note { Note(.a3) }
  /// A B3 note.
  static var b3: Note { Note(.b3) }
  /// A C4 note.
  static var c4: Note { Note(.c4) }
  /// A D4 note.
  static var d4: Note { Note(.d4) }
  /// A E4 note.
  static var e4: Note { Note(.e4) }
  /// A F4 note.
  static var f4: Note { Note(.f4) }
  /// A G4 note.
  static var g4: Note { Note(.g4) }
  /// A A4 note.
  static var a4: Note { Note(.a4) }
  /// A B4 note.
  static var b4: Note { Note(.b4) }
  /// A C5 note.
  static var c5: Note { Note(.c5) }
  /// A D5 note.
  static var d5: Note { Note(.d5) }
  /// A E5 note.
  static var e5: Note { Note(.e5) }
  /// A F5 note.
  static var f5: Note { Note(.f5) }
  /// A G5 note.
  static var g5: Note { Note(.g5) }
  /// A A5 note.
  static var a5: Note { Note(.a5) }
  /// A B5 note.
  static var b5: Note { Note(.b5) }
  /// A C6 note.
  static var c6: Note { Note(.c6) }
  /// A D6 note.
  static var d6: Note { Note(.d6) }
  /// A E6 note.
  static var e6: Note { Note(.e6) }
  /// A F6 note.
  static var f6: Note { Note(.f6) }
  /// A G6 note.
  static var g6: Note { Note(.g6) }
  /// A A6 note.
  static var a6: Note { Note(.a6) }
  /// A B6 note.
  static var b6: Note { Note(.b6) }
  /// A C7 note.
  static var c7: Note { Note(.c7) }
  /// A D7 note.
  static var d7: Note { Note(.d7) }
  /// A E7 note.
  static var e7: Note { Note(.e7) }
  /// A F7 note.
  static var f7: Note { Note(.f7) }
  /// A G7 note.
  static var g7: Note { Note(.g7) }
  /// A A7 note.
  static var a7: Note { Note(.a7) }
  /// A B7 note.
  static var b7: Note { Note(.b7) }
  /// A C8 note.
  static var c8: Note { Note(.c8) }
  /// A D8 note.
  static var d8: Note { Note(.d8) }
  /// A E8 note.
  static var e8: Note { Note(.e8) }
  /// A F8 note.
  static var f8: Note { Note(.f8) }
  /// A G8 note.
  static var g8: Note { Note(.g8) }
  /// A A8 note.
  static var a8: Note { Note(.a8) }
  /// A B8 note.
  static var b8: Note { Note(.b8) }
}

/// A note named by its pitch inside a chord: `Chord { .c4; .e4; .g4 }`.
public extension ChordComponent where Self == Note {
  /// A C0 note.
  static var c0: Note { Note(.c0) }
  /// A D0 note.
  static var d0: Note { Note(.d0) }
  /// A E0 note.
  static var e0: Note { Note(.e0) }
  /// A F0 note.
  static var f0: Note { Note(.f0) }
  /// A G0 note.
  static var g0: Note { Note(.g0) }
  /// A A0 note.
  static var a0: Note { Note(.a0) }
  /// A B0 note.
  static var b0: Note { Note(.b0) }
  /// A C1 note.
  static var c1: Note { Note(.c1) }
  /// A D1 note.
  static var d1: Note { Note(.d1) }
  /// A E1 note.
  static var e1: Note { Note(.e1) }
  /// A F1 note.
  static var f1: Note { Note(.f1) }
  /// A G1 note.
  static var g1: Note { Note(.g1) }
  /// A A1 note.
  static var a1: Note { Note(.a1) }
  /// A B1 note.
  static var b1: Note { Note(.b1) }
  /// A C2 note.
  static var c2: Note { Note(.c2) }
  /// A D2 note.
  static var d2: Note { Note(.d2) }
  /// A E2 note.
  static var e2: Note { Note(.e2) }
  /// A F2 note.
  static var f2: Note { Note(.f2) }
  /// A G2 note.
  static var g2: Note { Note(.g2) }
  /// A A2 note.
  static var a2: Note { Note(.a2) }
  /// A B2 note.
  static var b2: Note { Note(.b2) }
  /// A C3 note.
  static var c3: Note { Note(.c3) }
  /// A D3 note.
  static var d3: Note { Note(.d3) }
  /// A E3 note.
  static var e3: Note { Note(.e3) }
  /// A F3 note.
  static var f3: Note { Note(.f3) }
  /// A G3 note.
  static var g3: Note { Note(.g3) }
  /// A A3 note.
  static var a3: Note { Note(.a3) }
  /// A B3 note.
  static var b3: Note { Note(.b3) }
  /// A C4 note.
  static var c4: Note { Note(.c4) }
  /// A D4 note.
  static var d4: Note { Note(.d4) }
  /// A E4 note.
  static var e4: Note { Note(.e4) }
  /// A F4 note.
  static var f4: Note { Note(.f4) }
  /// A G4 note.
  static var g4: Note { Note(.g4) }
  /// A A4 note.
  static var a4: Note { Note(.a4) }
  /// A B4 note.
  static var b4: Note { Note(.b4) }
  /// A C5 note.
  static var c5: Note { Note(.c5) }
  /// A D5 note.
  static var d5: Note { Note(.d5) }
  /// A E5 note.
  static var e5: Note { Note(.e5) }
  /// A F5 note.
  static var f5: Note { Note(.f5) }
  /// A G5 note.
  static var g5: Note { Note(.g5) }
  /// A A5 note.
  static var a5: Note { Note(.a5) }
  /// A B5 note.
  static var b5: Note { Note(.b5) }
  /// A C6 note.
  static var c6: Note { Note(.c6) }
  /// A D6 note.
  static var d6: Note { Note(.d6) }
  /// A E6 note.
  static var e6: Note { Note(.e6) }
  /// A F6 note.
  static var f6: Note { Note(.f6) }
  /// A G6 note.
  static var g6: Note { Note(.g6) }
  /// A A6 note.
  static var a6: Note { Note(.a6) }
  /// A B6 note.
  static var b6: Note { Note(.b6) }
  /// A C7 note.
  static var c7: Note { Note(.c7) }
  /// A D7 note.
  static var d7: Note { Note(.d7) }
  /// A E7 note.
  static var e7: Note { Note(.e7) }
  /// A F7 note.
  static var f7: Note { Note(.f7) }
  /// A G7 note.
  static var g7: Note { Note(.g7) }
  /// A A7 note.
  static var a7: Note { Note(.a7) }
  /// A B7 note.
  static var b7: Note { Note(.b7) }
  /// A C8 note.
  static var c8: Note { Note(.c8) }
  /// A D8 note.
  static var d8: Note { Note(.d8) }
  /// A E8 note.
  static var e8: Note { Note(.e8) }
  /// A F8 note.
  static var f8: Note { Note(.f8) }
  /// A G8 note.
  static var g8: Note { Note(.g8) }
  /// A A8 note.
  static var a8: Note { Note(.a8) }
  /// A B8 note.
  static var b8: Note { Note(.b8) }
}

/// A rest inside a measure: `Measure { .c4; .rest(.quarter) }`.
public extension MeasureComponent where Self == Rest {
  /// A rest of `length`; `nil` takes the length before it.
  static func rest(_ length: NoteLength? = nil) -> Rest { Rest(length) }
}

/// A chord inside a measure: `Measure { .chord(.c4, .e4, .g4) }`.
public extension MeasureComponent where Self == Chord {
  /// A chord of the listed pitches, in the order written.
  static func chord(_ pitches: Pitch...) -> Chord { Chord(pitches) }
}

extension Note {
  /// This note with `accidental` written in place of any it had.
  fileprivate func withAccidental(_ accidental: Accidental?) -> Note {
    var copy = self
    copy.accidental = accidental
    return copy
  }
}
