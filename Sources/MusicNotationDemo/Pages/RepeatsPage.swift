// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let repeats = LabPage(
    id: "repeats", title: "Repeats, endings and navigation",
    summary: "Repeat signs with first and second endings, then a segno, Fine and D.S. al Fine. Repeats and endings "
      + "play; the D.S. jump is drawn but not played, as in abcjs (Docs/KNOWN-ABCJS-ISSUES.md).",
    file: #filePath, scores: [repeatsScore, navigationScore]) {
      AnyView(VStack(alignment: .leading, spacing: 16) { LabScore(repeatsScore); LabScore(navigationScore) })
    }
}

// sample:begin
let repeatsScore = Score {
  Title("Repeats and endings"); Key(.gMajor); TimeSignature(3, 4)
  Voice("1") {
    Repeat {
      Measure { Note(.g); Note(.b); Note(.d, octave: 5) }
      Measure { Note(.c, octave: 5); Note(.a); Note(.f, accidental: .sharp) }
    }
    Ending(1) { Measure { Note(.g); Note(.a); Note(.b) } }
    Ending(2) { Measure { Note(.g).dottedHalf }.barline(.final) }
  }
}

let navigationScore = Score {
  Title("Navigation"); TimeSignature(4, 4)
  Voice("1") {
    Measure { Segno(); Note(.c); Note(.e); Note(.g); Note(.e) }
    Measure { Note(.f).half; Note(.d).half; Fine() }
    Measure { Note(.e); Note(.g); Note(.c, octave: 5); Note(.g) }
    Measure { Note(.c).whole; DalSegno(al: .fine) }
  }
}
// sample:end
#endif
