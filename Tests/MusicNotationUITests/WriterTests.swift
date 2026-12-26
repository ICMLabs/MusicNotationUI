// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
@testable import AbctsEngine
@testable import MusicNotationUI
import MusicTheoryCore
import Testing

/// What marks, endings, groups, tuplets and syllables write, and what abcjs plays and draws for it.
@Suite struct WriterTests {
  /// The keys a one-voice score plays, in order.
  static func keys(@VoiceBuilder _ voice: () -> [any VoiceComponent]) throws -> [Int] {
    MIDINote.read(try Score { Voice(voice) }.toMIDI()).map(\.key)
  }

  /// The last line of a one-bar score: its music.
  static func bar(@MeasureBuilder _ music: () -> [any MeasureComponent]) -> Substring? {
    Score { Voice { Measure(music) } }.abc.split(separator: "\n").last
  }

  static let marks: [(any MeasureComponent, String)] = [
    (Fine(), "!fine!"), (Segno(), "!segno!"), (DaCapo(), "!D.C.!"), (Words("rit."), "\"^rit.\""),
  ]

  @Test(arguments: marks.indices) func aMarkAtTheEndOfARepeatStays(_ i: Int) throws {
    let (mark, written) = Self.marks[i]
    let bar = Measure { Note(.c); Note(.d); Note(.e); Note(.f); mark }
    let repeated = Score { Voice { Repeat { bar } } }.abc
    #expect(repeated.contains("F2 \(written):|") || repeated.contains("F2\(written):|"), "\(repeated)")
    let ending = Score { Voice { Repeat { Measure { Note(.c).whole } }; Ending(1) { bar }; Ending(2) { bar } } }.abc
    #expect(ending.components(separatedBy: written).count == 3, "\(ending)")
    #expect(ending.contains("\(written):|") && ending.contains("\(written)|"))
    // Before a repeat, the bar line is still the repeat's own.
    #expect(Score { Voice { bar; Repeat { Measure { Note(.c).whole } } } }.abc.contains("\(written)|:"))
  }

  @Test func aFineAtTheEndOfARepeatIsDrawn() {
    let score = Score { Voice { Repeat { Measure { Note(.c).whole; Fine() } } } }
    #expect(score.toSVG().contains("FINE"))
  }

  @Test func endingsInsideARepeatPlayAsOnesAfterIt() throws {
    func bar(_ step: Step) -> Measure { Measure { Note(step).whole } }
    #expect(try Self.keys { Repeat { bar(.c); Ending(1) { bar(.d) }; Ending(2) { bar(.e) } }; bar(.f) } == [60, 62, 60, 64, 65])
    #expect(try Self.keys { Repeat { bar(.c) }; Ending(1) { bar(.d) }; Ending(2) { bar(.e) }; bar(.f) } == [60, 62, 60, 64, 65])
    // One ending inside, the other after.
    #expect(try Self.keys { Repeat { bar(.c); Ending(1) { bar(.d) } }; Ending(2) { bar(.e) }; bar(.f) } == [60, 62, 60, 64, 65])
    // A third after the two inside.
    #expect(try Self.keys {
      Repeat { bar(.c); Ending(1) { bar(.d) }; Ending(2) { bar(.e) } }
      Ending(3) { bar(.f) }
    } == [60, 62, 60, 64, 60, 65])
  }

  @Test func groupLengthsReachChordsAndRests() {
    let eighths = Self.bar { Chord([.c4, .e4]).eighth; Note(.d).eighth; Rest(.eighth); Note(.e).eighth }
    #expect(Self.bar { MusicGroup { Chord([.c4, .e4]); Note(.d); Rest(); Note(.e) }.length(.eighth) } == eighths)
    let phrase = Score { Voice { Phrase { Measure { Chord([.c4, .e4]); Note(.d); Rest(); Note(.e) } }.length(.eighth) } }
    #expect(phrase.abc.split(separator: "\n").last == eighths)
    // A length written on the chord or rest stays.
    #expect(Self.bar { MusicGroup { Chord([.c4, .e4]).half; Rest(.quarter); Note(.e) }.length(.quarter) }
      == Self.bar { Chord([.c4, .e4]).half; Rest(.quarter); Note(.e).quarter })
    let music: [any MeasureComponent] = [Chord([.c4, .e4]).quarter, Rest(.quarter)]
    #expect(Self.bar { music.augmented() } == Self.bar { Chord([.c4, .e4]).half; Rest(.half) })
    #expect(Self.bar { music.diminished() } == Self.bar { Chord([.c4, .e4]).eighth; Rest(.eighth) })
  }

  @Test func groupMarksReachChords() {
    let marked = Self.bar { Chord([.c4, .e4]).staccato().accent(); Note(.d).staccato().accent() }
    #expect(Self.bar { MusicGroup { Chord([.c4, .e4]); Note(.d) }.staccato().accent() } == marked)
    let phrase = Score { Voice { Phrase { Measure { Chord([.c4, .e4]); Note(.d) } }.staccato().accent() } }
    #expect(phrase.abc.split(separator: "\n").last == marked)
    // A change of pitch still reaches the chord's notes.
    #expect(Self.bar { MusicGroup { Chord([.c4, .e4]) }.octave(by: 1) } == Self.bar { Chord([.c5, .e5]) })
  }

  /// It is drawn as a plain bar line, wherever in the measure it is written; the score says so.
  @Test func aDottedBarLineIsReported() {
    func score(_ measure: Measure) -> Score { Score { Voice { Measure { Note(.c).whole }; measure; Measure { Note(.d).whole } } } }
    let bar = Measure { Note(.e).whole }, plain = score(bar)
    for dotted in [bar.barline(.dotted), Measure { Barline(.dotted); Note(.e).whole }] {
      #expect(score(dotted).toSVG() == plain.toSVG())
      #expect(score(dotted).diagnostics.map(\.code.rawValue) == ["dotted-barline"] && score(dotted).diagnostics.first?.measure == 2)
    }
    #expect(plain.diagnostics.isEmpty && score(bar.barline(.double)).diagnostics.isEmpty)
  }

  /// abcjs's MIDI is kept; the score says so. Docs/KNOWN-ABCJS-ISSUES.md.
  @Test func aTupletAbcjsPlaysOutOfTimeIsReported() throws {
    func score(_ count: Int, _ inTimeOf: Int, @MeasureBuilder _ notes: () -> [any MeasureComponent]) -> Score {
      Score { Voice { Measure { Tuplet(count, inTimeOf: inTimeOf, notes); Note(.g).dottedHalf } } }
    }
    func check(_ score: Score, reported: Bool, gAt beat: Double) throws {
      #expect(score.diagnostics.map(\.code.rawValue) == (reported ? ["tuplet-timing"] : []))
      let g = try #require(MIDINote.read(try score.toMIDI()).first { $0.key == 67 })
      #expect(abs(g.beat - beat) < 0.01, "\(g.beat)")
    }
    let mixed: [any MeasureComponent] = [Note(.c).dottedEighth, Note(.d).sixteenth, Note(.e).eighth]
    try check(score(3, 2) { mixed }, reported: true, gAt: 1.5)
    try check(score(6, 4) { mixed }, reported: false, gAt: 1)   // the workaround
    try check(score(3, 2) { Note(.c).eighth; Note(.d).eighth; Note(.e).eighth }, reported: false, gAt: 1)
    try check(score(3, 2) { Note(.c).quarter; Note(.d).eighth }, reported: false, gAt: 1)
    try check(score(3, 2) { Rest(.quarter); Note(.d).sixteenth; Note(.e).sixteenth }, reported: true, gAt: 2)
  }

  @Test func aSyllableTakesOneNote() {
    func lyrics(_ first: String) -> Substring? {
      Self.bar { Note(.c).lyric(first); Note(.d).lyric("a"); Note(.e); Note(.f).lyric("b") }
    }
    #expect(lyrics("Hello there") == "w:Hello~there a * b")
    #expect(lyrics("") == "w:* a * b")
    #expect(lyrics(" la ") == "w:la a * b")
    let drawn = Score { Voice { Measure { Note(.c).lyric("Hello there"); Note(.d).lyric("a") } } }.toSVG()
    #expect(drawn.contains("Hello there"))
  }
}
