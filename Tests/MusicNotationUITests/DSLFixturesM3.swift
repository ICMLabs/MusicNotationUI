// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// M3 fixtures: staff groups, text and space, settings, %%MIDI basics and the writing helpers. Public API
// only, like DSLFixtures.swift. Every tune here was written for this repo.
import MusicNotationUI

extension DSLFixtures {
  static let breadth: [(name: String, score: Score)] = [
    ("grand-staff", grandStaff), ("staff-groups", staffGroups), ("text-blocks", textBlocks),
    ("systems", systems), ("settings", settings), ("instruments", instruments), ("beat-accents", beatAccents),
    ("accompaniment", accompaniment), ("accompaniment-changes", accompanimentChanges), ("scales", scales),
    ("notes-groups", notesGroups), ("phrases", phrases), ("arpeggios", arpeggios), ("motifs", motifs),
    ("rhythm-patterns", rhythmPatterns), ("key-literals", keyLiterals), ("transposed", transposedParts),
  ]

  static let grandStaff = Score {
    Title("Grand staff"); Key(.gMajor); TimeSignature(3, 4); Tempo(90)
    GrandStaff {
      Voice("RH") {
        Measure { Note(.g); Note(.b); Note(.d, octave: 5) }
        Measure { Note(.c, octave: 5).half; Note(.b).quarter }
        Measure { Note(.g).dottedHalf }
      }
      Voice("LH") {
        Measure { Note(.g, octave: 2).dottedHalf }
        Measure { Note(.a).dottedHalf }
        Measure { Note(.g, octave: 2).dottedHalf }
      }.octave(3).clef(.bass)
    }
  }

  static let staffGroups = Score {
    Title("Choir and piano"); TimeSignature(4, 4)
    StaffGroup(.bracket) {
      Staff {
        Voice("S") { Measure { Note(.e, octave: 5).half; Note(.d, octave: 5).half }; Measure { Note(.c, octave: 5).whole } }
        Voice("A") { Measure { Note(.c, octave: 5).half; Note(.b).half }; Measure { Note(.g).whole } }
      }
      Voice("B") { Measure { Note(.c).half; Note(.g, octave: 2).half }; Measure { Note(.c).whole } }.octave(3).clef(.bass)
    }
    Voice("Pno") { Measure { Chord([.c4, .e4, .g4]).whole }; Measure { Chord([.c4, .e4, .g4]).whole } }
  }

  static let textBlocks = Score {
    Title("Text blocks"); TimeSignature(4, 4)
    TextBlock("Play each line slowly first.")
    Voice("1") {
      Measure { Note(.c); Note(.d); Note(.e); Note(.f) }
      TextBlock("Second line\nlouder", alignment: .center)
      Measure { Note(.g); Note(.a); Note(.b); Note(.c, octave: 5) }
      VerticalSpace(30)
      Measure { Note(.c, octave: 5).whole }
      PageBreak()
      Measure { Note(.c).whole }
    }
  }

  static let systems = Score {
    Title("Systems"); TimeSignature(2, 4)
    Voice("1") {
      StaffSystem { Measure { Note(.c); Note(.d) }; Measure { Note(.e); Note(.f) } }
      StaffSystem(barsPerLine: 3) {
        Measure { Note(.g); Note(.a) }; Measure { Note(.b); Note(.c, octave: 5) }; Measure { Note(.d, octave: 5).half }
        Measure { Note(.c, octave: 5); Note(.g) }; Measure { Note(.c).half }
      }
    }
  }

  static let settings = Score {
    Title("Settings"); Composer("ICM Labs"); TimeSignature(4, 4); Tempo(100)
    Setting(.staffWidth(420)); Setting(.scaleEffect(0.9)); Setting(.leftMargin(20)); Setting(.topMargin(10))
    Setting(.barNumbers(.everyBar)); Setting(.barsPerLine(2)); Setting(.showsTempo(false))
    Setting(.font(FontSpec(family: "Helvetica", size: 24, weight: .bold), for: .title))
    Setting(.font(FontSpec(family: "Helvetica", size: 12), for: .composer))
    Voice("1") {
      Measure { Note(.c); Note(.e); Note(.g); Note(.e) }
      Measure { Note(.d); Note(.f); Note(.a); Note(.f) }
      Measure { Note(.e); Note(.g); Note(.b); Note(.g) }
      Measure { Note(.c, octave: 5).whole }
    }
  }

  static let instruments = Score {
    Title("Instruments"); TimeSignature(4, 4)
    Voice("Fl") { Measure { Note(.g, octave: 5); Note(.a, octave: 5); Note(.b, octave: 5); Note(.c, octave: 6) } }
      .instrument(.flute)
    Voice("Vc") { Measure { Note(.c).half; Note(.g, octave: 2).half } }.octave(3).clef(.bass).instrument(program: 42)
  }

  static let beatAccents = Score {
    Title("Beat accents"); TimeSignature(4, 4)
    BeatAccents(downbeat: 120, strong: 90, other: 50)
    Voice("1") {
      Measure { Note(.c).eighth; Note(.c); Note(.c); Note(.c); Note(.c); Note(.c); Note(.c); Note(.c) }
      Measure { Note(.c).whole }
    }
  }

  static let accompaniment = Score {
    Title("Waltz"); Key(.gMajor); TimeSignature(3, 4); Tempo(120)
    Accompaniment(.waltz, bass: .acousticBass, chords: .acousticGuitarNylon).velocity(bass: 90, chords: 60)
    Voice("1") {
      Measure { Note(.b).half.chordSymbol("G"); Note(.d, octave: 5).quarter }
      Measure { Note(.c, octave: 5).half.chordSymbol("C"); Note(.a).quarter }
      Measure { Note(.a).half.chordSymbol("D7"); Note(.f, accidental: .sharp).quarter }
      Measure { Note(.g).dottedHalf.chordSymbol("G") }
    }
  }

  static let accompanimentChanges = Score {
    Title("Comping changes"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c).whole.chordSymbol("C") }
      Accompaniment(.arpeggio(.up))
      Measure { Note(.b, octave: 3).whole.chordSymbol("G7") }
      Accompaniment.off
      Measure { Note(.c).whole.chordSymbol("C") }
      Accompaniment([.bass, .rest, .chord, .rest])
      Measure { Note(.a, octave: 3).whole.chordSymbol("Am") }
    }
  }

  static let scales = Score {
    Title("Scales"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Scale(.major, tonic: .d4).eighth }
      Measure { Scale(.harmonicMinor, tonic: .a, octave: 4).eighth.direction(.down) }
      Measure { Scale(.majorPentatonic, tonic: .g4).eighth.octaves(2).first(8) }
      Measure { Scale(.dorian, tonic: .d, octave: 4).quarter.from(.third).first(4) }
      Measure { Scale(.major, tonic: .c4).chord(on: .fifth, size: .seventh).whole }
    }
  }

  static let notesGroups = Score {
    Title("Notes and groups"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Notes(.c, .d, .e, .f).quarter }
      Measure { Notes(.g4, .a4, .b4, .c5).eighth.staccato(); Note(.c, octave: 5).half }
      Measure { MusicGroup { Note(.c); Note(.e); Note(.g); Note(.e) }.length(.quarter).octave(by: 1).accent() }
      Measure { Notes(.c, .e, .g).transposed(by: 2).quarter; Rest() }
    }
  }

  static let phrases = Score {
    Title("Phrases"); TimeSignature(3, 4)
    Voice("1") {
      Phrase { Measure { Note(.c); Note(.e); Note(.g) }; Measure { Note(.c).dottedHalf } }.octave(5).copies(2)
      Measure { Note(.g); Note(.f); Note(.e) }.copies(2)
      Phrase { Measure { Note(.d).dottedHalf } }.transposed(by: -2)
    }
  }

  static let arpeggios = Score {
    Title("Arpeggios"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Chord([.c4, .e4, .g4]).half.arpeggiate(); Chord([.f4, .a4, .c5]).half.arpeggiate() }
      Measure { Chord([.c4, .e4, .g4, .c5]).arpeggio(.up, .eighth); Chord([.c4, .e4, .g4, .c5]).arpeggio(.down, .eighth) }
      Measure { Chord([.d4, .f4, .a4]).arpeggio(.upAndDown, .eighth); Rest(.dottedQuarter) }
    }
  }

  static let motifCells: [Note] = [Note(.c).eighth, Note(.d).eighth, Note(.e).quarter]

  static let motifs = Score {
    Title("Motifs"); Key(.cMajor); TimeSignature(2, 4)
    Voice("1") {
      Measure { motifCells }
      Measure { motifCells.transposed(steps: 2, in: .cMajor) }
      Measure { motifCells.inverted(around: .e4, in: .cMajor) }
      Measure { motifCells.retrograde }
      Measure { motifCells.diminished(by: 2); Rest(.quarter) }
    }
  }

  static let clave: RhythmPattern = "q. q. q | r q q r"

  static let rhythmPatterns = Score {
    Title("Rhythm patterns"); TimeSignature(4, 4)
    Voice("1") {
      Measure { RhythmPattern("q. q. q").notes(.c4, .e4, .g4) }
      Measure { RhythmPattern("r q q r").notes(.c5, .g4) }
      Measure { RhythmPattern("3(e e e) h").notes(.c4, .d4, .e4) ; Note(.c).quarter }
      Measure { RhythmPattern([.eighth, .eighth, .quarter, .half]).notes(.f4, .a4, .c5) }
    }
  }

  static let keyLiterals = Score {
    Title("Key literals"); TimeSignature(4, 4)
    Key("Ddor")
    Voice("1") {
      Measure { Note(.d); Note(.e); Note(.f); Note(.g) }
      Key("F#m")
      Measure { Note(.f); Note(.a); Note(.c, octave: 5).half }
      Key("Bb")
      Measure { Note(.b, octave: 3); Note(.d); Note(.f).half }
    }
  }

  static let transposedParts = Score {
    Title("Transposed in the DSL"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c); Note(.e); Note(.g); Note(.c, octave: 5) }.transposed(by: 5)
      Measure { Note(.c).transposed(by: 1); Note(.e).transposed(by: -1); Chord([.c4, .e4, .g4]).transposed(by: 3).half }
    }
  }
}
