// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Sharps and flats as short names: a letter, `s` for sharp or `b` for flat, then the octave. `.fs5` is F sharp 5, `.bb4` is
// B flat 4, and `.fs` and `.bb` have no octave. `.sharp` and `.flat` stay for a pitch your code computes, beside `.natural`,
// `.doubleSharp` and `.doubleFlat`. Generated: one name per letter, sign and octave, declared wherever the plain names are.

public extension NoteLetter {
  /// C sharp.
  static let cs = NoteLetter(.c, .sharp)
  /// D sharp.
  static let ds = NoteLetter(.d, .sharp)
  /// E sharp.
  static let es = NoteLetter(.e, .sharp)
  /// F sharp.
  static let fs = NoteLetter(.f, .sharp)
  /// G sharp.
  static let gs = NoteLetter(.g, .sharp)
  /// A sharp.
  static let `as` = NoteLetter(.a, .sharp)
  /// B sharp.
  static let bs = NoteLetter(.b, .sharp)
  /// C flat.
  static let cb = NoteLetter(.c, .flat)
  /// D flat.
  static let db = NoteLetter(.d, .flat)
  /// E flat.
  static let eb = NoteLetter(.e, .flat)
  /// F flat.
  static let fb = NoteLetter(.f, .flat)
  /// G flat.
  static let gb = NoteLetter(.g, .flat)
  /// A flat.
  static let ab = NoteLetter(.a, .flat)
  /// B flat.
  static let bb = NoteLetter(.b, .flat)
}

public extension Pitch {
  /// C sharp 0.
  static let cs0 = Pitch(step: .c, accidental: .sharp, octave: -4)
  /// D sharp 0.
  static let ds0 = Pitch(step: .d, accidental: .sharp, octave: -4)
  /// E sharp 0.
  static let es0 = Pitch(step: .e, accidental: .sharp, octave: -4)
  /// F sharp 0.
  static let fs0 = Pitch(step: .f, accidental: .sharp, octave: -4)
  /// G sharp 0.
  static let gs0 = Pitch(step: .g, accidental: .sharp, octave: -4)
  /// A sharp 0.
  static let as0 = Pitch(step: .a, accidental: .sharp, octave: -4)
  /// B sharp 0.
  static let bs0 = Pitch(step: .b, accidental: .sharp, octave: -4)
  /// C flat 0.
  static let cb0 = Pitch(step: .c, accidental: .flat, octave: -4)
  /// D flat 0.
  static let db0 = Pitch(step: .d, accidental: .flat, octave: -4)
  /// E flat 0.
  static let eb0 = Pitch(step: .e, accidental: .flat, octave: -4)
  /// F flat 0.
  static let fb0 = Pitch(step: .f, accidental: .flat, octave: -4)
  /// G flat 0.
  static let gb0 = Pitch(step: .g, accidental: .flat, octave: -4)
  /// A flat 0.
  static let ab0 = Pitch(step: .a, accidental: .flat, octave: -4)
  /// B flat 0.
  static let bb0 = Pitch(step: .b, accidental: .flat, octave: -4)
  /// C sharp 1.
  static let cs1 = Pitch(step: .c, accidental: .sharp, octave: -3)
  /// D sharp 1.
  static let ds1 = Pitch(step: .d, accidental: .sharp, octave: -3)
  /// E sharp 1.
  static let es1 = Pitch(step: .e, accidental: .sharp, octave: -3)
  /// F sharp 1.
  static let fs1 = Pitch(step: .f, accidental: .sharp, octave: -3)
  /// G sharp 1.
  static let gs1 = Pitch(step: .g, accidental: .sharp, octave: -3)
  /// A sharp 1.
  static let as1 = Pitch(step: .a, accidental: .sharp, octave: -3)
  /// B sharp 1.
  static let bs1 = Pitch(step: .b, accidental: .sharp, octave: -3)
  /// C flat 1.
  static let cb1 = Pitch(step: .c, accidental: .flat, octave: -3)
  /// D flat 1.
  static let db1 = Pitch(step: .d, accidental: .flat, octave: -3)
  /// E flat 1.
  static let eb1 = Pitch(step: .e, accidental: .flat, octave: -3)
  /// F flat 1.
  static let fb1 = Pitch(step: .f, accidental: .flat, octave: -3)
  /// G flat 1.
  static let gb1 = Pitch(step: .g, accidental: .flat, octave: -3)
  /// A flat 1.
  static let ab1 = Pitch(step: .a, accidental: .flat, octave: -3)
  /// B flat 1.
  static let bb1 = Pitch(step: .b, accidental: .flat, octave: -3)
  /// C sharp 2.
  static let cs2 = Pitch(step: .c, accidental: .sharp, octave: -2)
  /// D sharp 2.
  static let ds2 = Pitch(step: .d, accidental: .sharp, octave: -2)
  /// E sharp 2.
  static let es2 = Pitch(step: .e, accidental: .sharp, octave: -2)
  /// F sharp 2.
  static let fs2 = Pitch(step: .f, accidental: .sharp, octave: -2)
  /// G sharp 2.
  static let gs2 = Pitch(step: .g, accidental: .sharp, octave: -2)
  /// A sharp 2.
  static let as2 = Pitch(step: .a, accidental: .sharp, octave: -2)
  /// B sharp 2.
  static let bs2 = Pitch(step: .b, accidental: .sharp, octave: -2)
  /// C flat 2.
  static let cb2 = Pitch(step: .c, accidental: .flat, octave: -2)
  /// D flat 2.
  static let db2 = Pitch(step: .d, accidental: .flat, octave: -2)
  /// E flat 2.
  static let eb2 = Pitch(step: .e, accidental: .flat, octave: -2)
  /// F flat 2.
  static let fb2 = Pitch(step: .f, accidental: .flat, octave: -2)
  /// G flat 2.
  static let gb2 = Pitch(step: .g, accidental: .flat, octave: -2)
  /// A flat 2.
  static let ab2 = Pitch(step: .a, accidental: .flat, octave: -2)
  /// B flat 2.
  static let bb2 = Pitch(step: .b, accidental: .flat, octave: -2)
  /// C sharp 3.
  static let cs3 = Pitch(step: .c, accidental: .sharp, octave: -1)
  /// D sharp 3.
  static let ds3 = Pitch(step: .d, accidental: .sharp, octave: -1)
  /// E sharp 3.
  static let es3 = Pitch(step: .e, accidental: .sharp, octave: -1)
  /// F sharp 3.
  static let fs3 = Pitch(step: .f, accidental: .sharp, octave: -1)
  /// G sharp 3.
  static let gs3 = Pitch(step: .g, accidental: .sharp, octave: -1)
  /// A sharp 3.
  static let as3 = Pitch(step: .a, accidental: .sharp, octave: -1)
  /// B sharp 3.
  static let bs3 = Pitch(step: .b, accidental: .sharp, octave: -1)
  /// C flat 3.
  static let cb3 = Pitch(step: .c, accidental: .flat, octave: -1)
  /// D flat 3.
  static let db3 = Pitch(step: .d, accidental: .flat, octave: -1)
  /// E flat 3.
  static let eb3 = Pitch(step: .e, accidental: .flat, octave: -1)
  /// F flat 3.
  static let fb3 = Pitch(step: .f, accidental: .flat, octave: -1)
  /// G flat 3.
  static let gb3 = Pitch(step: .g, accidental: .flat, octave: -1)
  /// A flat 3.
  static let ab3 = Pitch(step: .a, accidental: .flat, octave: -1)
  /// B flat 3.
  static let bb3 = Pitch(step: .b, accidental: .flat, octave: -1)
  /// C sharp 4.
  static let cs4 = Pitch(step: .c, accidental: .sharp, octave: 0)
  /// D sharp 4.
  static let ds4 = Pitch(step: .d, accidental: .sharp, octave: 0)
  /// E sharp 4.
  static let es4 = Pitch(step: .e, accidental: .sharp, octave: 0)
  /// F sharp 4.
  static let fs4 = Pitch(step: .f, accidental: .sharp, octave: 0)
  /// G sharp 4.
  static let gs4 = Pitch(step: .g, accidental: .sharp, octave: 0)
  /// A sharp 4.
  static let as4 = Pitch(step: .a, accidental: .sharp, octave: 0)
  /// B sharp 4.
  static let bs4 = Pitch(step: .b, accidental: .sharp, octave: 0)
  /// C flat 4.
  static let cb4 = Pitch(step: .c, accidental: .flat, octave: 0)
  /// D flat 4.
  static let db4 = Pitch(step: .d, accidental: .flat, octave: 0)
  /// E flat 4.
  static let eb4 = Pitch(step: .e, accidental: .flat, octave: 0)
  /// F flat 4.
  static let fb4 = Pitch(step: .f, accidental: .flat, octave: 0)
  /// G flat 4.
  static let gb4 = Pitch(step: .g, accidental: .flat, octave: 0)
  /// A flat 4.
  static let ab4 = Pitch(step: .a, accidental: .flat, octave: 0)
  /// B flat 4.
  static let bb4 = Pitch(step: .b, accidental: .flat, octave: 0)
  /// C sharp 5.
  static let cs5 = Pitch(step: .c, accidental: .sharp, octave: 1)
  /// D sharp 5.
  static let ds5 = Pitch(step: .d, accidental: .sharp, octave: 1)
  /// E sharp 5.
  static let es5 = Pitch(step: .e, accidental: .sharp, octave: 1)
  /// F sharp 5.
  static let fs5 = Pitch(step: .f, accidental: .sharp, octave: 1)
  /// G sharp 5.
  static let gs5 = Pitch(step: .g, accidental: .sharp, octave: 1)
  /// A sharp 5.
  static let as5 = Pitch(step: .a, accidental: .sharp, octave: 1)
  /// B sharp 5.
  static let bs5 = Pitch(step: .b, accidental: .sharp, octave: 1)
  /// C flat 5.
  static let cb5 = Pitch(step: .c, accidental: .flat, octave: 1)
  /// D flat 5.
  static let db5 = Pitch(step: .d, accidental: .flat, octave: 1)
  /// E flat 5.
  static let eb5 = Pitch(step: .e, accidental: .flat, octave: 1)
  /// F flat 5.
  static let fb5 = Pitch(step: .f, accidental: .flat, octave: 1)
  /// G flat 5.
  static let gb5 = Pitch(step: .g, accidental: .flat, octave: 1)
  /// A flat 5.
  static let ab5 = Pitch(step: .a, accidental: .flat, octave: 1)
  /// B flat 5.
  static let bb5 = Pitch(step: .b, accidental: .flat, octave: 1)
  /// C sharp 6.
  static let cs6 = Pitch(step: .c, accidental: .sharp, octave: 2)
  /// D sharp 6.
  static let ds6 = Pitch(step: .d, accidental: .sharp, octave: 2)
  /// E sharp 6.
  static let es6 = Pitch(step: .e, accidental: .sharp, octave: 2)
  /// F sharp 6.
  static let fs6 = Pitch(step: .f, accidental: .sharp, octave: 2)
  /// G sharp 6.
  static let gs6 = Pitch(step: .g, accidental: .sharp, octave: 2)
  /// A sharp 6.
  static let as6 = Pitch(step: .a, accidental: .sharp, octave: 2)
  /// B sharp 6.
  static let bs6 = Pitch(step: .b, accidental: .sharp, octave: 2)
  /// C flat 6.
  static let cb6 = Pitch(step: .c, accidental: .flat, octave: 2)
  /// D flat 6.
  static let db6 = Pitch(step: .d, accidental: .flat, octave: 2)
  /// E flat 6.
  static let eb6 = Pitch(step: .e, accidental: .flat, octave: 2)
  /// F flat 6.
  static let fb6 = Pitch(step: .f, accidental: .flat, octave: 2)
  /// G flat 6.
  static let gb6 = Pitch(step: .g, accidental: .flat, octave: 2)
  /// A flat 6.
  static let ab6 = Pitch(step: .a, accidental: .flat, octave: 2)
  /// B flat 6.
  static let bb6 = Pitch(step: .b, accidental: .flat, octave: 2)
  /// C sharp 7.
  static let cs7 = Pitch(step: .c, accidental: .sharp, octave: 3)
  /// D sharp 7.
  static let ds7 = Pitch(step: .d, accidental: .sharp, octave: 3)
  /// E sharp 7.
  static let es7 = Pitch(step: .e, accidental: .sharp, octave: 3)
  /// F sharp 7.
  static let fs7 = Pitch(step: .f, accidental: .sharp, octave: 3)
  /// G sharp 7.
  static let gs7 = Pitch(step: .g, accidental: .sharp, octave: 3)
  /// A sharp 7.
  static let as7 = Pitch(step: .a, accidental: .sharp, octave: 3)
  /// B sharp 7.
  static let bs7 = Pitch(step: .b, accidental: .sharp, octave: 3)
  /// C flat 7.
  static let cb7 = Pitch(step: .c, accidental: .flat, octave: 3)
  /// D flat 7.
  static let db7 = Pitch(step: .d, accidental: .flat, octave: 3)
  /// E flat 7.
  static let eb7 = Pitch(step: .e, accidental: .flat, octave: 3)
  /// F flat 7.
  static let fb7 = Pitch(step: .f, accidental: .flat, octave: 3)
  /// G flat 7.
  static let gb7 = Pitch(step: .g, accidental: .flat, octave: 3)
  /// A flat 7.
  static let ab7 = Pitch(step: .a, accidental: .flat, octave: 3)
  /// B flat 7.
  static let bb7 = Pitch(step: .b, accidental: .flat, octave: 3)
  /// C sharp 8.
  static let cs8 = Pitch(step: .c, accidental: .sharp, octave: 4)
  /// D sharp 8.
  static let ds8 = Pitch(step: .d, accidental: .sharp, octave: 4)
  /// E sharp 8.
  static let es8 = Pitch(step: .e, accidental: .sharp, octave: 4)
  /// F sharp 8.
  static let fs8 = Pitch(step: .f, accidental: .sharp, octave: 4)
  /// G sharp 8.
  static let gs8 = Pitch(step: .g, accidental: .sharp, octave: 4)
  /// A sharp 8.
  static let as8 = Pitch(step: .a, accidental: .sharp, octave: 4)
  /// B sharp 8.
  static let bs8 = Pitch(step: .b, accidental: .sharp, octave: 4)
  /// C flat 8.
  static let cb8 = Pitch(step: .c, accidental: .flat, octave: 4)
  /// D flat 8.
  static let db8 = Pitch(step: .d, accidental: .flat, octave: 4)
  /// E flat 8.
  static let eb8 = Pitch(step: .e, accidental: .flat, octave: 4)
  /// F flat 8.
  static let fb8 = Pitch(step: .f, accidental: .flat, octave: 4)
  /// G flat 8.
  static let gb8 = Pitch(step: .g, accidental: .flat, octave: 4)
  /// A flat 8.
  static let ab8 = Pitch(step: .a, accidental: .flat, octave: 4)
  /// B flat 8.
  static let bb8 = Pitch(step: .b, accidental: .flat, octave: 4)
}

public extension Note {
  /// A C sharp 0 note.
  static var cs0: Note { Note(.cs0) }
  /// A D sharp 0 note.
  static var ds0: Note { Note(.ds0) }
  /// An E sharp 0 note.
  static var es0: Note { Note(.es0) }
  /// An F sharp 0 note.
  static var fs0: Note { Note(.fs0) }
  /// A G sharp 0 note.
  static var gs0: Note { Note(.gs0) }
  /// An A sharp 0 note.
  static var as0: Note { Note(.as0) }
  /// A B sharp 0 note.
  static var bs0: Note { Note(.bs0) }
  /// A C flat 0 note.
  static var cb0: Note { Note(.cb0) }
  /// A D flat 0 note.
  static var db0: Note { Note(.db0) }
  /// An E flat 0 note.
  static var eb0: Note { Note(.eb0) }
  /// An F flat 0 note.
  static var fb0: Note { Note(.fb0) }
  /// A G flat 0 note.
  static var gb0: Note { Note(.gb0) }
  /// An A flat 0 note.
  static var ab0: Note { Note(.ab0) }
  /// A B flat 0 note.
  static var bb0: Note { Note(.bb0) }
  /// A C sharp 1 note.
  static var cs1: Note { Note(.cs1) }
  /// A D sharp 1 note.
  static var ds1: Note { Note(.ds1) }
  /// An E sharp 1 note.
  static var es1: Note { Note(.es1) }
  /// An F sharp 1 note.
  static var fs1: Note { Note(.fs1) }
  /// A G sharp 1 note.
  static var gs1: Note { Note(.gs1) }
  /// An A sharp 1 note.
  static var as1: Note { Note(.as1) }
  /// A B sharp 1 note.
  static var bs1: Note { Note(.bs1) }
  /// A C flat 1 note.
  static var cb1: Note { Note(.cb1) }
  /// A D flat 1 note.
  static var db1: Note { Note(.db1) }
  /// An E flat 1 note.
  static var eb1: Note { Note(.eb1) }
  /// An F flat 1 note.
  static var fb1: Note { Note(.fb1) }
  /// A G flat 1 note.
  static var gb1: Note { Note(.gb1) }
  /// An A flat 1 note.
  static var ab1: Note { Note(.ab1) }
  /// A B flat 1 note.
  static var bb1: Note { Note(.bb1) }
  /// A C sharp 2 note.
  static var cs2: Note { Note(.cs2) }
  /// A D sharp 2 note.
  static var ds2: Note { Note(.ds2) }
  /// An E sharp 2 note.
  static var es2: Note { Note(.es2) }
  /// An F sharp 2 note.
  static var fs2: Note { Note(.fs2) }
  /// A G sharp 2 note.
  static var gs2: Note { Note(.gs2) }
  /// An A sharp 2 note.
  static var as2: Note { Note(.as2) }
  /// A B sharp 2 note.
  static var bs2: Note { Note(.bs2) }
  /// A C flat 2 note.
  static var cb2: Note { Note(.cb2) }
  /// A D flat 2 note.
  static var db2: Note { Note(.db2) }
  /// An E flat 2 note.
  static var eb2: Note { Note(.eb2) }
  /// An F flat 2 note.
  static var fb2: Note { Note(.fb2) }
  /// A G flat 2 note.
  static var gb2: Note { Note(.gb2) }
  /// An A flat 2 note.
  static var ab2: Note { Note(.ab2) }
  /// A B flat 2 note.
  static var bb2: Note { Note(.bb2) }
  /// A C sharp 3 note.
  static var cs3: Note { Note(.cs3) }
  /// A D sharp 3 note.
  static var ds3: Note { Note(.ds3) }
  /// An E sharp 3 note.
  static var es3: Note { Note(.es3) }
  /// An F sharp 3 note.
  static var fs3: Note { Note(.fs3) }
  /// A G sharp 3 note.
  static var gs3: Note { Note(.gs3) }
  /// An A sharp 3 note.
  static var as3: Note { Note(.as3) }
  /// A B sharp 3 note.
  static var bs3: Note { Note(.bs3) }
  /// A C flat 3 note.
  static var cb3: Note { Note(.cb3) }
  /// A D flat 3 note.
  static var db3: Note { Note(.db3) }
  /// An E flat 3 note.
  static var eb3: Note { Note(.eb3) }
  /// An F flat 3 note.
  static var fb3: Note { Note(.fb3) }
  /// A G flat 3 note.
  static var gb3: Note { Note(.gb3) }
  /// An A flat 3 note.
  static var ab3: Note { Note(.ab3) }
  /// A B flat 3 note.
  static var bb3: Note { Note(.bb3) }
  /// A C sharp 4 note.
  static var cs4: Note { Note(.cs4) }
  /// A D sharp 4 note.
  static var ds4: Note { Note(.ds4) }
  /// An E sharp 4 note.
  static var es4: Note { Note(.es4) }
  /// An F sharp 4 note.
  static var fs4: Note { Note(.fs4) }
  /// A G sharp 4 note.
  static var gs4: Note { Note(.gs4) }
  /// An A sharp 4 note.
  static var as4: Note { Note(.as4) }
  /// A B sharp 4 note.
  static var bs4: Note { Note(.bs4) }
  /// A C flat 4 note.
  static var cb4: Note { Note(.cb4) }
  /// A D flat 4 note.
  static var db4: Note { Note(.db4) }
  /// An E flat 4 note.
  static var eb4: Note { Note(.eb4) }
  /// An F flat 4 note.
  static var fb4: Note { Note(.fb4) }
  /// A G flat 4 note.
  static var gb4: Note { Note(.gb4) }
  /// An A flat 4 note.
  static var ab4: Note { Note(.ab4) }
  /// A B flat 4 note.
  static var bb4: Note { Note(.bb4) }
  /// A C sharp 5 note.
  static var cs5: Note { Note(.cs5) }
  /// A D sharp 5 note.
  static var ds5: Note { Note(.ds5) }
  /// An E sharp 5 note.
  static var es5: Note { Note(.es5) }
  /// An F sharp 5 note.
  static var fs5: Note { Note(.fs5) }
  /// A G sharp 5 note.
  static var gs5: Note { Note(.gs5) }
  /// An A sharp 5 note.
  static var as5: Note { Note(.as5) }
  /// A B sharp 5 note.
  static var bs5: Note { Note(.bs5) }
  /// A C flat 5 note.
  static var cb5: Note { Note(.cb5) }
  /// A D flat 5 note.
  static var db5: Note { Note(.db5) }
  /// An E flat 5 note.
  static var eb5: Note { Note(.eb5) }
  /// An F flat 5 note.
  static var fb5: Note { Note(.fb5) }
  /// A G flat 5 note.
  static var gb5: Note { Note(.gb5) }
  /// An A flat 5 note.
  static var ab5: Note { Note(.ab5) }
  /// A B flat 5 note.
  static var bb5: Note { Note(.bb5) }
  /// A C sharp 6 note.
  static var cs6: Note { Note(.cs6) }
  /// A D sharp 6 note.
  static var ds6: Note { Note(.ds6) }
  /// An E sharp 6 note.
  static var es6: Note { Note(.es6) }
  /// An F sharp 6 note.
  static var fs6: Note { Note(.fs6) }
  /// A G sharp 6 note.
  static var gs6: Note { Note(.gs6) }
  /// An A sharp 6 note.
  static var as6: Note { Note(.as6) }
  /// A B sharp 6 note.
  static var bs6: Note { Note(.bs6) }
  /// A C flat 6 note.
  static var cb6: Note { Note(.cb6) }
  /// A D flat 6 note.
  static var db6: Note { Note(.db6) }
  /// An E flat 6 note.
  static var eb6: Note { Note(.eb6) }
  /// An F flat 6 note.
  static var fb6: Note { Note(.fb6) }
  /// A G flat 6 note.
  static var gb6: Note { Note(.gb6) }
  /// An A flat 6 note.
  static var ab6: Note { Note(.ab6) }
  /// A B flat 6 note.
  static var bb6: Note { Note(.bb6) }
  /// A C sharp 7 note.
  static var cs7: Note { Note(.cs7) }
  /// A D sharp 7 note.
  static var ds7: Note { Note(.ds7) }
  /// An E sharp 7 note.
  static var es7: Note { Note(.es7) }
  /// An F sharp 7 note.
  static var fs7: Note { Note(.fs7) }
  /// A G sharp 7 note.
  static var gs7: Note { Note(.gs7) }
  /// An A sharp 7 note.
  static var as7: Note { Note(.as7) }
  /// A B sharp 7 note.
  static var bs7: Note { Note(.bs7) }
  /// A C flat 7 note.
  static var cb7: Note { Note(.cb7) }
  /// A D flat 7 note.
  static var db7: Note { Note(.db7) }
  /// An E flat 7 note.
  static var eb7: Note { Note(.eb7) }
  /// An F flat 7 note.
  static var fb7: Note { Note(.fb7) }
  /// A G flat 7 note.
  static var gb7: Note { Note(.gb7) }
  /// An A flat 7 note.
  static var ab7: Note { Note(.ab7) }
  /// A B flat 7 note.
  static var bb7: Note { Note(.bb7) }
  /// A C sharp 8 note.
  static var cs8: Note { Note(.cs8) }
  /// A D sharp 8 note.
  static var ds8: Note { Note(.ds8) }
  /// An E sharp 8 note.
  static var es8: Note { Note(.es8) }
  /// An F sharp 8 note.
  static var fs8: Note { Note(.fs8) }
  /// A G sharp 8 note.
  static var gs8: Note { Note(.gs8) }
  /// An A sharp 8 note.
  static var as8: Note { Note(.as8) }
  /// A B sharp 8 note.
  static var bs8: Note { Note(.bs8) }
  /// A C flat 8 note.
  static var cb8: Note { Note(.cb8) }
  /// A D flat 8 note.
  static var db8: Note { Note(.db8) }
  /// An E flat 8 note.
  static var eb8: Note { Note(.eb8) }
  /// An F flat 8 note.
  static var fb8: Note { Note(.fb8) }
  /// A G flat 8 note.
  static var gb8: Note { Note(.gb8) }
  /// An A flat 8 note.
  static var ab8: Note { Note(.ab8) }
  /// A B flat 8 note.
  static var bb8: Note { Note(.bb8) }
}

public extension MeasureComponent where Self == Note {
  /// A C sharp 0 note.
  static var cs0: Note { Note(.cs0) }
  /// A D sharp 0 note.
  static var ds0: Note { Note(.ds0) }
  /// An E sharp 0 note.
  static var es0: Note { Note(.es0) }
  /// An F sharp 0 note.
  static var fs0: Note { Note(.fs0) }
  /// A G sharp 0 note.
  static var gs0: Note { Note(.gs0) }
  /// An A sharp 0 note.
  static var as0: Note { Note(.as0) }
  /// A B sharp 0 note.
  static var bs0: Note { Note(.bs0) }
  /// A C flat 0 note.
  static var cb0: Note { Note(.cb0) }
  /// A D flat 0 note.
  static var db0: Note { Note(.db0) }
  /// An E flat 0 note.
  static var eb0: Note { Note(.eb0) }
  /// An F flat 0 note.
  static var fb0: Note { Note(.fb0) }
  /// A G flat 0 note.
  static var gb0: Note { Note(.gb0) }
  /// An A flat 0 note.
  static var ab0: Note { Note(.ab0) }
  /// A B flat 0 note.
  static var bb0: Note { Note(.bb0) }
  /// A C sharp 1 note.
  static var cs1: Note { Note(.cs1) }
  /// A D sharp 1 note.
  static var ds1: Note { Note(.ds1) }
  /// An E sharp 1 note.
  static var es1: Note { Note(.es1) }
  /// An F sharp 1 note.
  static var fs1: Note { Note(.fs1) }
  /// A G sharp 1 note.
  static var gs1: Note { Note(.gs1) }
  /// An A sharp 1 note.
  static var as1: Note { Note(.as1) }
  /// A B sharp 1 note.
  static var bs1: Note { Note(.bs1) }
  /// A C flat 1 note.
  static var cb1: Note { Note(.cb1) }
  /// A D flat 1 note.
  static var db1: Note { Note(.db1) }
  /// An E flat 1 note.
  static var eb1: Note { Note(.eb1) }
  /// An F flat 1 note.
  static var fb1: Note { Note(.fb1) }
  /// A G flat 1 note.
  static var gb1: Note { Note(.gb1) }
  /// An A flat 1 note.
  static var ab1: Note { Note(.ab1) }
  /// A B flat 1 note.
  static var bb1: Note { Note(.bb1) }
  /// A C sharp 2 note.
  static var cs2: Note { Note(.cs2) }
  /// A D sharp 2 note.
  static var ds2: Note { Note(.ds2) }
  /// An E sharp 2 note.
  static var es2: Note { Note(.es2) }
  /// An F sharp 2 note.
  static var fs2: Note { Note(.fs2) }
  /// A G sharp 2 note.
  static var gs2: Note { Note(.gs2) }
  /// An A sharp 2 note.
  static var as2: Note { Note(.as2) }
  /// A B sharp 2 note.
  static var bs2: Note { Note(.bs2) }
  /// A C flat 2 note.
  static var cb2: Note { Note(.cb2) }
  /// A D flat 2 note.
  static var db2: Note { Note(.db2) }
  /// An E flat 2 note.
  static var eb2: Note { Note(.eb2) }
  /// An F flat 2 note.
  static var fb2: Note { Note(.fb2) }
  /// A G flat 2 note.
  static var gb2: Note { Note(.gb2) }
  /// An A flat 2 note.
  static var ab2: Note { Note(.ab2) }
  /// A B flat 2 note.
  static var bb2: Note { Note(.bb2) }
  /// A C sharp 3 note.
  static var cs3: Note { Note(.cs3) }
  /// A D sharp 3 note.
  static var ds3: Note { Note(.ds3) }
  /// An E sharp 3 note.
  static var es3: Note { Note(.es3) }
  /// An F sharp 3 note.
  static var fs3: Note { Note(.fs3) }
  /// A G sharp 3 note.
  static var gs3: Note { Note(.gs3) }
  /// An A sharp 3 note.
  static var as3: Note { Note(.as3) }
  /// A B sharp 3 note.
  static var bs3: Note { Note(.bs3) }
  /// A C flat 3 note.
  static var cb3: Note { Note(.cb3) }
  /// A D flat 3 note.
  static var db3: Note { Note(.db3) }
  /// An E flat 3 note.
  static var eb3: Note { Note(.eb3) }
  /// An F flat 3 note.
  static var fb3: Note { Note(.fb3) }
  /// A G flat 3 note.
  static var gb3: Note { Note(.gb3) }
  /// An A flat 3 note.
  static var ab3: Note { Note(.ab3) }
  /// A B flat 3 note.
  static var bb3: Note { Note(.bb3) }
  /// A C sharp 4 note.
  static var cs4: Note { Note(.cs4) }
  /// A D sharp 4 note.
  static var ds4: Note { Note(.ds4) }
  /// An E sharp 4 note.
  static var es4: Note { Note(.es4) }
  /// An F sharp 4 note.
  static var fs4: Note { Note(.fs4) }
  /// A G sharp 4 note.
  static var gs4: Note { Note(.gs4) }
  /// An A sharp 4 note.
  static var as4: Note { Note(.as4) }
  /// A B sharp 4 note.
  static var bs4: Note { Note(.bs4) }
  /// A C flat 4 note.
  static var cb4: Note { Note(.cb4) }
  /// A D flat 4 note.
  static var db4: Note { Note(.db4) }
  /// An E flat 4 note.
  static var eb4: Note { Note(.eb4) }
  /// An F flat 4 note.
  static var fb4: Note { Note(.fb4) }
  /// A G flat 4 note.
  static var gb4: Note { Note(.gb4) }
  /// An A flat 4 note.
  static var ab4: Note { Note(.ab4) }
  /// A B flat 4 note.
  static var bb4: Note { Note(.bb4) }
  /// A C sharp 5 note.
  static var cs5: Note { Note(.cs5) }
  /// A D sharp 5 note.
  static var ds5: Note { Note(.ds5) }
  /// An E sharp 5 note.
  static var es5: Note { Note(.es5) }
  /// An F sharp 5 note.
  static var fs5: Note { Note(.fs5) }
  /// A G sharp 5 note.
  static var gs5: Note { Note(.gs5) }
  /// An A sharp 5 note.
  static var as5: Note { Note(.as5) }
  /// A B sharp 5 note.
  static var bs5: Note { Note(.bs5) }
  /// A C flat 5 note.
  static var cb5: Note { Note(.cb5) }
  /// A D flat 5 note.
  static var db5: Note { Note(.db5) }
  /// An E flat 5 note.
  static var eb5: Note { Note(.eb5) }
  /// An F flat 5 note.
  static var fb5: Note { Note(.fb5) }
  /// A G flat 5 note.
  static var gb5: Note { Note(.gb5) }
  /// An A flat 5 note.
  static var ab5: Note { Note(.ab5) }
  /// A B flat 5 note.
  static var bb5: Note { Note(.bb5) }
  /// A C sharp 6 note.
  static var cs6: Note { Note(.cs6) }
  /// A D sharp 6 note.
  static var ds6: Note { Note(.ds6) }
  /// An E sharp 6 note.
  static var es6: Note { Note(.es6) }
  /// An F sharp 6 note.
  static var fs6: Note { Note(.fs6) }
  /// A G sharp 6 note.
  static var gs6: Note { Note(.gs6) }
  /// An A sharp 6 note.
  static var as6: Note { Note(.as6) }
  /// A B sharp 6 note.
  static var bs6: Note { Note(.bs6) }
  /// A C flat 6 note.
  static var cb6: Note { Note(.cb6) }
  /// A D flat 6 note.
  static var db6: Note { Note(.db6) }
  /// An E flat 6 note.
  static var eb6: Note { Note(.eb6) }
  /// An F flat 6 note.
  static var fb6: Note { Note(.fb6) }
  /// A G flat 6 note.
  static var gb6: Note { Note(.gb6) }
  /// An A flat 6 note.
  static var ab6: Note { Note(.ab6) }
  /// A B flat 6 note.
  static var bb6: Note { Note(.bb6) }
  /// A C sharp 7 note.
  static var cs7: Note { Note(.cs7) }
  /// A D sharp 7 note.
  static var ds7: Note { Note(.ds7) }
  /// An E sharp 7 note.
  static var es7: Note { Note(.es7) }
  /// An F sharp 7 note.
  static var fs7: Note { Note(.fs7) }
  /// A G sharp 7 note.
  static var gs7: Note { Note(.gs7) }
  /// An A sharp 7 note.
  static var as7: Note { Note(.as7) }
  /// A B sharp 7 note.
  static var bs7: Note { Note(.bs7) }
  /// A C flat 7 note.
  static var cb7: Note { Note(.cb7) }
  /// A D flat 7 note.
  static var db7: Note { Note(.db7) }
  /// An E flat 7 note.
  static var eb7: Note { Note(.eb7) }
  /// An F flat 7 note.
  static var fb7: Note { Note(.fb7) }
  /// A G flat 7 note.
  static var gb7: Note { Note(.gb7) }
  /// An A flat 7 note.
  static var ab7: Note { Note(.ab7) }
  /// A B flat 7 note.
  static var bb7: Note { Note(.bb7) }
  /// A C sharp 8 note.
  static var cs8: Note { Note(.cs8) }
  /// A D sharp 8 note.
  static var ds8: Note { Note(.ds8) }
  /// An E sharp 8 note.
  static var es8: Note { Note(.es8) }
  /// An F sharp 8 note.
  static var fs8: Note { Note(.fs8) }
  /// A G sharp 8 note.
  static var gs8: Note { Note(.gs8) }
  /// An A sharp 8 note.
  static var as8: Note { Note(.as8) }
  /// A B sharp 8 note.
  static var bs8: Note { Note(.bs8) }
  /// A C flat 8 note.
  static var cb8: Note { Note(.cb8) }
  /// A D flat 8 note.
  static var db8: Note { Note(.db8) }
  /// An E flat 8 note.
  static var eb8: Note { Note(.eb8) }
  /// An F flat 8 note.
  static var fb8: Note { Note(.fb8) }
  /// A G flat 8 note.
  static var gb8: Note { Note(.gb8) }
  /// An A flat 8 note.
  static var ab8: Note { Note(.ab8) }
  /// A B flat 8 note.
  static var bb8: Note { Note(.bb8) }
}

public extension ChordComponent where Self == Note {
  /// A C sharp 0 note.
  static var cs0: Note { Note(.cs0) }
  /// A D sharp 0 note.
  static var ds0: Note { Note(.ds0) }
  /// An E sharp 0 note.
  static var es0: Note { Note(.es0) }
  /// An F sharp 0 note.
  static var fs0: Note { Note(.fs0) }
  /// A G sharp 0 note.
  static var gs0: Note { Note(.gs0) }
  /// An A sharp 0 note.
  static var as0: Note { Note(.as0) }
  /// A B sharp 0 note.
  static var bs0: Note { Note(.bs0) }
  /// A C flat 0 note.
  static var cb0: Note { Note(.cb0) }
  /// A D flat 0 note.
  static var db0: Note { Note(.db0) }
  /// An E flat 0 note.
  static var eb0: Note { Note(.eb0) }
  /// An F flat 0 note.
  static var fb0: Note { Note(.fb0) }
  /// A G flat 0 note.
  static var gb0: Note { Note(.gb0) }
  /// An A flat 0 note.
  static var ab0: Note { Note(.ab0) }
  /// A B flat 0 note.
  static var bb0: Note { Note(.bb0) }
  /// A C sharp 1 note.
  static var cs1: Note { Note(.cs1) }
  /// A D sharp 1 note.
  static var ds1: Note { Note(.ds1) }
  /// An E sharp 1 note.
  static var es1: Note { Note(.es1) }
  /// An F sharp 1 note.
  static var fs1: Note { Note(.fs1) }
  /// A G sharp 1 note.
  static var gs1: Note { Note(.gs1) }
  /// An A sharp 1 note.
  static var as1: Note { Note(.as1) }
  /// A B sharp 1 note.
  static var bs1: Note { Note(.bs1) }
  /// A C flat 1 note.
  static var cb1: Note { Note(.cb1) }
  /// A D flat 1 note.
  static var db1: Note { Note(.db1) }
  /// An E flat 1 note.
  static var eb1: Note { Note(.eb1) }
  /// An F flat 1 note.
  static var fb1: Note { Note(.fb1) }
  /// A G flat 1 note.
  static var gb1: Note { Note(.gb1) }
  /// An A flat 1 note.
  static var ab1: Note { Note(.ab1) }
  /// A B flat 1 note.
  static var bb1: Note { Note(.bb1) }
  /// A C sharp 2 note.
  static var cs2: Note { Note(.cs2) }
  /// A D sharp 2 note.
  static var ds2: Note { Note(.ds2) }
  /// An E sharp 2 note.
  static var es2: Note { Note(.es2) }
  /// An F sharp 2 note.
  static var fs2: Note { Note(.fs2) }
  /// A G sharp 2 note.
  static var gs2: Note { Note(.gs2) }
  /// An A sharp 2 note.
  static var as2: Note { Note(.as2) }
  /// A B sharp 2 note.
  static var bs2: Note { Note(.bs2) }
  /// A C flat 2 note.
  static var cb2: Note { Note(.cb2) }
  /// A D flat 2 note.
  static var db2: Note { Note(.db2) }
  /// An E flat 2 note.
  static var eb2: Note { Note(.eb2) }
  /// An F flat 2 note.
  static var fb2: Note { Note(.fb2) }
  /// A G flat 2 note.
  static var gb2: Note { Note(.gb2) }
  /// An A flat 2 note.
  static var ab2: Note { Note(.ab2) }
  /// A B flat 2 note.
  static var bb2: Note { Note(.bb2) }
  /// A C sharp 3 note.
  static var cs3: Note { Note(.cs3) }
  /// A D sharp 3 note.
  static var ds3: Note { Note(.ds3) }
  /// An E sharp 3 note.
  static var es3: Note { Note(.es3) }
  /// An F sharp 3 note.
  static var fs3: Note { Note(.fs3) }
  /// A G sharp 3 note.
  static var gs3: Note { Note(.gs3) }
  /// An A sharp 3 note.
  static var as3: Note { Note(.as3) }
  /// A B sharp 3 note.
  static var bs3: Note { Note(.bs3) }
  /// A C flat 3 note.
  static var cb3: Note { Note(.cb3) }
  /// A D flat 3 note.
  static var db3: Note { Note(.db3) }
  /// An E flat 3 note.
  static var eb3: Note { Note(.eb3) }
  /// An F flat 3 note.
  static var fb3: Note { Note(.fb3) }
  /// A G flat 3 note.
  static var gb3: Note { Note(.gb3) }
  /// An A flat 3 note.
  static var ab3: Note { Note(.ab3) }
  /// A B flat 3 note.
  static var bb3: Note { Note(.bb3) }
  /// A C sharp 4 note.
  static var cs4: Note { Note(.cs4) }
  /// A D sharp 4 note.
  static var ds4: Note { Note(.ds4) }
  /// An E sharp 4 note.
  static var es4: Note { Note(.es4) }
  /// An F sharp 4 note.
  static var fs4: Note { Note(.fs4) }
  /// A G sharp 4 note.
  static var gs4: Note { Note(.gs4) }
  /// An A sharp 4 note.
  static var as4: Note { Note(.as4) }
  /// A B sharp 4 note.
  static var bs4: Note { Note(.bs4) }
  /// A C flat 4 note.
  static var cb4: Note { Note(.cb4) }
  /// A D flat 4 note.
  static var db4: Note { Note(.db4) }
  /// An E flat 4 note.
  static var eb4: Note { Note(.eb4) }
  /// An F flat 4 note.
  static var fb4: Note { Note(.fb4) }
  /// A G flat 4 note.
  static var gb4: Note { Note(.gb4) }
  /// An A flat 4 note.
  static var ab4: Note { Note(.ab4) }
  /// A B flat 4 note.
  static var bb4: Note { Note(.bb4) }
  /// A C sharp 5 note.
  static var cs5: Note { Note(.cs5) }
  /// A D sharp 5 note.
  static var ds5: Note { Note(.ds5) }
  /// An E sharp 5 note.
  static var es5: Note { Note(.es5) }
  /// An F sharp 5 note.
  static var fs5: Note { Note(.fs5) }
  /// A G sharp 5 note.
  static var gs5: Note { Note(.gs5) }
  /// An A sharp 5 note.
  static var as5: Note { Note(.as5) }
  /// A B sharp 5 note.
  static var bs5: Note { Note(.bs5) }
  /// A C flat 5 note.
  static var cb5: Note { Note(.cb5) }
  /// A D flat 5 note.
  static var db5: Note { Note(.db5) }
  /// An E flat 5 note.
  static var eb5: Note { Note(.eb5) }
  /// An F flat 5 note.
  static var fb5: Note { Note(.fb5) }
  /// A G flat 5 note.
  static var gb5: Note { Note(.gb5) }
  /// An A flat 5 note.
  static var ab5: Note { Note(.ab5) }
  /// A B flat 5 note.
  static var bb5: Note { Note(.bb5) }
  /// A C sharp 6 note.
  static var cs6: Note { Note(.cs6) }
  /// A D sharp 6 note.
  static var ds6: Note { Note(.ds6) }
  /// An E sharp 6 note.
  static var es6: Note { Note(.es6) }
  /// An F sharp 6 note.
  static var fs6: Note { Note(.fs6) }
  /// A G sharp 6 note.
  static var gs6: Note { Note(.gs6) }
  /// An A sharp 6 note.
  static var as6: Note { Note(.as6) }
  /// A B sharp 6 note.
  static var bs6: Note { Note(.bs6) }
  /// A C flat 6 note.
  static var cb6: Note { Note(.cb6) }
  /// A D flat 6 note.
  static var db6: Note { Note(.db6) }
  /// An E flat 6 note.
  static var eb6: Note { Note(.eb6) }
  /// An F flat 6 note.
  static var fb6: Note { Note(.fb6) }
  /// A G flat 6 note.
  static var gb6: Note { Note(.gb6) }
  /// An A flat 6 note.
  static var ab6: Note { Note(.ab6) }
  /// A B flat 6 note.
  static var bb6: Note { Note(.bb6) }
  /// A C sharp 7 note.
  static var cs7: Note { Note(.cs7) }
  /// A D sharp 7 note.
  static var ds7: Note { Note(.ds7) }
  /// An E sharp 7 note.
  static var es7: Note { Note(.es7) }
  /// An F sharp 7 note.
  static var fs7: Note { Note(.fs7) }
  /// A G sharp 7 note.
  static var gs7: Note { Note(.gs7) }
  /// An A sharp 7 note.
  static var as7: Note { Note(.as7) }
  /// A B sharp 7 note.
  static var bs7: Note { Note(.bs7) }
  /// A C flat 7 note.
  static var cb7: Note { Note(.cb7) }
  /// A D flat 7 note.
  static var db7: Note { Note(.db7) }
  /// An E flat 7 note.
  static var eb7: Note { Note(.eb7) }
  /// An F flat 7 note.
  static var fb7: Note { Note(.fb7) }
  /// A G flat 7 note.
  static var gb7: Note { Note(.gb7) }
  /// An A flat 7 note.
  static var ab7: Note { Note(.ab7) }
  /// A B flat 7 note.
  static var bb7: Note { Note(.bb7) }
  /// A C sharp 8 note.
  static var cs8: Note { Note(.cs8) }
  /// A D sharp 8 note.
  static var ds8: Note { Note(.ds8) }
  /// An E sharp 8 note.
  static var es8: Note { Note(.es8) }
  /// An F sharp 8 note.
  static var fs8: Note { Note(.fs8) }
  /// A G sharp 8 note.
  static var gs8: Note { Note(.gs8) }
  /// An A sharp 8 note.
  static var as8: Note { Note(.as8) }
  /// A B sharp 8 note.
  static var bs8: Note { Note(.bs8) }
  /// A C flat 8 note.
  static var cb8: Note { Note(.cb8) }
  /// A D flat 8 note.
  static var db8: Note { Note(.db8) }
  /// An E flat 8 note.
  static var eb8: Note { Note(.eb8) }
  /// An F flat 8 note.
  static var fb8: Note { Note(.fb8) }
  /// A G flat 8 note.
  static var gb8: Note { Note(.gb8) }
  /// An A flat 8 note.
  static var ab8: Note { Note(.ab8) }
  /// A B flat 8 note.
  static var bb8: Note { Note(.bb8) }
}
