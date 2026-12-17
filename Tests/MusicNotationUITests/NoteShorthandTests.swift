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
}
