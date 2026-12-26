// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AbctsEngine
import Foundation
@testable import MusicNotationUI
import MusicTheoryCore
import Testing

/// The notes heard, in the order they start: what the engine plays for a score.
private func heard(_ components: any ScoreComponent...) throws -> [Int] {
  try Engine.shared.events(abc: Score(components: components).abc).sorted { ($0.start, $0.pitch) < ($1.start, $1.pitch) }.map(\.pitch)
}

private func heard(_ key: KeySignature = .cMajor, @MeasureBuilder _ notes: () -> [any MeasureComponent]) throws -> [Int] {
  try heard(TimeSignature(4, 4), Key(key), Voice { Measure(notes) })
}

/// Notes a helper works out sound as worked out, whatever accidentals came before them in the bar.
@Suite struct ComputedNoteTests {
  @Test func transposedNotesIgnoreTheAccidentalsBeforeThem() throws {
    let voice = Voice { Measure { Note(.e4); Note(.e4.flat); Note(.e4); Note(.f4) } }
    #expect(try heard(voice) == [64, 63, 63, 65])
    #expect(try heard(voice.transposed(by: 2)) == [66, 65, 65, 67])
    #expect(try heard { MusicGroup { Note(.c4); Note(.d4) }.transposed(by: 1); Note(.c4); Note(.d4) } == [61, 63, 60, 62])
  }

  /// Moving music by n moves every note heard by n: in a key, after an accidental, through chords, grace notes,
  /// tuplets, layers and a second move.
  @Test(arguments: [KeySignature.cMajor, .gMajor, .dMajor, .bFlatMajor, .cMinor, .modal(.d, .dorian)])
  func everyNoteMovesByTheSame(key: KeySignature) throws {
    let bars: [Measure] = [
      Measure { Note(.f4); Note(.c4); Note(.b4); Note(.e4) },
      Measure { Note(.f4.sharp); Note(.f4); Note(.f4.natural); Note(.f4) },
      Measure { Chord([.c4, .e4.flat, .g4]); Chord([.c4, .e4, .g4]); Chord([.e4.natural, .b4]); Chord([.e4, .b4]) },
      Measure { Tuplet(3, inTimeOf: 2) { Note(.b4.flat).quarter; Note(.b4).quarter; Note(.a4).quarter }; Note(.b4).half },
      Measure { Slur { Note(.f5.sharp); Note(.f4) }; Barline(.double); Note(.f5); Note(.f4) },
      Measure { Overlay { Layer { Note(.f4.sharp).half; Note(.f4).half }; Layer { Note(.f4).half; Note(.c4).half } } },
    ]
    for (i, bar) in bars.enumerated() {
      let plain = try heard(Key(key), Voice { bar })
      for n in -12...12 {
        #expect(try heard(Key(key), Voice { bar }.transposed(by: n)) == plain.map { $0 + n }, "bar \(i + 1) by \(n)")
      }
      #expect(try heard(Key(key), Voice { bar }.transposed(by: 3).transposed(by: 4)) == plain.map { $0 + 7 }, "bar \(i + 1)")
    }
  }

  @Test func aGraceNotesAccidentalDoesNotReachATransposedMainNote() throws {
    let bar = Measure { Grace(main: Note(.e4).half) { Note(.d4.sharp).eighth }; Note(.d4.natural); Note(.d4) }
    #expect(try heard(Voice { bar }.transposed(by: 2)) == (try heard(Voice { bar })).map { $0 + 2 })
    // D♯ up a tone is E♯ (F), and the plain E after it stays E.
    #expect(try heard { Grace(main: Note(.e4).whole) { Note(.d4.sharp).transposed(by: 1).eighth } }.last == 64)
  }

  @Test func aKeyChangeMovesTheNotesThatFollowIt() throws {
    let voice = Voice {
      Measure { Note(.f4).whole }
      Key(.gMajor)
      Measure { Note(.f4).whole }
      Clef(.bass)
      Measure { Note(.f4).whole }
    }
    #expect(try heard(Key(.cMajor), voice) == [65, 66, 66])
    #expect(try heard(Key(.cMajor), voice.transposed(by: 2)) == [67, 68, 68])
  }

  @Test(arguments: ScaleKind.allCases) func scalesSoundTheirOwnPitches(kind: ScaleKind) throws {
    for key in [KeySignature.cMajor, .gMajor, .eFlatMajor] {
      for tonic in [Pitch.c4, .f4, .a3, .b3, .d4.flat, .f4.sharp, .a4.flat] {
        for direction in [Direction.up, .upAndDown] {
          let scale = Scale(kind, tonic: tonic).direction(direction)
          #expect(try heard(key) { scale.sixteenth } == scale.pitches.map(\.midiNoteNumber), "\(tonic) in \(key)")
          #expect(try heard(key) { scale.sixteenth.transposed(by: 3) } == scale.pitches.map { $0.midiNoteNumber + 3 })
        }
      }
    }
    #expect(try heard { Scale(.chromatic, tonic: .c4).first(8).eighth } == [60, 61, 62, 63, 64, 65, 66, 67])
  }

  @Test func chordsByNameAndProgressionsSoundTheirOwnPitches() throws {
    #expect(try heard { Chord(.major, root: .d4).half; Chord(.minor, root: .d4).half } == [62, 66, 69, 62, 65, 69])
    #expect(try heard { Chord(.major, root: .d, octave: 4).half; Chord(.minor, root: .d, octave: 4).half } == [62, 66, 69, 62, 65, 69])
    let progression = try #require(Progression(romanNumerals: "V/V IV", in: .cMajor))
    #expect(try heard { for chord in progression.chords { chord.half } } == [62, 66, 69, 65, 69, 72])
    let motif = Notes(.d4).transposed(steps: 2, in: .cMajor)
    #expect(try heard { Note(.f4.sharp); motif } == [66, 65])
  }

  /// A note written by hand keeps ABC's rule: an accidental lasts to the end of its bar.
  @Test func aHandWrittenAccidentalStillCarries() throws {
    let score = Score { Voice { Measure { Note(.f4.sharp); Note(.f4); Note(.f4.natural); Note(.f4) } } }
    #expect(score.abc.contains("^F2 F2 =F2 F2"))
    #expect(try heard { Scale(.major, tonic: .d4).first(3); Note(.f4) } == [62, 64, 66, 66])
  }
}

/// An app's own text reaches the drawing whole, and never changes the music.
@Suite struct TextTests {
  static let texts = [
    "50% slower", "100%", "%", "%%MIDI program 40", "a\nb", "A\nK:Dm", "a\r\nb", "a\u{2028}CDEF|", "The \"Blue\" Danube", "\"",
    "\u{1}C", "a\u{0}b", "a\u{FFFF}b", "a \" width=\"5\" b", "a < b & c > d", "100\\% done", "back\\", "\\", "]", "|",
  ]

  static func score(_ text: String, in place: String) -> Score {
    let bars = [Measure { Note(.c4); Note(.d4); Note(.e4); Note(.f4) }, Measure { Note(.g4); Note(.a4); Note(.b4); Note(.c5) }]
    func voice(_ id: String = "1", _ first: any VoiceComponent...) -> Voice { Voice(id) { first; bars } }
    func bar(_ note: Note) -> Voice { Voice { Measure { note; Note(.d4); Note(.e4); Note(.f4) }; bars[1] } }
    return switch place {
    case "title": Score { Title(text); voice() }
    case "subtitle": Score { Title("T"); Subtitle(text); voice() }
    case "composer": Score { Composer(text); voice() }
    case "origin": Score { Origin(text); voice() }
    case "rhythm": Score { Rhythm(text); voice() }
    case "Words": Score { Voice { Measure { Words(text); bars[0].components }; bars[1] } }
    case "words": Score { bar(Note(.c4).words(text)) }
    case "chord symbol": Score { Accompaniment.off; bar(Note(.c4).chordSymbol(text)) }
    case "lyric": Score { bar(Note(.c4).lyric(text)) }
    case "Lyrics": Score { voice("1", Lyrics(text)) }
    case "Verses": Score { voice("1", Verses(text)) }
    case "TextBlock": Score { TextBlock(text); voice() }
    default: Score { voice(text); Voice("other") { Measure { Rest().whole }; Measure { Rest().whole } } }
    }
  }

  @Test(arguments: ["title", "subtitle", "composer", "origin", "rhythm", "Words", "words", "chord symbol", "lyric", "Lyrics",
                    "Verses", "TextBlock", "voice"])
  func textNeverChangesTheMusic(place: String) throws {
    for text in Self.texts {
      let score = Self.score(text, in: place)
      let notes = try Engine.shared.events(abc: score.abc).sorted { $0.start < $1.start }.map(\.pitch)
      #expect(notes == [60, 62, 64, 65, 67, 69, 71, 72], "\(text.debugDescription): \(score.abc)")
      let drawing = ScoreDrawing(svg: score.toSVG())
      #expect(drawing.ignored.isEmpty && drawing.itemCount > 20, "\(text.debugDescription): \(drawing.ignored)")
      #expect(score.toPDF() != nil)
    }
  }

  /// The exported SVG is XML that says the title as given; without a quote in it, it is the engine's, byte for byte.
  @Test func theSVGNamesTheTitle() throws {
    final class Label: NSObject, XMLParserDelegate {
      var label: String?
      func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
                  attributes: [String: String]) { label = label ?? attributes["aria-label"] }
    }
    for title in ["The \"Blue\" Danube", "a \" width=\"5\" b", "Plain"] {
      let score = Self.score(title, in: "title"), reader = Label()
      let parser = XMLParser(data: Data(score.toSVG().utf8))
      parser.delegate = reader
      #expect(parser.parse() && reader.label == "Sheet Music for \"\(title)\"", "\(reader.label ?? "")")
    }
    let plain = Self.score("Plain", in: "title")
    #expect(plain.toSVG() == (try Engine.shared.svg(abc: plain.abc)))
    #expect(ScoreView.accessibilityLabel(abc: Self.score("100% Swing", in: "title").abc) == "Sheet music: 100% Swing")
  }
}
