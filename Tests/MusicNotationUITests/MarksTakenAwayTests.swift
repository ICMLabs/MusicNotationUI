// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

import Testing

@testable import MusicNotationUI

/// `false` takes a mark away, and a note's own wins over its container's.
@Suite struct MarksTakenAwayTests {
  private func abc(@MeasureBuilder _ music: () -> [any MeasureComponent]) -> String {
    let made = music()
    return Score { TimeSignature(4, 4); Voice("1") { Measure { for m in made { m } } } }.abc
  }

  @Test func theLastCallInAChainWins() {
    let plain = abc { Note(.c4).half; Rest(.half) }
    #expect(abc { Note(.c4).half.staccato().staccato(false); Rest(.half) } == plain)
    #expect(abc { Note(.c4).half.tied().tied(false); Rest(.half).fermata().fermata(false) } == plain)
    #expect(abc { Note(.c4).half.marked(.trill).marked(.trill, false); Rest(.half) } == plain)
    #expect(abc { Note(.c4).half.staccato(false).staccato(); Rest(.half) } == abc { Note(.c4).half.staccato(); Rest(.half) })
    #expect(abc { Note(.c4).half.accent().staccato().staccato(false); Rest(.half) } == abc { Note(.c4).half.accent(); Rest(.half) })
    #expect(abc { Notes(.c4, .d4).half.accent().accent(false) } == abc { Notes(.c4, .d4).half })
    #expect(abc { MusicGroup { Notes(.c4, .d4).half }.tenuto().tenuto(false) } == abc { Notes(.c4, .d4).half })
  }

  @Test func aNotesOwnWins() {
    let first = abc { Note(.c4).half.staccato(); Note(.d4).half }
    #expect(abc { MusicGroup { Note(.c4).half; Note(.d4).half.staccato(false) }.staccato() } == first)
    #expect(abc { MusicGroup { Note(.c4).half.staccato(); Note(.d4).half }.staccato(false) } == first)
    #expect(abc { MusicGroup { MusicGroup { Note(.d4).half }.staccato(false); Note(.c4).half }.staccato() } == abc { Note(.d4).half; Note(.c4).half.staccato() })
    #expect(abc { MusicGroup { Chord([.c4, .e4]).half.accent(false); Note(.d4).half }.accent() } == abc { Chord([.c4, .e4]).half; Note(.d4).half.accent() })
    let phrase = Score { TimeSignature(4, 4); Voice("1") { Phrase { Measure { Note(.c4).half; Note(.d4).half.staccato(false) } }.staccato() } }
    #expect(phrase.abc == first)
  }
}
