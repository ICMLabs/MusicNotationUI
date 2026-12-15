// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let marks = LabPage(
    id: "marks", title: "Decorations and dynamics",
    summary: "Articulations, ornaments, bowings, dynamics, slurs and hairpins, and text above the staff.",
    file: #filePath, scores: [marksScore]) { AnyView(LabScore(marksScore)) }
}

// sample:begin
let marksScore = Score {
  Title("Marks"); TimeSignature(4, 4)
  Voice("1") {
    Measure { Note(.c).staccato().p; Note(.d).accent(); Note(.e).tenuto(); Note(.f).marcato() }
    Measure { Note(.g).trill().mf; Note(.a).mordent(); Note(.b).turn(); Note(.c, octave: 5).roll() }
    Measure { Note(.d, octave: 5).upBow(); Note(.c, octave: 5).downBow(); Note(.b).breathMark(); Note(.a).textDecoration("dolce") }
    Measure { Slur { Note(.g); Note(.a); Note(.b) }; Note(.c, octave: 5).f }
    Measure { Crescendo { Note(.c); Note(.e); Note(.g); Note(.c, octave: 5) } }
    Measure { Decrescendo { Note(.c, octave: 5).half; Note(.g).half } }
    Measure { Note(.c).whole.pp.fermata() }
  }
}
// sample:end
#endif
