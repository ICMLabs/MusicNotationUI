// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

import CoreGraphics
@testable import MusicNotationUI
import Testing

/// The instrument ranges behind the out-of-range warning, pinned so a change to them is a deliberate one.
@Suite struct InstrumentRangePinTests {
  /// Lowest and highest MIDI note by General MIDI program, at sounding pitch.
  static let pinnedRanges: [ClosedRange<Int>: ClosedRange<Int>] = [
    0...5: 21...108, 6...6: 29...89, 8...8: 60...108, 9...9: 79...108, 11...11: 53...89, 12...12: 36...96,
    13...13: 65...108, 16...18: 36...96, 19...20: 24...96, 24...31: 40...88, 32...39: 28...67, 40...40: 55...105,
    41...41: 48...88, 42...42: 36...81, 43...43: 28...67, 46...46: 24...103, 48...51: 28...105, 52...54: 40...84,
    56...56: 52...86, 57...57: 40...77, 58...58: 26...65, 60...60: 35...77, 64...64: 56...87, 65...65: 49...80,
    66...66: 44...75, 67...67: 37...68, 68...68: 58...93, 69...69: 52...84, 70...70: 34...76, 71...71: 50...94,
    72...72: 74...108, 73...73: 60...96,
  ]

  @Test func everyProgramsRangeIsPinned() {
    for program in MIDIData.range {
      let pinned = Self.pinnedRanges.first { $0.key.contains(program) }?.value
      let range = InstrumentRange.of(program: program).map { $0.lowerBound.midiNoteNumber...$0.upperBound.midiNoteNumber }
      #expect(range == pinned, "program \(program)")
    }
  }

  @Test func midiValuesAreClamped() {
    #expect(Voice("v") { Measure { Note(.c4) } }.instrument(program: 200).program == 127)
    #expect(Voice("v") { Measure { Note(.c4) } }.instrument(program: -4).program == 0)
    #expect(MIDIData.clamped(64) == 64)
  }

  @Test func millisecondsAndSecondsAreInverse() {
    #expect(ScorePlayer.milliseconds(1.25) == 1250)
    #expect(ScorePlayer.seconds(milliseconds: 1250) == 1.25)
  }

  @Test func pathNumbersReadSeparatorsAndExponents() {
    let path = ScoreDrawing.path("M1,2 l3\t4\n h1e1 Z")
    #expect(path.boundingBox == CGRect(x: 1, y: 2, width: 13, height: 4))
  }
}
