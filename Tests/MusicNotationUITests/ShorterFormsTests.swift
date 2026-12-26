// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

import Testing

@testable import MusicNotationUI

/// Each short form writes the ABC its long form writes.
@Suite struct ShorterFormsTests {
  private func abc(@VoiceBuilder _ music: () -> [any VoiceComponent]) -> String {
    let made = music()
    return Score { Key(.cMajor); TimeSignature(4, 4); Voice("1") { for m in made { m } } }.abc
  }

  @Test func aBarThatIsOneRun() {
    #expect(abc { Measure(.g4, .b4, .d5.sharp, .b4).quarter } == abc { Measure { Notes(.g4, .b4, .d5.sharp, .b4).quarter } })
    #expect(abc { Measure(.c, .d).half.octave(5) } == abc { Measure { Notes(.c, .d).half }.octave(5) })
    #expect(abc { Measure(.d, .f.sharp).half } == abc { Measure { Note(.d).half; Note(.f, accidental: .sharp).half } })
    #expect(abc { Measure { Note(.c4).half; Rest(); Chord([.c4, .e4]) }.quarter }
      == abc { Measure { Note(.c4).half; Rest(.quarter); Chord([.c4, .e4]).quarter } })
  }

  @Test func theRootComesFirst() {
    #expect(Chord(.b.flat, .maj7, octave: 3).pitches == Chord(.b3.flat, .maj7).pitches)
    #expect(Chord(.c4, .major).pitches == [.c4, .e4, .g4])
    #expect(abc { Measure { Chord(.g, .dom7, .whole) } } == abc { Measure { Chord(.g, .dom7).whole } })
    #expect(Scale(.b.flat, .major, octave: 4).pitches == Scale(.b4.flat, .major).pitches)
  }

  @Test func graceNotesThatAreOnlyPitches() {
    #expect(abc { Measure { Note(.d5).whole.grace(.c5) } } == abc { Measure { Grace(main: Note(.d5).whole) { Note(.c5) } } })
    #expect(abc { Measure { Note(.d).whole.grace(.c, .e) } } == abc { Measure { Grace(main: Note(.d).whole) { Note(.c); Note(.e) } } })
    #expect(abc { Measure { Chord([.c4, .e4]).whole.grace(.b3.flat) } }
      == abc { Measure { Grace(main: Chord([.c4, .e4]).whole) { Note(.b3.flat) } } })
  }
}
