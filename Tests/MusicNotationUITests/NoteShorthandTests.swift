// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
@testable import MusicNotationUI
import Testing

@Suite struct NoteShorthandTests {
  @Test func shorthandWritesTheSameMusicAsTheLongForm() {
    let short = Score {
      Voice("1") {
        Measure { .c4; .e4.half; .f4.sharp; .rest(.quarter) }
        Measure { .chord(.c4, .e4, .g4); Chord { .c4; .e4.flat; .g4 }; .b3.natural; .c5.doubleSharp }
      }
    }
    let long = Score {
      Voice("1") {
        Measure { Note(.c4); Note(.e4).half; Note(.f4.sharp); Rest(.quarter) }
        Measure { Chord([.c4, .e4, .g4]); Chord { Note(.c4); Note(.e4.flat); Note(.g4) }; Note(.b3.natural); Note(.c5.doubleSharp) }
      }
    }
    #expect(short.abc == long.abc)
  }

  @Test func theNamesWorkOutsideABuilder() {
    let notes: [Note] = [.c4, .a4.sharp]
    let score = Score { Voice("1") { Measure { notes; Note.g4 } } }
    #expect(score.abc == Score { Voice("1") { Measure { Note(.c4); Note(.a4.sharp); Note(.g4) } } }.abc)
  }

  @Test func sharpsAndFlatsHaveShortNames() {
    #expect(Pitch.fs5 == .f5.sharp && Pitch.bb4 == .b4.flat && Pitch.as0 == .a0.sharp && Pitch.cb8 == .c8.flat)
    #expect(NoteLetter.fs == .f.sharp && NoteLetter.bb == .b.flat && NoteLetter.as == .a.sharp)
    let short = Score {
      Voice("1") {
        Measure { .eb4; .fs4.half; Chord { .c4; .eb4; .gs4 } }
        Measure(.d, .fs, .as).quarter
        Measure { Chord(.bb, .maj7).half; Chord(.eb3, 7).half }
      }
    }
    let long = Score {
      Voice("1") {
        Measure { .e4.flat; .f4.sharp.half; Chord { .c4; .e4.flat; .g4.sharp } }
        Measure(.d, .f.sharp, .a.sharp).quarter
        Measure { Chord(.b.flat, .maj7).half; Chord(.e3.flat, 7).half }
      }
    }
    #expect(short.abc == long.abc && short.abc.contains("^F"))
  }
}
