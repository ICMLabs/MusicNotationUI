// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import Foundation
import ImageIO
import SwiftUI
import AbctsEngine
@testable import MusicNotationUI
import Testing

/// Where the fixture goldens live in the source tree (written with `MNUI_RECORD=1`).
private let goldens = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Goldens")

@Suite struct DSLFixtureTests {
  static let names = DSLFixtures.all.map(\.name)

  static func score(_ name: String) -> Score { DSLFixtures.all.first { $0.name == name }!.score }

  /// The written ABC is pinned per fixture, so a writer change shows up as a diff to review.
  @Test(arguments: names) func writtenABC(_ name: String) throws {
    let abc = Self.score(name).abc
    let url = goldens.appendingPathComponent("\(name).abc")
    if ProcessInfo.processInfo.environment["MNUI_RECORD"] == "1" {
      try FileManager.default.createDirectory(at: goldens, withIntermediateDirectories: true)
      try abc.write(to: url, atomically: true, encoding: .utf8)
    }
    #expect(abc == (try String(contentsOf: url, encoding: .utf8)))
  }

  /// Every fixture draws without an engine warning and without a DSL diagnostic.
  @Test(arguments: names) func renders(_ name: String) throws {
    let score = Self.score(name)
    // The dotted bar line in "barlines" is drawn plain.
    #expect(score.diagnostics.map(\.code.rawValue) == (name == "barlines" ? ["dotted-barline"] : []), "\(score.diagnostics)")
    let rendering = try Engine.shared.render(abc: score.abc)
    #expect(rendering.warnings.isEmpty, "\(rendering.warnings)")
    #expect(rendering.svg.hasPrefix("<svg") && rendering.svg.count > 2_000)
    #expect(!rendering.notes.isEmpty)
    #expect(score.toSVG() == ScoreDrawing.xmlSafe(rendering.svg))
    #expect(ScoreDrawing(svg: rendering.svg).ignored.isEmpty)
  }

  /// What a fixture draws and plays, counted: systems, note boxes, SVG elements by abcjs `data-name`, `<text>`
  /// elements (titles, chord symbols, lyrics, annotations), `<path>` elements (all ink) and MIDI notes.
  static func counts(_ score: Score) throws -> [String: Int] {
    let rendering = try Engine.shared.render(abc: score.abc)
    func count(_ s: String) -> Int { rendering.svg.components(separatedBy: s).count - 1 }
    var counts = ["systems": rendering.systems.count, "noteBoxes": rendering.notes.count,
                  "midiNotes": MIDINote.read(try score.toMIDI()).count,
                  "text": count("<text"), "paths": count("<path"),
                  "decoration": count("data-name=\"scripts.") + count("data-name=\"dynamics\"")]
    for kind in ["bar", "slur", "tie", "rest", "note"] { counts[kind] = count("data-name=\"\(kind)\"") }
    return counts
  }

  /// Element counts the fixture exists to show; the full count set is pinned in Goldens/counts.json.
  static let expected: [String: [String: Int]] = [
    "spans": ["slur": 2, "tie": 1],
    "two-voices": ["systems": 1],
    "lyrics": ["systems": 2],
    "repeat": ["midiNotes": 26],
    "navigation": ["midiNotes": 11],
  ]

  /// Counts pinned per fixture (record with `MNUI_RECORD=1`), plus the hand-written ones in `expected`.
  @Test func elementCounts() throws {
    var all: [String: [String: Int]] = [:]
    for name in Self.names { all[name] = try Self.counts(Self.score(name)) }
    let url = goldens.appendingPathComponent("counts.json")
    if ProcessInfo.processInfo.environment["MNUI_RECORD"] == "1" {
      let encoder = JSONEncoder()
      encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
      try encoder.encode(all).write(to: url)
    }
    let pinned = try JSONDecoder().decode([String: [String: Int]].self, from: Data(contentsOf: url))
    for name in Self.names {
      #expect(all[name] == pinned[name], "\(name): \(all[name]!) vs pinned \(pinned[name] ?? [:])")
      for (key, value) in Self.expected[name] ?? [:] { #expect(all[name]?[key] == value, "\(name).\(key)") }
    }
    // Features that must show up: chord symbols, lyrics and words add text; marks and dynamics add ink, so those
    // fixtures carry more paths per note.
    for name in ["symbols", "lyrics", "words", "navigation"] { #expect(all[name]!["text"]! > all["scale"]!["text"]!, "\(name)") }
    func perNote(_ name: String) -> Double { Double(all[name]!["paths"]!) / Double(all[name]!["noteBoxes"]!) }
    #expect(perNote("decorations") > perNote("scale"))
    #expect(perNote("dynamics") > perNote("scale"))
  }

  /// The MIDI file holds exactly the notes the engine says sound.
  @Test(arguments: names) func plays(_ name: String) throws {
    let score = Self.score(name)
    let notes = MIDINote.read(try score.toMIDI())
    #expect(!notes.isEmpty)
    #expect(notes.count == (try Engine.shared.events(abc: score.abc)).count)
  }
}

/// Review pictures: `MNUI_PNG_DIR=/some/dir swift test --filter fixturePictures` writes one PNG per fixture.
@Suite struct DSLPictures {
  @MainActor @Test func fixturePictures() throws {
    guard let dir = ProcessInfo.processInfo.environment["MNUI_PNG_DIR"] else { return }
    for (name, score) in DSLFixtures.all {
      let drawing = ScoreDrawing(svg: score.toSVG())
      let view = ScoreTiles(drawing: drawing, lazy: false)
        .frame(width: drawing.viewBox.width).padding(10).background(.white).foregroundStyle(.black)
      let renderer = ImageRenderer(content: view)
      renderer.scale = 2
      let image = try #require(renderer.cgImage)
      let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png") as CFURL
      let dest = try #require(CGImageDestinationCreateWithURL(url, "public.png" as CFString, 1, nil))
      CGImageDestinationAddImage(dest, image, nil)
      #expect(CGImageDestinationFinalize(dest))
    }
  }
}

/// Sound-only options (playback transpose) and the M3 player and helper behavior.
@Suite struct SoundOptionTests {
  static func notes(_ abc: String, _ options: EngineOptions = EngineOptions()) throws -> [MIDINote] {
    MIDINote.read(try Engine.shared.midi(abc: abc, options: options))
  }

  static let tune = "X:1\nM:4/4\nL:1/4\nQ:1/4=120\nK:C\nV:1\nC E G c|\nV:2 clef=perc\n%%MIDI channel 10\nF F F F|\n"

  @Test func soundTransposeMovesPitchedNotesOnly() throws {
    let plain = try Self.notes(Self.tune), up = try Self.notes(Self.tune, EngineOptions(soundTranspose: 3))
    #expect(plain.count == up.count)
    func order(_ n: [MIDINote]) -> [MIDINote] { n.sorted { ($0.track, $0.beat) < ($1.track, $1.beat) } }
    for (a, b) in zip(order(plain), order(up)) {
      #expect(b.key == (a.channel == 9 ? a.key : a.key + 3), "\(a) -> \(b)")
      #expect(abs(a.seconds - b.seconds) < 0.001)
    }
    #expect(plain.contains { $0.channel == 9 })
    // The drawing doesn't move.
    let drawn = try Engine.shared.render(abc: Self.tune).svg
    #expect(try Engine.shared.render(abc: Self.tune, options: EngineOptions(soundTranspose: 3)).svg == drawn)
  }

  /// abcjs, like abcts: a non-percussion voice on the drum channel moves with the sound transpose; only a
  /// `clef=perc` staff is exempt (`abc_midi_sequencer.js:171-173`). The DSL can't write such a voice.
  @Test func drumChannelWithoutPercussionClefTransposes() throws {
    let abc = "X:1\nM:4/4\nL:1/4\nQ:1/4=120\nK:C\nV:1\nc d e f|\nV:2\n%%MIDI channel 10\nC D E F|\n"
    let drums = try Self.notes(abc, EngineOptions(soundTranspose: 2)).filter { $0.channel == 9 }
    #expect(drums.map(\.key).sorted() == [62, 64, 66, 67])
  }

  @Test func silentVoicesAreDropped() throws {
    let all = try Self.notes(Self.tune), first = try Self.notes(Self.tune, EngineOptions(silentVoices: ["2"]))
    #expect(first.count == all.count - 4)
    #expect(first.allSatisfy { $0.channel != 9 })
  }

  /// Muting goes by `V:` id through abcts's own track order: `%%score` reorders the tracks and an overlay adds
  /// one after its staff's voices, and neither may silence the wrong voice.
  @Test func silentVoicesFollowScoreOrderAndOverlays() throws {
    let abc = "X:1\nM:4/4\nL:1/4\nQ:1/4=120\n%%score B (A C)\nV:A\nV:B clef=bass\nV:C\nK:C\n"
      + "[V:A] c d e f & A B c d|\n[V:B] C, D, E, F,|\n[V:C] G A B c|\n"
    let keys = { (silent: [String]) in try Self.notes(abc, EngineOptions(silentVoices: silent)).map(\.key).sorted() }
    #expect(try keys(["B"]) == [67, 69, 69, 71, 71, 72, 72, 72, 74, 74, 76, 77])
    #expect(try keys(["A"]) == [48, 50, 52, 53, 67, 69, 71, 72])
    #expect(try keys(["C"]) == [48, 50, 52, 53, 69, 71, 72, 72, 74, 74, 76, 77])
  }

  @Test func countInClicksABarAheadAndDoesNotTranspose() throws {
    let abc = "X:1\nM:3/4\nL:1/4\nQ:1/4=120\nK:C\nC D E|\n"
    let notes = try Self.notes(abc, EngineOptions(soundTranspose: 2, countIn: true))
    let clicks = notes.filter { $0.channel == 9 }
    #expect(clicks.count == 3 && clicks.allSatisfy { $0.key == 37 })
    #expect(notes.filter { $0.channel != 9 }.map(\.key) == [62, 64, 66])
    #expect(abs(try Engine.shared.leadInMs(abc: abc, options: EngineOptions(countIn: true)) - 1500) < 1)
  }

  /// abcjs writes every track's program change on channel 0 (`"%00%C0"`, `abc_midi_renderer.js:85-88`), so the
  /// second voice's program lands on the first voice's channel. The open edition plays abcjs's file unchanged;
  /// documented in Docs/KNOWN-ABCJS-ISSUES.md.
  @Test func programChangesAreOnChannelZeroAsInAbcjs() throws {
    let data = [UInt8](try DSLFixtures.instruments.toMIDI())
    var programs: [(channel: UInt8, program: UInt8)] = []
    for i in 0..<(data.count - 1) where data[i] & 0xF0 == 0xC0 && data[i + 1] < 0x80 && i > 0 && data[i - 1] == 0 {
      programs.append((data[i] & 0x0F, data[i + 1]))
    }
    #expect(programs.contains { $0.program == 73 } && programs.contains { $0.program == 42 })
    #expect(programs.allSatisfy { $0.channel == 0 })
  }

  @Test func loopTimeFolds() {
    #expect(ScorePlayer.musicTime(0.5, leadIn: 1, loop: nil) == -0.5)
    #expect(ScorePlayer.musicTime(5.5, leadIn: 1, loop: 2) == 0.5)
  }

  @Test func helpersLowerToNotes() {
    #expect(Scale(.c4, .major).pitches.map(\.midiNoteNumber) == [60, 62, 64, 65, 67, 69, 71, 72])
    #expect(Scale(.a3, .blues).pitches.map(\.midiNoteNumber) == [57, 60, 62, 63, 64, 67, 69])
    #expect(Chord(.g3, 7).pitches.map(\.midiNoteNumber) == [55, 59, 62, 65])
    for (kind, midi) in [(5, [48, 55]), (6, [48, 52, 55, 57]), (9, [48, 52, 55, 58, 62]), (11, [48, 55, 58, 62, 65]), (13, [48, 52, 55, 58, 62, 69]), (69, [48, 52, 55, 57, 62])] as [(ChordQuality, [Int])] {
      #expect(Chord(.c3, kind).pitches.map(\.midiNoteNumber) == midi)
    }
    #expect(Note(.c, octave: 4).transposed(by: 6).pitch() == Pitch(step: .f, accidental: .sharp, octave: 0))
    let bad = RhythmPattern("q x 3(e e")
    #expect(bad.problems.count == 2)
    #expect(RhythmPattern("q- q e e").hits == 3)
    let key: Key = "F#m"
    #expect(key.value.fifths == 3)
  }
}

@Suite struct MeasureDurationTests {
  /// The measure numbers warned about in a 4/4 voice of `measures`.
  static func warned(@VoiceBuilder _ measures: () -> [any VoiceComponent]) -> [Int] {
    let score = Score { TimeSignature(4, 4); Voice("1", measures) }
    return score.diagnostics.filter { $0.code == DSLDiagnostic.Code.measureLength }.compactMap(\.measure)
  }

  @Test func shortFirstAndLastBarsArePickups() {
    #expect(Self.warned {
      Measure { Note(.c) }
      Measure { Note(.c).whole }
      Measure { Note(.c).dottedHalf }
    }.isEmpty)
  }

  @Test func overFullFirstAndLastBarsWarn() {
    #expect(Self.warned {
      Measure { Note(.c).whole; Note(.d) }
      Measure { Note(.c).whole }
      Measure { Note(.c).dottedHalf; Rest() }
    } == [1, 3])
  }

  @Test func middleBarsWarnEitherWay() {
    #expect(Self.warned {
      Measure { Note(.c).whole }
      Measure { Note(.c).half }
      Measure { Note(.c).whole; Note(.d) }
      Measure { Note(.c).whole }
    } == [2, 3])
  }
}

/// 0.4: `.length(_:)` and `.octave(_:)` on a group or phrase reach only the notes that state none.
@Suite struct GroupDefaultsTests {
  /// The notes line of a one-voice, one-measure score.
  private func body(_ measure: Measure) -> String {
    let abc = Score { DefaultNoteLength(.quarter); Voice("1") { measure } }.abc
    return abc.split(separator: "\n").last { !$0.hasPrefix("%") && $0.contains("|") }.map(String.init) ?? abc
  }

  @Test func groupLengthKeepsStatedLengths() {
    let grouped = body(Measure { MusicGroup { Note(.c).half; Note(.d); Note(.e) }.length(.eighth) })
    let written = body(Measure { Note(.c).half; Note(.d).eighth; Note(.e).eighth })
    #expect(grouped == written)
  }

  @Test func groupOctaveKeepsStatedOctaves() {
    let grouped = body(Measure { MusicGroup { Note(.c); Note(.d, octave: 3); Note(.e) }.octave(5) })
    let written = body(Measure { Note(.c, octave: 5); Note(.d, octave: 3); Note(.e, octave: 5) })
    #expect(grouped == written)
  }

  @Test func groupLengthKeepsANotesRunsLength() {
    let grouped = body(Measure { MusicGroup { Notes(.c, .d).half; Note(.e) }.length(.quarter) })
    #expect(grouped == body(Measure { Note(.c).half; Note(.d).half; Note(.e).quarter }))
  }

  @Test func phraseKeepsStatedLengthsAndOctaves() {
    let phrase = Score {
      Voice("1") {
        Phrase {
          Measure { Note(.c).half; Note(.d); Note(.e, octave: 4) }
          Measure { Note(.f); Note(.g); Note(.a).half }.octave(3)
        }.length(.quarter).octave(5)
      }
    }.abc
    let written = Score {
      Voice("1") {
        Measure { Note(.c, octave: 5).half; Note(.d, octave: 5).quarter; Note(.e, octave: 4).quarter }
        Measure { Note(.f, octave: 3).quarter; Note(.g, octave: 3).quarter; Note(.a, octave: 3).half }
      }
    }.abc
    #expect(phrase == written)
  }

  @Test func notesOctaveMovesTheRun() {
    #expect(Notes(.b4, .c5, .d5).octave(5).pitches == [.b5, .c6, .d6])
    #expect(Notes(.g, .a, .b).octave(5).pitches == [.g5, .a5, .b5])
  }

  @Test func arpeggioIsANotesRun() {
    let run = Chord([.c4, .e4, .g4]).arpeggio(.upAndDown, .eighth)
    #expect(run.pitches == [.c4, .e4, .g4, .e4, .c4])
    #expect(body(Measure { run.staccato() }) == body(Measure { Notes(.c4, .e4, .g4, .e4, .c4).eighth.staccato() }))
  }
}
