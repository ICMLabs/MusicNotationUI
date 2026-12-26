// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

extension Note {
  /// What a note with no accidental means.
  enum Reading {
    /// Written by hand: the accidental before it in the bar on that line or space, else the key signature's.
    case written
    /// Worked out (a scale, a chord by quality): natural.
    case exact
    /// Worked out in a key: the key signature's, whatever came before it in the bar.
    case inKey
  }

  /// The note a transposed one was moved from. What it sounds, so what it moves to, depends on its bar and key,
  /// which only the writer knows.
  struct Origin {
    var step: Step
    var accidental: Accidental?
    /// Octaves the moves have added.
    var octaves = 0
    /// The moves, in turn.
    var semitones: [Int] = []
  }
}

/// The accidentals in force in one bar. ABC carries an accidental to the end of its bar, so a note that is worked out
/// (transposed, or from a scale or chord) needs its own, a natural included, where one before it says otherwise.
struct BarAccidentals {
  /// The key signature's sharps and flats; a percussion staff has none.
  let key: KeySignature
  /// By line or space: what the notes as given say, before any is transposed. This is what a plain note means.
  private var given: [Int: Accidental] = [:]
  /// By line or space: what the written bar says.
  private var output: [Int: Accidental] = [:]

  init(key: KeySignature) { self.key = key }

  /// The pitch to write for `note`, and the one it sounds. A plain note keeps none unless a transposed or worked-out
  /// note before it changed what the bar says. Call it for each note, in the order they are written.
  mutating func spell(_ note: Note, defaultOctave: Int) -> (written: Pitch, sounding: Pitch) {
    let stated = note.pitch(defaultOctave: defaultOctave)
    var target: Pitch
    if let origin = note.origin {
      let source = Pitch(step: origin.step, accidental: origin.accidental, octave: stated.octave - origin.octaves)
      target = origin.semitones.reduce(read(source, note.reading)) { Note.transpose($0, by: $1) }
    } else {
      target = read(stated, note.reading)
    }
    let wanted = target.accidental ?? .natural
    // An accidental the note states is written even where it isn't needed.
    let states = note.accidental != nil && (note.origin == nil || note.accidental == target.accidental)
    let written = states || inForce(target, output) != wanted
    if written { output[target.diatonicIndex] = wanted }
    var pitch = target
    pitch.accidental = written ? wanted : nil
    return (pitch, target)
  }

  /// `pitch` with the accidental it sounds with, noting it for the plain notes after it.
  private mutating func read(_ pitch: Pitch, _ reading: Note.Reading) -> Pitch {
    var pitch = pitch
    if pitch.accidental == nil {
      switch reading {
      case .written:
        pitch.accidental = inForce(pitch, given)
        return pitch
      case .exact: pitch.accidental = .natural
      case .inKey: pitch.accidental = inForce(pitch, [:])
      }
    }
    given[pitch.diatonicIndex] = pitch.accidental
    return pitch
  }

  // shortcut: a custom key counts as having no sharps or flats; read its text if transposing under one matters.
  private func inForce(_ pitch: Pitch, _ bar: [Int: Accidental]) -> Accidental {
    bar[pitch.diatonicIndex] ?? Accidental(semitones: key.alteration(of: pitch.step)) ?? .natural
  }
}
