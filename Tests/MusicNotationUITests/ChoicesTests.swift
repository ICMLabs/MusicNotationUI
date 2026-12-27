// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// A choice made with a value writes the music its fixed name writes.
@testable import MusicNotationUI
import Testing

@Suite struct ChoicesTests {
  private func bar(@MeasureBuilder _ music: () -> [any MeasureComponent]) -> String {
    let made = music()
    return Score { Voice("1") { Measure { made } } }.abc
  }

  @Test func marks() {
    let methods: [String: (Note, Bool) -> Note] = [
      "staccato": { $0.staccato($1) }, "accent": { $0.accent($1) }, "tenuto": { $0.tenuto($1) }, "marcato": { $0.marcato($1) },
      "fermata": { $0.fermata($1) }, "breathMark": { $0.breathMark($1) }, "trill": { $0.trill($1) }, "mordent": { $0.mordent($1) },
      "turn": { $0.turn($1) }, "roll": { $0.roll($1) }, "upBow": { $0.upBow($1) }, "downBow": { $0.downBow($1) },
    ]
    let plain = bar { Note(.c5).whole }
    #expect(Set(NoteMark.allCases.map(\.description)) == Set(methods.keys) && NoteMark.allCases.count == methods.count)
    for mark in NoteMark.allCases {
      let method = methods[mark.description]!
      #expect(bar { Note(.c5).whole.marked(mark) } == bar { method(Note(.c5).whole, true) }, "\(mark)")
      #expect(bar { Note(.c5).whole.marked(mark) } != plain, "\(mark)")
      #expect(bar { Note(.c5).whole.marked(mark, false) } == plain, "\(mark)")
    }
    #expect(bar { Note(.c5).whole.marked([.accent, .trill]) } == bar { Note(.c5).whole.accent().trill() })
    #expect(bar { Notes(.c, .d).half.marked(.staccato) } == bar { Notes(.c, .d).half.staccato() })
  }

  @Test func lists() {
    let pitches: [Pitch] = [.c4, .fs4], steps: [Step] = [.c, .g], letters: [NoteLetter] = [.c, .fs]
    #expect(bar { Notes(steps).half } == bar { Notes(.c, .g).half })
    #expect(bar { Notes(steps, octave: 5).half } == bar { Notes(.c, .g, octave: 5).half })
    #expect(bar { Notes(letters).half } == bar { Note(.c, .half); Note(.f, .half, accidental: .sharp) })
    #expect(bar { Note(letters[1], .whole) } == bar { Note(.f, .whole, accidental: .sharp) })
    #expect(bar { Notes(.c, .d).half.lyrics(["la", "lo"]) } == bar { Notes(.c, .d).half.lyrics("la", "lo") })
    #expect(bar { Note(.c5).whole.grace(pitches) } == bar { Note(.c5).whole.grace(.c4, .fs4) })
    #expect(bar { Note(.c5).whole.grace(letters) } == bar { Note(.c5).whole.grace(.c, .fs) })
    #expect(bar { Chord([.c4, .e4]).whole.grace(steps) } == bar { Chord([.c4, .e4]).whole.grace(.c, .g) })
    #expect(Score { Voice("1") { Measure(pitches).half; Measure(steps).half; Measure(letters).half } }.abc
      == Score { Voice("1") { Measure(.c4, .fs4).half; Measure(.c, .g).half; Measure(.c, .fs).half } }.abc)
    #expect(Score { Voice("1") { Ending([1, 3]) { Measure { Note(.c).whole } } } }.abc
      == Score { Voice("1") { Ending(1, 3) { Measure { Note(.c).whole } } } }.abc)
    let score = Score { Voice("1") { Measure { Note(.c).whole } } }
    #expect(score.font("Georgia", size: 12, for: [.title, .lyrics]).abc == score.font("Georgia", size: 12, for: .title, .lyrics).abc)
  }

  /// An empty list, as from controls with nothing chosen, changes nothing.
  @Test func emptyLists() {
    let plain = bar { Note(.c5).whole }, score = Score { Voice("1") { Measure { Note(.c).whole } } }
    #expect(bar { Note(.c5).whole.grace([Pitch]()) } == plain)
    #expect(bar { Note(.c5).whole.marked([]) } == plain)
    #expect(bar { Notes([Step]()); Note(.c5).whole } == plain)
    #expect(score.font("Georgia", for: []).abc == score.abc)
  }

  @Test func dots() {
    #expect(NoteLength.half.dots(0) == .half && NoteLength.half.dots(1) == .dottedHalf && NoteLength.half.dots(2) == .custom(7, 8))
    #expect(NoteLength.quarter.dots(3) == .custom(15, 32) && NoteLength.quarter.dots(9) == .custom(15, 32))
    #expect(NoteLength.quarter.dots(-1) == .quarter && NoteLength.dottedQuarter.dots(0) == .quarter)
    #expect(NoteLength.dottedQuarter.dots(1) == .dottedQuarter && NoteLength.custom(2, 8).dots(1) == .dottedQuarter)
    for odd in [NoteLength.custom(5, 8), .custom(1, 0), .custom(0, 4), .custom(-3, 4), .custom(.max, 1), .custom(1, .max)] {
      #expect(odd.dots(2) == odd)
    }
    #expect(bar { Note(.c5).half.dots(2) } == bar { Note(.c5).length(.custom(7, 8)) })
    #expect(bar { Note(.c5).dots(2) } == bar { Note(.c5) })
  }

  @Test func accidentalsAndKinds() {
    #expect(Pitch.f4.altered(.sharp) == .fs4 && Pitch.fs4.altered(nil) == .f4 && NoteLetter.f.altered(.sharp) == .fs)
    #expect(bar { Note(.f4).altered(.sharp) } == bar { Note(.fs4) } && bar { Note(.fs4).altered(nil) } == bar { Note(.f4) })
    #expect(Dynamic.allCases.count == 11 && Accidental.allCases.count == 7 && NoteLength.allCases.count == 6)
    #expect(Set(ChordQuality.allCases.map(\.symbol)).count == ChordQuality.allCases.count && ChordQuality.allCases.count == 22)
  }
}
