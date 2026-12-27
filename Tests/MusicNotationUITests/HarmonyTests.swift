// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

import MusicNotationUI
import Testing

@Suite struct HarmonyTests {
  @Test func pitchSetKeepsOneSpellingPerSoundLowestFirst() {
    let set = PitchSet(.g4, .c4, .e4, .c4, .d4.flat, .c4.sharp)
    #expect(set.pitches == [.c4, .d4.flat, .e4, .g4])
    #expect(set.pitchClasses == [0, 1, 4, 7])
    #expect(set.contains(.c4.sharp))
  }

  @Test func pitchSetAlgebraAndTransposition() {
    let c = PitchSet(.c4, .e4, .g4), am = PitchSet(.a3, .c4, .e4)
    #expect(c.union(am).pitches == [.a3, .c4, .e4, .g4])
    #expect(c.intersection(am).pitches == [.c4, .e4])
    #expect(c.subtracting(am).pitches == [.g4])
    #expect((PitchSet(.c4, .e4) + .majorSecond).pitches == [.d4, .f4.sharp])
    #expect((c - .octave).pitches == [.c3, .e3, .g3])
  }

  @Test func inversionsMoveTheLowestNotesUp() {
    #expect(Chord(.c4, .major).inversion1.pitches == [.e4, .g4, .c5])
    #expect(Chord(.c4, .major).inversion2.pitches == [.g4, .c5, .e5])
    #expect(Chord(.g3, 7).inversion3.pitches == [.f4, .g4, .b4, .d5])
    let g7 = Chord(.g3, 7)
    #expect((0...3).map { g7.inv($0).pitches } == [g7, g7.inversion1, g7.inversion2, g7.inversion3].map(\.pitches))
    #expect([g7.inv1, g7.inv2, g7.inv3].map(\.pitches) == (1...3).map { g7.inv($0).pitches })
    let looped = Score { Voice { for n in 0...2 { Measure { Chord(.c4, .major).inv(n).whole } } } }
    #expect(looped.diagnostics.isEmpty)
  }

  @Test func anInversionTheChordDoesNotHaveWarns() {
    let triad = Chord(.c4, .major)
    func codes(_ component: any MeasureComponent) -> [DSLDiagnostic.Code] {
      Score { Voice { Measure { component } } }.diagnostics.map(\.code)
    }
    #expect(triad.inv(3).pitches == triad.inv2.pitches)
    #expect(triad.inv(-1).pitches == triad.pitches)
    #expect(codes(triad.inv(3).whole) == [.voicingSkipped])
    #expect(codes(triad.inv(-1).whole) == [.voicingSkipped])
    #expect(codes(triad.inv2.whole).isEmpty)
  }

  @Test func slashBassGoesUnderTheChordAndIntoTheSymbol() {
    let chord = Chord(.c4, .major).chordSymbol("C").over(.e5)
    #expect(chord.pitches == [.e3, .c4, .e4, .g4])
    let abc = Score { Voice("1") { Measure { chord.whole } } }.abc
    #expect(abc.contains("\"C/E\""))
  }

  @Test func progressionInMajor() throws {
    let progression = try #require(Progression(romanNumerals: "I vi ii7 V7 I V/V N6 bVII", in: .cMajor))
    #expect(progression.symbols == ["C", "Am", "Dm7", "G7", "C", "D", "Db/F", "Bb"])
    #expect(progression.chords[3].pitches == [.g4, .b4, .d5, .f5])
    #expect(progression.chords[6].pitches == [.f4, .a4.flat, .d5.flat])
  }

  @Test func progressionInMinorRaisesTheLeadingTone() throws {
    let progression = try #require(Progression(romanNumerals: "i iv V7 vii°7 i64 VI", in: .aMinor))
    #expect(progression.symbols == ["Am", "Dm", "E7", "G#dim7", "Am/E", "F"])
    #expect(progression.chords[3].pitches.first == .g4.sharp)
    #expect(progression.chords[4].pitches == [.e5, .a5, .c6])
    // G♯ is written with its sharp; the key signature has none.
    #expect(Score { Key(.aMinor); Voice("1") { Measure { progression.chords[2].whole } } }.abc.contains("^G"))
  }

  @Test func progressionRejectsWhatItCannotRead() {
    #expect(Progression(romanNumerals: "I IV Ger+6", in: .cMajor) == nil)
    #expect(Progression(romanNumerals: "I V", in: .modal(.d, .dorian)) == nil)
    #expect(Progression(romanNumerals: "I Q", in: .cMajor) == nil)
  }

  @Test func neoRiemannianMovesChangeOneNote() {
    let c = PitchSet(.c4, .e4, .g4), am = PitchSet(.a3, .c4, .e4)
    #expect(c.parallel?.pitches == [.c4, .e4.flat, .g4])
    #expect(c.relative?.pitches == [.c4, .e4, .a4])
    #expect(c.leadingToneExchange?.pitches == [.b3, .e4, .g4])
    #expect(am.relative?.pitches == [.g3, .c4, .e4])
    #expect(PitchSet(.e4, .g4, .b4).leadingToneExchange?.pitches == [.e4, .g4, .c5])
    #expect(c.parallel?.parallel == c)
    #expect(PitchSet(.c4, .e4, .g4, .b4).relative == nil)
    #expect(PitchSet(.c4, .e4, .g4.sharp).parallel == nil)
  }

  @Test func rangeOfAVoiceAndOfTheScore() {
    let score = Score {
      Voice("high") { Measure { Note(.g4); Chord([.c5, .e5]); Grace(main: Note(.d5)) { Note(.a5) }; Note(.d5) } }
      Voice("low") { Measure { Note(.c3).whole } }
    }
    #expect(score.range(of: "high") == Pitch.g4...Pitch.a5)
    #expect(score.range() == Pitch.c3...Pitch.a5)
    #expect(score.range(of: "missing") == nil)
  }

  @Test func outOfRangeNotesAreWarnedPerBar() {
    let score = Score {
      TimeSignature(4, 4)
      Voice("violin") {
        Measure { Note(.d3); Note(.g3); Note(.a3); Note(.b3) }
        Measure { Note(.c4).whole }
      }.instrument(.violin)
      Voice("piano") { Measure { Note(.d3).whole } }
    }
    let warnings = score.diagnostics.filter { $0.code == DSLDiagnostic.Code.outOfRange }
    #expect(warnings.count == 1)
    #expect(warnings.first?.voice == "violin")
    #expect(warnings.first?.measure == 1)
    #expect(warnings.first?.message.contains("D3") == true)
    #expect(InstrumentSound.allCases.map(\.rawValue) == Array(0...127), "every General MIDI program has a name")
    #expect(InstrumentSound.violin.range == Pitch.g3...Pitch.a7)
  }

  @Test func playableRangeOverridesTheInstrument() {
    let singer = Score {
      TimeSignature(4, 4)
      Voice("Soprano") { Measure { Note(.b3); Note(.c4); Note(.a5); Note(.c6) } }.playableRange(.c4 ... .a5)
    }
    let warnings = singer.diagnostics.filter { $0.code == DSLDiagnostic.Code.outOfRange }
    #expect(warnings.count == 1)
    #expect(warnings.first?.message == "B3, C6 are outside the voice's range, C4–A5")
    let widened = Score {
      TimeSignature(4, 4)
      Voice("violin") { Measure { Note(.f3).whole } }.instrument(.violin).playableRange(.f3 ... .a7)
    }
    #expect(widened.diagnostics.isEmpty)
  }
}
