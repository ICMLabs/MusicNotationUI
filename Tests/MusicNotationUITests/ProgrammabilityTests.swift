// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Programming music the SwiftUI way: control flow and data in every builder, your own components with a builder
// body, optional components. And the 0.5.0 API: one font setting, rhythm patterns that take marks, Scale's
// direction, numbered voices, graces before chords.
import MusicNotationEngine
@testable import MusicNotationUI
import Testing

/// The music lines of a score: the lines after the header that are not fields or directives.
private func music(_ score: Score) -> String {
  score.abc.split(separator: "\n").filter { line in
    !line.hasPrefix("%%") && !(line.count > 1 && line.dropFirst().first == ":" && line.first!.isLetter)
  }.joined(separator: "\n")
}

private struct LocalCadence: MeasureComponent, ComposedComponent {
  var into: Pitch = .c5

  @MeasureBuilder var body: some MeasureComponent {
    Note(.g4).half
    Note(into).half
  }
}

private struct LocalTwice: VoiceComponent, ComposedComponent {
  let content: [any MeasureComponent]

  init(@MeasureBuilder _ content: () -> [any MeasureComponent]) { self.content = content() }

  @VoiceBuilder var body: some VoiceComponent {
    Measure { content }
    Measure { content }
  }
}

/// A body of the wrong level.
private struct Misplaced: MeasureComponent, ComposedComponent {
  var body: some VoiceComponent { Measure { Note(.c).whole } }
}

private enum Part: CaseIterable { case melody, bass }

@Suite struct ProgrammabilityTests {
  @Test func controlFlowAndDataInBuilders() {
    let pitches: [Pitch] = [.c4, .e4, .g4, .c5]
    let showTitle = true
    let score = Score {
      if showTitle { Title("Data") }
      for part in Part.allCases {
        Voice {
          switch part {
          case .melody: Measure { for p in pitches { Note(p).quarter } }
          case .bass: Measure { Note(.c3).whole }
          }
        }
      }
    }
    #expect(score.abc.contains("T:Data"))
    #expect(score.abc.contains("V:1") && score.abc.contains("V:2"))
    #expect(score.diagnostics.isEmpty)
  }

  @Test func aBuilderBodyStandsWhereTheComponentIs() {
    let composed = Score { Voice { Measure { LocalCadence(); LocalCadence(into: .e5) } } }
    let written = Score { Voice { Measure { Note(.g4).half; Note(.c5).half; Note(.g4).half; Note(.e5).half } } }
    #expect(music(composed) == music(written))
    let twice = Score { Voice { LocalTwice { Note(.c4).half; Note(.g4).half } } }
    let both = Score { Voice { Measure { Note(.c4).half; Note(.g4).half }; Measure { Note(.c4).half; Note(.g4).half } } }
    #expect(music(twice) == music(both))
  }

  @Test func aBodyOfTheWrongLevelIsReported() {
    let score = Score { Voice { Measure { Misplaced() } } }
    #expect(score.diagnostics.contains { $0.code == .unsupportedComponent })
  }

  @Test func optionalComponentsAddNothingWhenNil() {
    let none: Note? = nil
    let pickup: Note? = Note(.e4).half
    #expect(music(Score { Voice { Measure { none; Note(.c4).whole } } })
      == music(Score { Voice { Measure { Note(.c4).whole } } }))
    #expect(music(Score { Voice { Measure { pickup; Note(.c4).half } } })
      == music(Score { Voice { Measure { Note(.e4).half; Note(.c4).half } } }))
    let bass: Voice? = nil
    let staff = Score { GrandStaff { Voice("1") { Measure { Note(.c4).whole } }; bass } }
    #expect(!staff.abc.contains("V:2"))
  }

  @Test func unnamedVoicesAreNumberedAroundNamedOnes() {
    let score = Score {
      Voice("2") { Measure { Note(.c).whole } }
      Voice { Measure { Note(.d).whole } }
      Voice { Measure { Note(.e).whole } }
    }
    #expect(score.voiceIDs == ["2", "1", "3"])
  }

  @Test func oneFontSettingWhereTheInnerWins() {
    let score = Score {
      Setting(.font(FontSpec(family: "Times", size: 20), for: .title))
      Voice { Measure { Note(.c).whole } }
    }
    .font(FontSpec(family: "Times", size: 10))
    #expect(score.abc.contains("%%titlefont Times 20"))
    #expect(!score.abc.contains("%%titlefont Times 10"))
    #expect(score.abc.contains("%%wordsfont Times 10"))
  }

  @Test func aRhythmPatternTakesNoteMarks() {
    let score = Score { Voice { Measure { RhythmPattern("q q h").notes(.c4, .d4, .e4).staccato() } } }
    #expect(music(score).contains(".C2 .D2 .E4"))
  }

  @Test func scaleDirectionIsOneModifier() {
    #expect(Scale(.major, tonic: .c, octave: 4).direction(.down).direction == .down)
  }

  @Test func graceNotesBeforeAChordAndSlashed() throws {
    let score = Score {
      Voice {
        Measure {
          Grace(main: Chord(.major, root: .c4)) { Note(.b3) }
          Grace(main: Note(.d4), slashed: true) { Note(.e4) }
          Note(.c4).half
        }
      }
    }
    #expect(music(score).contains("{B,}[CEG]"))
    #expect(music(score).contains("{/E}D"))
    let rendering = try Engine.shared.render(abc: score.abc)
    #expect(rendering.warnings.isEmpty, "\(rendering.warnings)")
    #expect(rendering.notes.count >= 3)
  }

  @Test func phraseCopies() {
    #expect(Phrase { Measure { Note(.c).whole } }.copies(3).copyCount == 3)
  }
}
