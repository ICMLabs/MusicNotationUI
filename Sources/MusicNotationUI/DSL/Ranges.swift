// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Instrument ranges: what each General MIDI instrument can play, and the warning for a note outside it.

public extension GMInstrument {
  /// The pitches the instrument can play, at sounding pitch (a guitar's low E is E2), or nil for one without a
  /// fixed range. A voice with an ``Voice/instrument(_:)`` gets an ``DSLDiagnostic/Code/outOfRange`` warning for a
  /// note outside it.
  var range: ClosedRange<Pitch>? { InstrumentRange.of(program: rawValue) }
}

/// Playable ranges by General MIDI program.
enum InstrumentRange {
  /// Lowest and highest MIDI note each program can sound, for the programs with a clear range.
  ///
  /// Sounding pitch, from the usual orchestration ranges, taken generously (a professional player's top notes,
  /// a five-string bass's low B left out): the warning is for notes the instrument cannot play, not for ones a
  /// beginner would avoid. Families share one range (every piano, every guitar).
  static let table: [ClosedRange<Int>: ClosedRange<Int>] = [
    0...5: 21...108,     // pianos: A0–C8
    6...6: 29...89,      // harpsichord: F1–F6
    8...8: 60...108,     // celesta: C4–C8
    9...9: 79...108,     // glockenspiel: G5–C8
    11...11: 53...89,    // vibraphone: F3–F6
    12...12: 36...96,    // marimba: C2–C7
    13...13: 65...108,   // xylophone: F4–C8
    16...18: 36...96,    // drawbar, percussive and rock organ: C2–C7
    19...20: 24...96,    // church and reed organ, with pedals: C1–C7
    24...31: 40...88,    // guitars: E2–E6
    32...39: 28...67,    // basses: E1–G4
    40...40: 55...105,   // violin: G3–A7
    41...41: 48...88,    // viola: C3–E6
    42...42: 36...81,    // cello: C2–A5
    43...43: 28...67,    // contrabass: E1–G4
    46...46: 24...103,   // harp: C1–G7
    48...51: 28...105,   // string ensembles: E1–A7
    52...54: 40...84,    // choir and voice: E2–C6
    56...56: 52...86,    // trumpet: E3–D6
    57...57: 40...77,    // trombone: E2–F5
    58...58: 26...65,    // tuba: D1–F4
    60...60: 35...77,    // French horn: B1–F5
    64...64: 56...87,    // soprano sax: A♭3–E♭6
    65...65: 49...80,    // alto sax: D♭3–A♭5
    66...66: 44...75,    // tenor sax: A♭2–E♭5
    67...67: 37...68,    // baritone sax: D♭2–A♭4
    68...68: 58...93,    // oboe: B♭3–A6
    69...69: 52...84,    // English horn: E3–C6
    70...70: 34...76,    // bassoon: B♭1–E5
    71...71: 50...94,    // clarinet: D3–B♭6
    72...72: 74...108,   // piccolo: D5–C8
    73...73: 60...96,    // flute: C4–C7
  ]

  /// The range of General MIDI `program`, or nil.
  static func of(program: Int) -> ClosedRange<Pitch>? {
    table.first { $0.key.contains(program) }.map {
      Pitch(midiNoteNumber: $0.value.lowerBound)...Pitch(midiNoteNumber: $0.value.upperBound)
    }
  }

  /// One warning per bar that sounds a pitch outside `program`'s range.
  static func check(_ bars: [[Pitch]], program: Int, voice: String) -> [DSLDiagnostic] {
    guard let range = of(program: program) else { return [] }
    let low = range.lowerBound.midiNoteNumber, high = range.upperBound.midiNoteNumber
    return bars.enumerated().compactMap { index, pitches in
      let outside = pitches.filter { $0.midiNoteNumber < low || $0.midiNoteNumber > high }
      guard !outside.isEmpty else { return nil }
      let names = outside.map(name).joined(separator: ", ")
      return DSLDiagnostic(
        severity: .warning, code: DSLDiagnostic.Code.outOfRange,
        message: "\(names) \(outside.count == 1 ? "is" : "are") outside the instrument's range, \(name(range.lowerBound))–\(name(range.upperBound))",
        voice: voice, measure: index + 1)
    }
  }

  /// A pitch as musicians write it: `"F♯3"`.
  static func name(_ pitch: Pitch) -> String { pitch.noteName.name + String(pitch.octave + Note.middleCOctave) }
}
