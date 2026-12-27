// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Every Swift block in the documentation's articles is copied from this file, and `DocExamplesTests` checks that it
// still is. So each example compiles, and each score below renders without a diagnostic.

import AVFoundation
import Foundation
import MusicNotationUI
import SwiftUI
import Testing

let motif: [Note] = [Note(.c).eighth, Note(.d).eighth, Note(.e).quarter]

let cMajor = PitchSet(.c4, .e4, .g4)
let aMinor = PitchSet(.a3, .c4, .e4)

let progression = Progression(romanNumerals: "I vi ii7 V7 I", in: .cMajor)!

/// The README's first example.
enum ReadMe {
  static let tune = Score {
    Title("Scale")
    Key(.dMajor)
    TimeSignature(4, 4)
    Tempo(100)
    Setting(.staffWidth(360))
    Voice("1") {
      Measure { .d4; .e4; .f4; .g4 }
      Measure { .a4; .b4; .c5; .d5 }
    }
  }

  struct TuneView: View {
    @State private var player = ScorePlayer()
    var body: some View {
      VStack {
        ScoreView(score: tune).highlighting(player)
        Button("Play") { Task { try await player.play(tune) } }
      }
    }
  }
}

enum DocExamples {
  // MARK: - Cheat sheet

  static let cheatSheet = Score {
    Title("Cheat Sheet"); Composer("Trad."); Key(.gMajor); TimeSignature(4, 4); Tempo(100)
    Voice("Tune") {
      Measure { Note(.g); Note(.a).eighth; Note(.b).eighth; Note(.d, octave: 5).half }
      Measure { Chord([.g4, .b4, .d5]).half; Rest(.quarter); Note(.f, accidental: .sharp) }
      Repeat {
        Measure { Notes(.g, .a, .b, .c).eighth; Note(.d, octave: 5).half.staccato() }
      }
      Measure { Note(.g).whole.fermata() }.barline(.final)
    }
  }

  // MARK: - Writing notes

  static let pitches = Score {
    Voice {
      Measure { Note(.c); Note(.d, octave: 5); Note(.b, octave: 3); Note(.f, accidental: .sharp) }
      Measure { Note(.c4); Note(.eb4); Note(.gs4); Note(.c5) }
    }
  }

  static let shorthand = Score {
    Voice {
      Measure { .c4; .e4; .fs4.half }
      Measure { .chord(.c4, .e4, .g4); .g4; .rest(.half) }
      Measure { Chord { .c4; .e4; .g4 } }
    }
  }

  static let lengths = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Note(.c).half; Note(.d).eighth; Note(.e).eighth; Note(.f).quarter }
      Measure { Note(.g).dottedQuarter; Note(.a).eighth; Note(.b, .half) }
      Measure { Note(.c, octave: 5).length(.custom(3, 4)); Rest(.quarter) }
    }
  }

  static let restsAndChords = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Rest(.half); Chord([.c4, .e4, .g4]).half }
      Measure { Chord { Note(.f); Note(.a); Note(.c, octave: 5) }.whole }
      Measure { Rest(measures: 2) }
    }
  }

  static let groups = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Tuplet(3, inTimeOf: 2) { Note(.c).eighth; Note(.d).eighth; Note(.e).eighth }; Note(.f).dottedHalf }
      Measure { Grace(main: Note(.g).half) { Note(.a).sixteenth }; Note(.e).half.tied() }
      Measure { Note(.e).quarter; Note(.d).eighth; BeamBreak(); Note(.c).eighth; Note(.d).half }
    }
  }

  static let lyrics = Score {
    TimeSignature(3, 4)
    Voice {
      Measure { Note(.c); Note(.c).eighth; Note(.d).eighth; Note(.c) }
      Measure { Note(.f); Note(.e).half }
      Lyrics("Hap-py birth-day to you")
    }
  }

  static let header = Score {
    ReferenceNumber(1)
    Title("The Kesh"); Subtitle("Jig"); Composer("Trad."); Origin("Ireland")
    Rhythm(.jig); Key(.gMajor); TimeSignature(6, 8); DefaultNoteLength(.eighth)
    Tempo(116, beat: .dottedQuarter)
    Voice {
      Measure { Notes(.g, .a, .g).eighth; Notes(.g, .a, .b).eighth }
    }
  }

  // MARK: - Staves and layout

  static let grandStaff = Score {
    Key(.dMajor); TimeSignature(3, 4)
    GrandStaff {
      Voice("Right") {
        Measure { Note(.f); Note(.a); Note(.d, octave: 5) }
      }
      Voice("Left") {
        Measure { Note(.d).dottedHalf }
      }.octave(3).clef(.bass)
    }
  }

  static let choir = Score {
    TimeSignature(4, 4)
    StaffGroup(.bracket) {
      Staff {
        Voice("S") { Measure { Note(.e, octave: 5).half; Note(.d, octave: 5).half } }
        Voice("A") { Measure { Note(.c, octave: 5).half; Note(.b).half } }
      }
      Voice("B") { Measure { Note(.c).half; Note(.g, octave: 2).half } }.octave(3).clef(.bass)
    }
  }

  static let overlay = Score {
    TimeSignature(4, 4)
    Voice {
      Measure {
        Overlay {
          Layer { Note(.e, octave: 5).half; Note(.d, octave: 5).half }
          Layer { Note(.c).whole }
        }
      }
    }
  }

  static let layout = Score {
    Title("Layout")
    Setting(.staffWidth(500)); Setting(.barNumbers(.everyLine)); Setting(.barsPerLine(2))
    TextBlock("Play gently.", .center)
    Voice {
      Measure { Note(.c).whole }
      Measure { Note(.d).whole }
      SystemBreak()
      Measure { Note(.e).whole }
      Verses("Verses printed after the music.")
    }
  }

  static let fonts: Score = {
    let small = Score { Voice { Measure { Note(.c).whole }; Lyrics("Hush") } }
      .font(FontSpec(family: "Times", size: 12), for: .lyrics, .verses)
    return small
  }()

  static let fontNames: Score = {
    let friendly = Score { Title("Lullaby"); Voice { Measure { Note(.c).whole }; Lyrics("Hush") } }
      .font("Gill Sans", size: 24, for: .title)
      .font("Georgia")
    return friendly
  }()

  // MARK: - Repeats and navigation

  static let repeats = Score {
    TimeSignature(3, 4)
    Voice {
      Repeat {
        Measure { Note(.g); Note(.b); Note(.d, octave: 5) }
      }
      Ending(1) { Measure { Note(.g); Note(.a); Note(.b) } }
      Ending(2) { Measure { Note(.g).dottedHalf }.barline(.final) }
    }
  }

  static let navigation = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Segno(); Note(.c); Note(.e); Note(.g); Note(.e) }
      Measure { Note(.f).half; Note(.d).half; Fine() }
      Measure { Note(.c).whole; DalSegno(al: .fine) }
    }
  }

  // MARK: - Marks and dynamics

  static let marks = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Note(.c).staccato(); Note(.d).accent(); Note(.e).tenuto(); Note(.f).marcato() }
      Measure { Note(.g).trill(); Note(.a).mordent(); Note(.b).turn(); Note(.c, octave: 5).fermata() }
      Measure { Note(.c).p; Note(.e).mf; Note(.g).f; Note(.c, octave: 5).dynamic(.sfz) }
      Measure { Note(.g).chordSymbol("G7"); Note(.f).words("dolce"); Note(.e).half.breathMark() }
    }
  }

  static let spans = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Slur { Note(.c); Note(.d); Note(.e) }; Note(.f) }
      Measure { Crescendo { Note(.c); Note(.e); Note(.g); Note(.c, octave: 5) } }
      Measure { Decrescendo { Note(.c, octave: 5).half; Note(.g).half } }
    }
  }

  // MARK: - Writing helpers

  static let helpers = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Scale(.d4, .major).eighth }
      Measure { Scale(.a3, .minorPentatonic).eighth.first(6); Rest(.quarter) }
      Measure { Chord(.g3, 7).half.arpeggiate(); Chord(.c4, .major).arpeggio(.up, .eighth); Rest(.eighth) }
      Measure { motif; motif.transposed(steps: 2, in: .cMajor) }
      Measure { motif.inverted(around: .e4, in: .cMajor); motif.retrograde }
    }
  }

  static let rhythms = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { RhythmPattern("q. q. q").notes(.c4, .e4, .g4) }
      Measure { RhythmPattern("3(e e e) h").notes(.c4, .e4, .g4); Note(.c, octave: 5).quarter }
    }
  }

  static let copies = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Notes(.c, .e, .g, .e) }.copies(2)
      Phrase {
        Measure { Notes(.d, .f, .a, .f) }
        Measure { Note(.c).whole }
      }.copies(2)
    }
  }

  // MARK: - Sound

  static let band = Score {
    Key(.gMajor); TimeSignature(3, 4); Tempo(132)
    Accompaniment(.waltz, bass: .acousticBass, chords: .acousticGuitarNylon)
    BeatAccents(downbeat: 110, strong: 90, other: 70)
    Voice("Fiddle") {
      Measure { Note(.g).chordSymbol("G"); Note(.b); Note(.d, octave: 5) }
      Measure { Note(.c, octave: 5).chordSymbol("C"); Note(.e, octave: 5).half }
    }.instrument(.violin)
  }

  // MARK: - Harmony

  static let intervals = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Note(.c4); Note(.c4 + .majorThird); Note(.c4 + .perfectFifth); Note(.c5 - .minorSecond) }
    }
  }

  static let pitchSets = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Chord(cMajor).half; Chord(cMajor + .perfectFifth).half }
      Measure { Chord(cMajor.union(aMinor)).half; Chord(cMajor.intersection(aMinor)).half }
    }
  }

  static let inversions = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Chord(.c4, .major).quarter; Chord(.c4, .major).inv1; Chord(.c4, .major).inv2; Rest() }
      Measure { Chord(.c4, .major).chordSymbol("C").over(.e3).half; Chord(.g3, 7).chordSymbol("G7").over(.b2).half }
    }
  }

  static let progressionScore = Score {
    Key(.cMajor); TimeSignature(4, 4)
    Voice("Piano") {
      for (chord, symbol) in zip(progression.chords, progression.symbols) {
        Measure { chord.chordSymbol(symbol).whole }
      }
    }
  }

  static let chordMoves = Score {
    TimeSignature(4, 4)
    Voice {
      Measure { Chord(cMajor).half; Chord(cMajor.parallel!).half }
      Measure { Chord(cMajor.relative!).half; Chord(cMajor.leadingToneExchange!).half }
    }
  }

  static let violin = Score {
    TimeSignature(4, 4)
    Voice("Violin") {
      Measure { Notes(.g3, .b3, .d4, .g4) }
    }.instrument(.violin)
  }

  static let singer = Score {
    Voice("Soprano") { Measure { Notes(.c4, .e4, .g4, .c5) } }.playableRange(.c4 ... .a5)
  }

  static func violinRange() -> ClosedRange<Pitch>? {
    violin.range(of: "Violin")   // G3...G4
  }

  // MARK: - Migrating to 0.4

  static let migratedOctaves = Score {
    Voice("Left") {
      Measure { Note(.d).half; Note(.a).half }.octave(2)
      Phrase { Measure { Note(.d); Note(.f); Note(.a).half } }.octave(3).copies(2)
    }.octave(3).clef(.bass)
  }

  static let migratedArpeggios = Score {
    Voice {
      Measure { Chord(.c4, .major).arpeggio(.upAndDown, .eighth).staccato(); Chord(.a3, .m).arpeggio(.up, .eighth) }
    }
  }

  static let migratedPhrase = Score {
    Voice {
      Phrase { Measure { Note(.d).dottedHalf } }.transposed(by: -2).dynamic(.mp)
    }
  }

  static let groupDefaults = Score {
    Voice {
      Measure { MusicGroup { Note(.c).half; Note(.d); Note(.e) }.length(.quarter) }
      // 0.3: C, D and E are all quarters. 0.4: C stays a half; D and E are quarters.
      Measure { MusicGroup { Note(.c); Note(.b, octave: 3); Note(.d).half }.octave(5) }
      // 0.3: C5 B5 D5. 0.4: C5 B3 D5, because the B states its own octave.
      Measure { Notes(.b4, .c5, .d5).octave(5); Rest() }
      // 0.3: B5 C5 D5. 0.4: B5 C6 D6, because the run moves as one.
    }
  }

  static let all: [(String, Score)] = [
    ("cheatSheet", cheatSheet), ("pitches", pitches), ("shorthand", shorthand), ("lengths", lengths), ("restsAndChords", restsAndChords),
    ("groups", groups), ("lyrics", lyrics), ("header", header), ("grandStaff", grandStaff), ("choir", choir),
    ("overlay", overlay), ("layout", layout), ("fonts", fonts), ("fontNames", fontNames), ("repeats", repeats), ("navigation", navigation), ("marks", marks),
    ("spans", spans), ("helpers", helpers), ("rhythms", rhythms), ("copies", copies), ("band", band),
    ("intervals", intervals), ("pitchSets", pitchSets), ("inversions", inversions),
    ("progressionScore", progressionScore), ("chordMoves", chordMoves), ("violin", violin), ("singer", singer),
    ("migratedOctaves", migratedOctaves), ("migratedArpeggios", migratedArpeggios), ("migratedPhrase", migratedPhrase),
    ("groupDefaults", groupDefaults),
    ("fromData", fromData), ("upbeat", upbeat), ("cadences", cadences), ("twice", twice),
    ("fourBars", fourBars),
  ]
}

/// The playback example, as a view.
struct DocFontExample: View {
  let friendly = DocExamples.fontNames

  @State private var family: String?

  var body: some View {
    VStack {
      ScoreFontPicker("Font", selection: $family)
      ScoreView(score: friendly.font(family))
    }
  }
}

struct DocSignExample: View {
  var body: some View {
    VStack {
      Text("Count the \(music: .quarterNote), then rest: \(music: .quarterRest)")
      Label("Loud", music: .forte)
      Image(music: .trebleClef).font(.largeTitle).foregroundStyle(.blue)
      ForEach(MusicSign.allCases) { sign in Label(sign.localizedName, music: sign) }
    }
  }
}

struct DocPlayerExample: View {
  let tune: Score

  @State private var player = ScorePlayer()

  var body: some View {
    VStack {
      ScoreView(score: tune).highlighting(player)
      Button(player.isPlaying ? "Stop" : "Play") {
        if player.isPlaying { player.stop(); return }
        player.mutedVoices = ["Bass"]
        Task { try await player.play(tune, transpose: 2, loop: true, countIn: true) }
      }
    }
  }
}

/// The 0.4 playback settings example.
@MainActor func docMigratedPlayback(_ player: ScorePlayer, _ tune: Score) async throws {
  player.rate = 0.8
  player.mutedVoices = ["Bass"]
  try await player.play(tune, loop: true)
}

/// The 0.4 diagnostic code example.
func docMigratedDiagnostics(_ score: Score) -> [String] {
  let overfull = score.diagnostics.filter { $0.code == .measureLength }
  let codes = overfull.map(\.code.rawValue)
  return codes
}

/// The 0.4 rhythm and progression example.
func docMigratedRhythm() -> Score {
  let progression = Progression(romanNumerals: "ii7 V7 I", in: .cMajor)!
  return Score {
    Voice {
      Measure { RhythmPattern("q. q. q").notes(.c4, .e4, .g4) }
      Measure { progression.chords[0].whole }
    }
  }
}

#if os(iOS)
  /// The audio session example.
  func docSessionExample() throws {
    try AVAudioSession.sharedInstance().setCategory(.playback)
  }
#endif

/// The export example.
func docExportExample(_ tune: Score) throws -> (String, Data, Data?) {
  let svg = tune.toSVG()
  let midi = try tune.toMIDI()
  let pdf = tune.toPDF()
  return (svg, midi, pdf)
}

@Suite struct DocExamplesTests {
  /// The package's folder.
  static let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
  /// The documentation catalog.
  static let catalog = root.appendingPathComponent("Sources/MusicNotationUI/MusicNotationUI.docc")

  @Test(arguments: DocExamples.all.map(\.0))
  func scoreHasNoDiagnostics(_ name: String) throws {
    let score = try #require(DocExamples.all.first { $0.0 == name }?.1)
    #expect(score.diagnostics.isEmpty, "\(name): \(score.diagnostics)")
  }

  @Test(arguments: DocExamples.all.map(\.0))
  func scoreRenders(_ name: String) async throws {
    let score = try #require(DocExamples.all.first { $0.0 == name }?.1)
    let layout = try await ScoreLayout.make(abc: score.abc)
    #expect(!layout.rendering.notes.isEmpty, "\(name) drew no notes")
  }

  /// Each Swift block in an article must appear, line for line, in this file. Indentation doesn't count.
  @Test func articleExamplesComeFromThisFile() throws {
    let source = try String(contentsOfFile: #filePath, encoding: .utf8)
    let haystack = Self.lines(source).joined(separator: "\n")
    let articles = try FileManager.default.contentsOfDirectory(at: Self.catalog, includingPropertiesForKeys: nil)
      .filter { $0.pathExtension == "md" && Self.checked.contains($0.deletingPathExtension().lastPathComponent) }
    #expect(articles.count == Self.checked.count)
    for article in articles {
      let text = try String(contentsOf: article, encoding: .utf8)
      for block in Self.swiftBlocks(text) {
        let needle = Self.lines(block).joined(separator: "\n")
        #expect(haystack.contains(needle), "\(article.lastPathComponent): not in DocExamples.swift:\n\(block)")
      }
    }
  }

  /// The README's score and the view that shows it are ``ReadMe``'s, which `DocPictures.swift` draws.
  @Test func readmeExampleComesFromThisFile() throws {
    let readme = try String(contentsOf: Self.root.appendingPathComponent("README.md"), encoding: .utf8)
    let haystack = Self.lines(try String(contentsOfFile: #filePath, encoding: .utf8)).joined(separator: "\n")
    let blocks = Self.swiftBlocks(readme).prefix(2)
    #expect(blocks.count == 2 && blocks[blocks.startIndex].contains("let tune") && ReadMe.tune.diagnostics.isEmpty)
    for block in blocks {
      let needle = Self.lines(block).filter { !$0.hasPrefix("import ") }.joined(separator: "\n")
      #expect(haystack.contains(needle), "not in DocExamples.swift:\n\(block)")
    }
  }

  /// The articles whose examples this file holds.
  static let checked: Set = [
    "CheatSheet", "WritingNotes", "StavesAndLayout", "RepeatsAndNavigation", "MarksAndDynamics", "WritingHelpers",
    "PlayingAndExporting", "Harmony", "MigratingTo0.4", "ProgrammingMusic", "MusicSignsInText",
  ]

  static func lines(_ text: String) -> [String] {
    text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
  }

  static func swiftBlocks(_ markdown: String) -> [String] {
    var blocks: [String] = [], current: [Substring]?
    for line in markdown.split(separator: "\n", omittingEmptySubsequences: false) {
      if current == nil, line.hasPrefix("```swift") {
        current = []
      } else if current != nil, line.hasPrefix("```") {
        blocks.append(current!.joined(separator: "\n")); current = nil
      } else {
        current?.append(line)
      }
    }
    return blocks
  }
}

// MARK: - ProgrammingMusic.md

enum Role: CaseIterable { case melody, bass }
let arpeggio: [Pitch] = [.c4, .e4, .g4, .c5]
let fromData = Score {
  for role in Role.allCases {
    Voice {
      switch role {
      case .melody: Measure { for p in arpeggio { Note(p).quarter } }
      case .bass: Measure { Note(.c3).whole }
      }
    }
  }
}

let chosenMark = NoteMark.trill, isMarked = true, dotCount = 2
let letters: [NoteLetter] = [.d, .fs, .a]
let chosen = Score {
  Voice {
    Measure { Note(.c5).half.dots(dotCount).marked(chosenMark, isMarked); Note(.b4).eighth }
    Measure(letters).quarter
  }
}

let startsOnUpbeat = true
let pickup: Note? = startsOnUpbeat ? Note(.g4).quarter : nil
let upbeat = Score { Voice { Measure { pickup; Note(.c5).half; Rest(.quarter) } } }

struct Cadence: MeasureComponent, ComposedComponent {
  var into: Pitch = .c5
  @MeasureBuilder var body: some MeasureComponent {
    Note(.g4).half
    Note(into).half
  }
}
let cadences = Score { Voice { Measure { Cadence() }; Measure { Cadence(into: .e5) } } }

struct Twice: VoiceComponent, ComposedComponent {
  let content: [any MeasureComponent]
  init(@MeasureBuilder _ content: () -> [any MeasureComponent]) { self.content = content() }
  @VoiceBuilder var body: some VoiceComponent {
    Measure { content }
    Measure { content }
  }
}
let twice = Score { Voice { Twice { Note(.c4).half; Note(.g4).half } } }

func repeated(_ n: Int, @MeasureBuilder _ content: () -> [any MeasureComponent]) -> [Measure] {
  let bar = Measure(content)
  return Array(repeating: bar, count: n)
}
let fourBars = Score { Voice { repeated(4) { Note(.c4).half; Note(.e4).half } } }

struct Exercise: View {
  @State private var semitones = 0
  var body: some View {
    VStack {
      ScoreView { Voice { Measure { Cadence() } }.transposed(by: semitones) }
      Stepper("Transpose: \(semitones)", value: $semitones, in: -12 ... 12)
    }
  }
}
