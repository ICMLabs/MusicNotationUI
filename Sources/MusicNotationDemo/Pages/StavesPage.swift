// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let staves = LabPage(
    id: "staves", title: "Staves and grand staff",
    summary: "A grand staff with a brace, and a bracketed group with two voices sharing a staff.",
    file: #filePath, scores: [pianoScore, choirScore]) {
      AnyView(VStack(alignment: .leading, spacing: 16) { LabScore(pianoScore); LabScore(choirScore) })
    }
}

// sample:begin
let pianoScore = Score {
  Title("Grand staff"); Key(.dMajor); TimeSignature(3, 4)
  GrandStaff {
    Voice("Right") {
      Measure { Note(.f); Note(.a); Note(.d, octave: 5) }
      Measure { Note(.e, octave: 5).half; Note(.c, octave: 5).quarter }
      Measure { Note(.d, octave: 5).dottedHalf }
    }
    Voice("Left") {
      Measure { Note(.d).dottedHalf }
      Measure { Note(.a, octave: 2).dottedHalf }
      Measure { Note(.d).dottedHalf }
    }.octave(3).clef(.bass)
  }
}

let choirScore = Score {
  Title("Choir"); TimeSignature(4, 4)
  StaffGroup(.bracket) {
    Staff {
      Voice("S") { Measure { Note(.e, octave: 5).half; Note(.d, octave: 5).half }; Measure { Note(.c, octave: 5).whole } }
      Voice("A") { Measure { Note(.c, octave: 5).half; Note(.b).half }; Measure { Note(.g).whole } }
    }
    Voice("B") { Measure { Note(.c).half; Note(.g, octave: 2).half }; Measure { Note(.c).whole } }.octave(3).clef(.bass)
  }
}
// sample:end
#endif
