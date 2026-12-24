// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let fonts = LabPage(
    id: "fonts", title: "Fonts and signs",
    summary: "Any installed font for the score's text, and music signs for the app's own.",
    file: #filePath, scores: [fontsScore.font("American Typewriter")]) { AnyView(FontsView()) }
}

// sample:begin
let fontsScore = Score {
  Title("The Harbor Bell"); Composer("Trad."); Key(.gMajor); TimeSignature(3, 4)
  Voice {
    Measure { Note(.g).chordSymbol("G"); Note(.b); Note(.d5) }
    Measure { Note(.e5).half.chordSymbol("C"); Note(.d5) }
    Lyrics("Hear the wa- ter ring")
  }
}
.font("Gill Sans", size: 24, for: .title)

struct FontsView: View {
  @State private var family: String? = "American Typewriter"

  var body: some View {
    VStack(alignment: .leading) {
      ScoreFontPicker("Font", selection: $family).frame(maxWidth: 300)
      LabScore(fontsScore.font(family))
      Label("Loud", music: .forte)
      Text("Count the \(music: .quarterNote), then rest: \(music: .quarterRest)")
    }
    .font(.title2)
  }
}
// sample:end
#endif
