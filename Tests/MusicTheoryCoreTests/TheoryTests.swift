// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import MusicTheoryCore
import Testing

@Suite struct TheoryTests {
  @Test func midiNumbers() {
    #expect(Pitch(step: .c).midiNoteNumber == 60)
    #expect(Pitch(step: .a).midiNoteNumber == 69)
    #expect(Pitch(step: .c, accidental: .sharp, octave: -1).midiNoteNumber == 49)
    #expect(Pitch(midiNoteNumber: 61) == Pitch(step: .c, accidental: .sharp))
    #expect(Pitch(midiNoteNumber: 58, preferFlats: true) == Pitch(step: .b, accidental: .flat, octave: -1))
    #expect(abs(Pitch(step: .a).frequency - 440) < 0.001)
  }

  @Test func ordering() {
    let cSharp = Pitch(step: .c, accidental: .sharp), dFlat = Pitch(step: .d, accidental: .flat)
    #expect(cSharp.isEnharmonic(with: dFlat) && cSharp != dFlat && cSharp < dFlat)
    #expect(Pitch(step: .b, octave: -1) < Pitch(step: .c))
    #expect(Pitch(diatonicIndex: -1) == Pitch(step: .b, octave: -1))
  }

  @Test func intervals() {
    #expect(Interval.majorThird.semitones == 4 && Interval.perfectFifth.semitones == 7)
    #expect(Interval(number: 5, quality: .major) == nil)
    #expect(Interval(number: 10, semitones: 16) == Interval(number: 10, quality: .major))
    #expect(Interval.majorThird.inverted() == .minorSixth)
    #expect(Interval.perfectFifth.name == "Perfect 5th" && Interval.majorThird.notation == "M3")
    #expect(Pitch(step: .c, accidental: .sharp) + .majorThird == Pitch(step: .e, accidental: .sharp))
    #expect(Pitch(step: .e) - .majorThird == Pitch(step: .c))
    #expect(Pitch(step: .c).interval(to: Pitch(step: .g)) == .perfectFifth)
    #expect(Interval(from: Pitch(step: .c), to: Pitch(step: .d, accidental: .sharp)) == .augmentedSecond)
  }

  @Test func keys() {
    #expect(KeySignature.gMajor.fifths == 1 && KeySignature.bFlatMinor.fifths == -5)
    #expect(KeySignature.modal(.d, .dorian).fifths == 0 && KeySignature.modal(.g, .mixolydian).fifths == 0)
    #expect(KeySignature.modal(.a, .mixolydian).fifths == 2)
    #expect(KeySignature.fSharpMinor.tonic == NoteName(step: .f, accidental: 1))
    #expect(KeySignature.eFlatMajor.tonic.asciiName == "Eb")
    #expect(KeySignature(fifths: -2) == .bFlatMajor && KeySignature(fifths: 3, mode: .aeolian) == .fSharpMinor)
    #expect(KeySignature(fifths: 0, mode: .dorian) == .modal(.d, .dorian))
    #expect(KeySignature.aMinor.relative == .cMajor && KeySignature.cMajor.parallel == .cMinor)
    #expect(Mode.dorian.semitones == [0, 2, 3, 5, 7, 9, 10] && Mode.dorian.hasMinorThird)
  }

  @Test func noteNames() {
    #expect(NoteName(pitchClass: 10, preferFlats: true).asciiName == "Bb")
    #expect(NoteName(pitchClass: 6).name == "F\u{266F}")
    #expect((NoteName(step: .d) + .majorThird).asciiName == "F#")
  }
}
