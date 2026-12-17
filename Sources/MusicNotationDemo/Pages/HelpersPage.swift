// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let helpers = LabPage(
    id: "helpers", title: "Writing helpers",
    summary: "Scales, chord qualities, arpeggios, motif transforms and rhythm patterns. Each one writes plain notes.",
    file: #filePath, scores: [helpersScore]) { AnyView(LabScore(helpersScore)) }
}

// sample:begin
let motif: [Note] = [Note(.c).eighth, Note(.d).eighth, Note(.e).quarter]

let helpersScore = Score {
  Title("Writing helpers"); Key(.cMajor); TimeSignature(4, 4)
  Voice("1") {
    Measure { Scale(.major, tonic: .d4).eighth }
    Measure { Scale(.blues, tonic: .a3).eighth.first(6); Rest(.quarter) }
    Measure { Chord(.dom7, root: .g3).half.arpeggiate(); Chord([.c4, .e4, .g4, .c5]).arpeggio(.up, .eighth) }
    Measure { motif; motif.transposed(steps: 2, in: .cMajor) }
    Measure { motif.inverted(around: .e4, in: .cMajor); motif.retrograde }
    Measure { RhythmPattern("q. q. q").notes(.c4, .e4, .g4) }
    Measure { RhythmPattern("3(e e e) h").notes(.c4, .e4, .g4); Note(.c, octave: 5).quarter }
  }
}
// sample:end
#endif
