// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
@testable import MusicNotationUI
import MusicTheoryCore
import Testing

/// Marks in an overlay, syllables on a moved run, lengths scaled in a group, and values music can't have.
@Suite struct SmallFixesTests {
  static func codes(@ScoreBuilder _ music: () -> [any ScoreComponent]) -> [String] { Score(music).diagnostics.map(\.code.rawValue) }

  @Test func anOverlayKeepsTheWordsAroundAndInsideIt() throws {
    let bar = try #require(WriterTests.bar {
      Words("before")
      Overlay { Layer { Note(.e, octave: 5).whole; Words("inside") }; Layer { Note(.c).whole } }
    })
    let before = try #require(bar.range(of: "\"^before\"")), amp = try #require(bar.range(of: "&")), inside = try #require(bar.range(of: "\"^inside\""))
    #expect(before.lowerBound < amp.lowerBound && amp.lowerBound < inside.lowerBound)
  }

  @Test func layersOfTwoLengthsAreReported() {
    func score(_ low: NoteLength) -> Score { Score { Voice { Measure { Overlay { Layer { Note(.e).whole }; Layer { Note(.c).length(low) } } } } } }
    #expect(score(.whole).diagnostics.isEmpty)
    #expect(score(.half).diagnostics.map(\.code) == [.measureLength])
  }

  @Test func aMovedRunKeepsItsSyllables() {
    let run = Notes(.c, .d).quarter.lyrics("one", "two")
    for moved in [run, run.transposed(steps: 1, in: .cMajor), run.inverted(around: .c4, in: .cMajor), run.augmented()] {
      #expect(Score { Voice { Measure { moved } } }.abc.contains("w:one two"), "\(moved)")
    }
  }

  @Test func aLengthTakenFromTheNoteBeforeIsScaledToo() {
    let music: [any MeasureComponent] = [Note(.c).eighth, Note(.d), Rest(), Chord([.c4, .e4]), Slur { Note(.e).quarter; Note(.f) }]
    let written: [any MeasureComponent] = [Note(.c).quarter, Note(.d).quarter, Rest(.quarter), Chord([.c4, .e4]).quarter, Slur { Note(.e).half; Note(.f).half }]
    #expect(WriterTests.bar { for part in music.augmented() { part } } == WriterTests.bar { for part in written { part } })
    #expect(WriterTests.bar { for part in written.diminished() { part } } == WriterTests.bar { for part in music { part } })
  }

  @Test func valuesMusicCannotHaveAreReported() {
    #expect(Self.codes { Voice("a") { Measure { Note(.c).whole } }; Voice("a") { Measure { Note(.e).whole } } } == ["invalid-value"])
    #expect(Self.codes { Tempo(0); Voice { Measure { Note(.c).whole } } } == ["invalid-value"])
    #expect(Self.codes { Voice { Measure { Note(.c).whole }; Tempo(-5); Measure { Note(.c).whole } } } == ["invalid-value"])
    #expect(Self.codes { TimeSignature(4, 0); Voice { Measure {} } }.contains("invalid-value"))
    #expect(Self.codes { Voice { Measure { Note(.c).length(.custom(0, 4)); Note(.d).whole } } }.contains("invalid-value"))
    let empty = Score { Voice { Measure { Chord([]).half; Note(.c).half } } }
    #expect(empty.diagnostics.map(\.code.rawValue) == ["invalid-value"] && !empty.abc.contains("[]"))
  }

  @Test func aPatternInAPhraseSaysWhatItCouldNotRead() {
    func problems(_ music: any VoiceComponent) -> [String] { Self.codes { Voice { music } }.filter { $0 == "rhythm-pattern" } }
    let bar = Measure { RhythmPattern("q ? q h").notes(.c4, .e4, .g4) }
    #expect(!problems(bar).isEmpty && problems(Phrase { bar }.octave(by: 1)) == problems(bar))
  }

  @Test func anOctaveInvertsToAUnison() {
    #expect(Interval.octave.inverted() == .perfectUnison && Interval.perfectUnison.inverted() == .octave)
    #expect(Interval.majorThird.inverted() == .minorSixth)
  }
}
