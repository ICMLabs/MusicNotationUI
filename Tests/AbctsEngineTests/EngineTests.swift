// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AudioToolbox
import CryptoKit
import Foundation
import Testing
@testable import AbctsEngine

/// The five test tunes (written for this repo) and the sounding notes abcts plays for each,
/// repeats, endings, D.C. and the chord track included.
let tunes: [(name: String, soundingNotes: Int)] = [
  ("simple-reel", 114), ("two-voices", 18), ("lyrics-chords", 46), ("repeats-endings", 58), ("decorations", 29),
]

func fixture(_ name: String, _ ext: String) throws -> String {
  let url = try #require(Bundle.module.url(forResource: "Fixtures/\(name)", withExtension: ext))
  return try String(contentsOf: url, encoding: .utf8)
}

/// Every note-on in a Standard MIDI File, per track, with its key, read back through MusicSequence.
func midiNotes(_ data: Data) throws -> [[UInt8]] {
  var sequence: MusicSequence?
  #expect(NewMusicSequence(&sequence) == noErr)
  let seq = try #require(sequence)
  defer { DisposeMusicSequence(seq) }
  #expect(MusicSequenceFileLoadData(seq, data as CFData, .midiType, []) == noErr)
  var count: UInt32 = 0
  MusicSequenceGetTrackCount(seq, &count)
  var tracks: [[UInt8]] = []
  for t in 0..<count {
    var track: MusicTrack?
    MusicSequenceGetIndTrack(seq, t, &track)
    var iterator: MusicEventIterator?
    NewMusicEventIterator(try #require(track), &iterator)
    let it = try #require(iterator)
    defer { DisposeMusicEventIterator(it) }
    var keys: [UInt8] = []
    var has: DarwinBoolean = false
    MusicEventIteratorHasCurrentEvent(it, &has)
    while has.boolValue {
      var time: MusicTimeStamp = 0, type: MusicEventType = 0, size: UInt32 = 0
      var raw: UnsafeRawPointer?
      MusicEventIteratorGetEventInfo(it, &time, &type, &raw, &size)
      if type == kMusicEventType_MIDINoteMessage, let raw {
        keys.append(raw.load(as: MIDINoteMessage.self).note)
      }
      MusicEventIteratorNextEvent(it)
      MusicEventIteratorHasCurrentEvent(it, &has)
    }
    tracks.append(keys)
  }
  return tracks
}

@Suite struct EngineTests {
  let engine = Engine()

  @Test(arguments: tunes.map(\.name))
  func svgMatchesNodeGolden(name: String) async throws {
    let svg = try engine.svg(abc: try fixture(name, "abc"))
    let golden = try fixture("\(name).abcjs-strict", "svg")
    // The goldens are the bundle run under Node, and each is byte-identical to real abcjs 6.7.3's `dump-svg.js`
    // output at `{staffwidth: 670}` (checked 2026-12-14).
    #expect(svg == golden, "JavaScriptCore and Node differ for \(name)")
    // Strict inlines every glyph as a path: no <defs>/<use> to resolve.
    #expect(!svg.contains("<use"))
  }

  @Test(arguments: tunes)
  func midiLoadsWithExpectedNotes(tune: (name: String, soundingNotes: Int)) async throws {
    let abc = try fixture(tune.name, "abc")
    let data = try engine.midi(abc: abc)
    #expect(data.prefix(4) == Data("MThd".utf8))
    let notes = try midiNotes(data).reduce(0) { $0 + $1.count }
    #expect(notes == tune.soundingNotes)
    #expect(try engine.events(abc: abc).count == tune.soundingNotes)
  }

  @Test(arguments: tunes.map(\.name))
  func noteMapIsSane(name: String) async throws {
    let rendering = try engine.render(abc: try fixture(name, "abc"))
    let drawn = rendering.notes.filter { !$0.rest }
    #expect(!drawn.isEmpty)
    #expect(rendering.warnings.isEmpty)
    let page = try #require(Self.viewBox(rendering.svg))
    for note in rendering.notes {
      #expect(page.contains(CGPoint(x: note.x, y: note.y)), "\(note) outside \(page)")
      #expect(note.w > 0 && note.h > 0)
      #expect(note.system >= 0 && note.system < rendering.systems.count)
      #expect(note.startChar >= 0 && note.endChar > note.startChar)
      #expect(!note.ms.isEmpty && note.ms.allSatisfy { $0 >= 0 })
      #expect(note.durationMs > 0)
    }
    // Within one voice of one system, notes run left to right and forward in time.
    let byVoice = Dictionary(grouping: drawn) { [$0.system, $0.staff, $0.voice] }
    for (_, voice) in byVoice {
      #expect(voice.map(\.x) == voice.map(\.x).sorted())
      let firsts = voice.compactMap(\.ms.first)
      #expect(firsts == firsts.sorted())
    }
  }

  @Test func repeatedNotesCarryEveryOnset() async throws {
    let notes = try engine.noteMap(abc: try fixture("simple-reel", "abc"))
    // The whole reel sits inside |: :|, so the first note sounds at 0 and again 16 s later (8 bars at 120).
    #expect(notes.first?.ms == [0, 16_000])
    #expect(notes.allSatisfy { $0.ms.count == 2 })
  }

  @Test func transposeMovesDrawingAndSound() async throws {
    let abc = try fixture("two-voices", "abc")
    let up = EngineOptions(transpose: 2)
    let plainEvents = try engine.events(abc: abc), upEvents = try engine.events(abc: abc, options: up)
    #expect(upEvents.map(\.pitch) == plainEvents.map { $0.pitch + 2 })
    let plainMIDI = try midiNotes(try engine.midi(abc: abc))
    let upMIDI = try midiNotes(try engine.midi(abc: abc, options: up))
    #expect(upMIDI == plainMIDI.map { $0.map { $0 + 2 } })
    // Drawing: G major becomes A major (three sharps instead of one) and the notes move up a step.
    let plain = try engine.render(abc: abc), moved = try engine.render(abc: abc, options: up)
    #expect(plain.svg != moved.svg)
    #expect(moved.svg.components(separatedBy: "accidentals.sharp").count > plain.svg.components(separatedBy: "accidentals.sharp").count
      || moved.svg.count > plain.svg.count)
    #expect(zip(plain.notes, moved.notes).allSatisfy { $0.ms == $1.ms })
  }

  @Test func emptyInputDrawsNothing() async throws {
    let rendering = try engine.render(abc: "")
    #expect(rendering.notes.isEmpty && rendering.systems.isEmpty)
  }

  @Test func percentDecoding() {
    #expect(Engine.percentDecoded("MThd%00%01%e0x") == Data([77, 84, 104, 100, 0, 1, 0xE0, 120]))
  }

  @Test func timings() async throws {
    var startups: [Double] = []
    for _ in 0..<3 { startups.append(Engine().startupMs) }
    let reel = try fixture("simple-reel", "abc"), two = try fixture("two-voices", "abc")
    func time(_ abc: String) async throws -> (first: Double, warm: Double) {
      let fresh = Engine()
      var runs: [Double] = []
      for _ in 0..<6 {
        let t = ContinuousClock.now
        _ = try fresh.render(abc: abc)
        runs.append(Double((ContinuousClock.now - t).components.attoseconds) / 1e15)
      }
      return (runs[0], runs.dropFirst().min()!)
    }
    let r = try await time(reel), m = try await time(two)
    let t = ContinuousClock.now
    _ = try engine.midi(abc: reel)
    let midiMs = Double((ContinuousClock.now - t).components.attoseconds) / 1e15
    print(String(format: "TIMING startup %@ ms | reel render first %.1f warm %.1f | two-voices first %.1f warm %.1f | reel midi %.1f ms",
                 startups.map { String(format: "%.1f", $0) }.joined(separator: "/"), r.first, r.warm, m.first, m.warm, midiMs))
  }

  /// The page abcjs's `<svg width height>` declares; it writes no `viewBox`.
  static func viewBox(_ svg: String) -> CGRect? {
    guard let w = svg.firstMatch(of: /<svg[^>]* width="([^"]+)"/).flatMap({ Double($0.1) }),
          let h = svg.firstMatch(of: /<svg[^>]* height="([^"]+)"/).flatMap({ Double($0.1) }) else { return nil }
    return CGRect(x: 0, y: 0, width: w, height: h)
  }

  /// The bundle is the one `ENGINE-VERSION.txt` names, with its notices beside it. After Scripts/build-engine.sh, set the new digest.
  @Test func theBundleIsTheOneItsVersionNames() throws {
    let data = try Data(contentsOf: #require(Engine.resource("abcts.min.js")))
    #expect(SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined() == "f983c55a5c901ffb8f6c5e51bb02d1260cfe79c67a1a9c9a2fb87e9d1fdb6ee2")
    #expect(try String(contentsOf: #require(Engine.resource("ENGINE-VERSION.txt")), encoding: .utf8).contains("b25b9d415a07d1f431ce299a5ab9cda9cc7289fb"))
    #expect(try String(contentsOf: #require(Engine.resource("NOTICE.txt")), encoding: .utf8).contains("abcjs"))
  }
}
