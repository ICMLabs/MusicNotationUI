// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// The DSL fixture set. Use only `import MusicNotationUI` and the public API. Every tune here was written for this repo.
import MusicNotationUI

enum DSLFixtures {
  /// The M2 fixtures and the M3 ones (DSLFixturesM3.swift).
  static let all: [(name: String, score: Score)] = core + breadth

  static let core: [(name: String, score: Score)] = [
    ("scale", scale), ("lengths", lengths), ("accidentals", accidentals), ("rests", rests), ("chords", chords),
    ("tuplets", tuplets), ("grace", grace), ("beams-6-8", beams), ("barlines", barlines), ("repeat", repeated),
    ("endings", endings), ("lyrics", lyrics), ("words", words), ("decorations", decorations),
    ("dynamics", dynamics), ("spans", spans), ("symbols", symbols), ("navigation", navigation),
    ("two-voices", twoVoices), ("header", header), ("overlay", overlay), ("changes", changes),
    ("octaves", octaves),
  ]

  static let scale = Score {
    Title("Scale in C"); Key(.cMajor); TimeSignature(4, 4); Tempo(120)
    Voice("1") {
      Measure { Note(.c); Note(.d); Note(.e); Note(.f) }
      Measure { Note(.g); Note(.a); Note(.b); Note(.c, octave: 5) }
      Measure { Note(.c, octave: 5).whole }
    }
  }

  static let lengths = Score {
    Title("Lengths"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c).half; Note(.d).quarter; Note(.e) }
      Measure { Note(.f).dottedQuarter; Note(.g).eighth; Note(.a).eighth; Note(.b); Note(.c, octave: 5).quarter }
      Measure { Note(.d, octave: 5).sixteenth; Note(.c, octave: 5); Note(.b); Note(.a); Note(.g).quarter.dotted; Note(.f).eighth; Note(.e).quarter }
      Measure { Note(.c, .whole) }
    }
  }

  static let accidentals = Score {
    Title("Accidentals in G"); Key(.gMajor); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.f); Note(.f, accidental: .natural); Note(.b4.flat); Note(.c5.sharp) }
      Measure { Note(.d5, .quarter); Note(.e4.flat); Note(.g3); Note(.a, accidental: .doubleSharp) }
      Measure { Note(.g4, .whole) }
    }
  }

  static let rests = Score {
    Title("Rests"); TimeSignature(3, 4)
    Voice("1") {
      Measure { Note(.c); Rest(); Note(.e) }
      Measure { Rest(.half); Note(.g).eighth; Rest(.eighth) }
      Measure { Rest(measures: 2) }
      Measure { Note(.c, octave: 5).half; Rest(.quarter) }
    }
  }

  static let chords = Score {
    Title("Chords"); Key(.fMajor); TimeSignature(4, 4)
    Voice("1") {
      Measure { Chord { Note(.f); Note(.a); Note(.c, octave: 5) }.half; Chord([.e4, .g4, .b4.flat, .c5]).half }
      Measure { Chord(length: .quarter) { Note(.d); Note(.f) }; Chord([.c4, .e4]); Chord([.f4, .a4, .c5]).half }
    }
  }

  static let tuplets = Score {
    Title("Tuplets"); TimeSignature(2, 4)
    Voice("1") {
      Measure { Tuplet(3, inTimeOf: 2) { Note(.c).eighth; Note(.d).eighth; Note(.e).eighth }; Note(.f).quarter }
      Measure { Note(.g).eighth; Note(.a).eighth; Tuplet(3, inTimeOf: 2) { Note(.b).eighth; Note(.a).eighth; Note(.g).eighth } }
      Measure { Note(.c).half }
    }
  }

  static let grace = Score {
    Title("Grace notes"); Key(.dMajor); TimeSignature(4, 4)
    Voice("1") {
      Measure { Grace(main: Note(.d).quarter) { Note(.e).sixteenth }; Note(.f); Grace(main: Note(.a).half) { Note(.b).sixteenth; Note(.a).sixteenth } }
      Measure { Note(.d, octave: 5).whole }
    }
  }

  static let beams = Score {
    Title("Six-eight"); Key(.eMinor); TimeSignature(6, 8)
    Voice("1") {
      Measure { Note(.e).eighth; Note(.f); Note(.g); Note(.a); Note(.b); Note(.c, octave: 5) }
      Measure { Note(.b).eighth; Note(.a); BeamBreak(); Note(.g); Note(.f).dottedQuarter }
      Measure { Note(.e).dottedHalf }
    }
  }

  static let barlines = Score {
    Title("Bar lines"); TimeSignature(2, 4)
    Voice("1") {
      Measure { Note(.c); Note(.d) }.barline(.double)
      Measure { Note(.e); Note(.f) }.barline(.dotted)
      Measure { Barline(.thickThin); Note(.g); Note(.a) }
      Measure { Note(.b); Note(.c, octave: 5); Barline(.final) }
    }
  }

  static let repeated = Score {
    Title("Repeat"); Key(.dMajor); TimeSignature(4, 4)
    Voice("1") {
      Repeat {
        Measure { Note(.d); Note(.f); Note(.a); Note(.f) }
        Measure { Note(.g); Note(.e); Note(.d).half }
      }
      Repeat {
        Measure { Note(.a); Note(.b); Note(.c, octave: 5); Note(.d, octave: 5) }
        Measure { Note(.a).half; Note(.d).half }
      }
    }
  }

  static let endings = Score {
    Title("Endings"); Key(.gMajor); TimeSignature(3, 4)
    Voice("1") {
      Repeat {
        Measure { Note(.g); Note(.b); Note(.d, octave: 5) }
        Measure { Note(.c, octave: 5); Note(.a); Note(.f) }
      }
      Ending(1) { Measure { Note(.g); Note(.a); Note(.b) } }
      Ending(2) { Measure { Note(.g).dottedHalf }.barline(.final) }
    }
  }

  static let lyrics = Score {
    Title("Lyrics"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c); Note(.c); Note(.g); Note(.g) }
      Measure { Note(.a); Note(.a); Note(.g).half }
      Measure { Note(.f); Note(.f); Note(.e); Note(.e) }
      Measure { Note(.d); Note(.d); Note(.c).half }
      Measure { Note(.g); Note(.g); Note(.f); Note(.f) }
      Measure { Note(.e); Note(.e); Note(.d).half }
      Lyrics("Lan-terns glow on the hill, qui-et stars a-bove us still, and the night is long and _ * deep")
    }
  }

  static let words = Score {
    Title("Words"); TimeSignature(3, 4)
    Voice("1") {
      Measure { Note(.e).lyric("The"); Note(.g).lyric("lamps"); Note(.c, octave: 5).lyric("are") }
      Measure { Note(.b).half.lyric("lit,"); Note(.g).quarter }
      Measure { Note(.c, octave: 5).dottedHalf.lyric("still.") }
      Verses("2. The river runs, the lamps are lit,\nand all the town is still.")
    }
  }

  static let decorations = Score {
    Title("Marks"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c).staccato(); Note(.d).accent(); Note(.e).tenuto(); Note(.f).marcato() }
      Measure { Note(.g).trill(); Note(.a).mordent(); Note(.b).turn(); Note(.c, octave: 5).roll() }
      Measure { Note(.d, octave: 5).upBow(); Note(.c, octave: 5).downBow(); Note(.b).breathMark(); Note(.a).staccato(false) }
      Measure { Note(.g).whole.fermata() }
    }
  }

  static let dynamics = Score {
    Title("Dynamics"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c).pp; Note(.d).p; Note(.e).mp; Note(.f).mf }
      Measure { Note(.g).f; Note(.a).ff; Note(.b).sfz; Note(.c, octave: 5).dynamic(.fff) }
      Measure { Chord([.c4, .e4, .g4]).whole.ppp }
    }
  }

  static let spans = Score {
    Title("Slurs, ties, hairpins"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Slur { Note(.c); Note(.d); Note(.e) }; Note(.f).tied() }
      Measure { Note(.f); Crescendo { Note(.g); Note(.a); Note(.b) } }
      Measure { Decrescendo { Note(.c, octave: 5); Note(.b); Note(.a); Note(.g) } }
      Measure { Diminuendo { Slur { Note(.f).half; Note(.e).half } } }
    }
  }

  static let symbols = Score {
    Title("Chord symbols and text"); Key(.cMajor); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c).half.chordSymbol("C"); Note(.e).half.chordSymbol("Am") }
      Measure { TextAnnotation("rit."); Note(.f).half.chordSymbol("F"); Rest(.half).chordSymbol("G7") }
      Measure { Note(.c).whole.chordSymbol("C").textDecoration("dolce") }
    }
  }

  static let navigation = Score {
    Title("Navigation"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Segno(); Note(.c); Note(.e); Note(.g); Note(.e) }
      Measure { Note(.f).half; Note(.d).half; Fine() }
      Measure { Note(.e); Note(.g); Note(.c, octave: 5); Note(.g) }
      Measure { Note(.c).whole; DalSegno(al: .fine) }
    }
  }

  static let twoVoices = Score {
    Title("Two voices"); Key(.dMajor); TimeSignature(4, 4)
    Voice("RH") {
      Measure { Note(.f); Note(.a); Note(.d, octave: 5); Note(.a) }
      Measure { Note(.g); Note(.b); Note(.e, octave: 5).half }
      Measure { Note(.d, octave: 5).whole }
    }
    Voice("LH") {
      Measure { Note(.d).half; Note(.a).half }
      Measure { Note(.g).half; Note(.a).half }
      Measure { Note(.d).whole }
    }.octave(3).clef(.bass)
  }

  static let header = Score {
    ReferenceNumber(7); Title("Header fields"); Subtitle("every one"); Composer("ICM Labs")
    Origin("Test suite"); Rhythm(.jig); DefaultNoteLength(.eighth); Tempo(116, beat: .dottedQuarter)
    Key(.modal(.d, .dorian)); TimeSignature(6, 8)
    Voice("1") {
      Measure { Note(.d); Note(.e); Note(.f); Note(.g); Note(.a); Note(.b) }
      Measure { Note(.c, octave: 5).dottedQuarter; Note(.a).dottedQuarter }
      Measure { Note(.d).dottedHalf }
    }
  }

  static let overlay = Score {
    Title("Overlay"); TimeSignature(4, 4)
    Voice("1") {
      Measure {
        Overlay {
          Layer { Note(.e, octave: 5).half; Note(.d, octave: 5).half }
          Layer { Note(.c, octave: 5).whole }
        }
      }
      Measure { Note(.c, octave: 5).whole }
    }
  }

  static let changes = Score {
    Title("Changes"); Key(.cMajor); TimeSignature(4, 4); Tempo(100)
    Voice("1") {
      Measure { Note(.c); Note(.d); Note(.e); Note(.f) }
      Key(.aMajor)
      Measure { Note(.a); Note(.c, octave: 5); Note(.e, octave: 5).half }
      TimeSignature(3, 4)
      Tempo(140)
      Measure { Note(.a); Note(.g); Note(.f) }
      Clef(.bass)
      Measure { Note(.a, octave: 2).dottedHalf }
    }
  }

  static let octaves = Score {
    Title("Octaves"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c); Note(.e); Note(.g); Note(.c).octave(by: 1) }
      Measure { Note(.c); Note(.e); Note(.g).octave(3); Note(.c6) }.octave(4)
      Measure { Note(.c).whole }
    }.octave(5)
  }
}
