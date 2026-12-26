// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let notes = LabPage(
    id: "notes", title: "Notes, rhythm, chords and lyrics",
    summary: "Pitches and lengths, rests, ties, tuplets, grace notes, chords, chord symbols and a verse of lyrics.",
    file: #filePath, scores: [notesScore]) { AnyView(LabScore(notesScore)) }
}

// sample:begin
let notesScore = Score {
  Title("Evening Song"); Composer("Lab (Open)")
  Key(.fMajor); TimeSignature(4, 4); Tempo(84); Setting(.barsPerLine(2))
  Voice("Melody") {
    Measure { Note(.f).chordSymbol("F"); Note(.a).eighth; Note(.c, octave: 5).eighth; Note(.f, octave: 5).half }
    Measure { Note(.e, octave: 5).chordSymbol("C7"); Note(.d, octave: 5); Note(.c, octave: 5).half.tied() }
    Measure { Note(.c, octave: 5).chordSymbol("Dm"); Tuplet(3, inTimeOf: 2) { Note(.d, octave: 5).eighth; Note(.c, octave: 5).eighth; Note(.b).eighth }; Note(.a).half }
    Measure { Grace(main: Note(.g).half.chordSymbol("Gm7")) { Note(.a).sixteenth }; Chord([.e4, .g4, .c5]).quarter.chordSymbol("C7"); Rest() }
    Measure { Chord { Note(.f); Note(.a); Note(.c, octave: 5) }.whole.chordSymbol("F").fermata() }
    Lyrics("Eve-ning comes, the lamps are lit, _ all is still and qui-et, rest.")
  }
}
// sample:end
#endif
