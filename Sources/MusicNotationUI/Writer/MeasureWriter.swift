// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

extension ABCWriter {
  /// One written element of a measure. Notes written next to each other are beamed together, so `spaceAfter`
  /// is what ends a beam.
  struct Token {
    var pre = ""
    var text: String
    var post = ""
    var isNote = false
    var spaceAfter = false
  }

  /// Writes the contents of one measure (or one overlay layer).
  struct MeasureWriter {
    let unit: Fraction
    let octave: Int
    let meter: Meter
    let voice: String
    let measure: Int
    private(set) var tokens: [Token] = []
    /// The length a note without one takes: the one before it in the bar.
    private var current: Fraction
    /// Time from the start of the measure.
    private(set) var position = Fraction.zero
    /// Annotations and navigation marks waiting for the next note (or, at the end, the bar line).
    private(set) var pending = ""
    private(set) var syllables: [String?] = []
    private(set) var diagnostics: [DSLDiagnostic] = []
    private(set) var isMultiMeasureRest = false
    /// The pitches the measure sounds, in the order written: notes, chord tones, grace notes and overlay layers.
    private(set) var sounded: [Pitch] = []
    private var accidentals: BarAccidentals
    /// The written length of every note, chord and rest so far.
    private var lengths: [Fraction] = []

    init(unit: Fraction, octave: Int, meter: Meter, voice: String, measure: Int, accidentals: BarAccidentals) {
      self.unit = unit
      self.octave = octave
      self.meter = meter
      self.voice = voice
      self.measure = measure
      self.accidentals = accidentals
      current = unit
    }

    var text: String {
      tokens.enumerated().map { i, t in
        t.pre + t.text + t.post + (t.spaceAfter && i < tokens.count - 1 ? " " : "")
      }.joined()
    }

    /// The beat that beams group by: a dotted quarter in 6/8, 9/8 and 12/8, else the meter's denominator.
    private var beat: Fraction {
      switch meter {
      case .commonTime: Fraction(1, 4)
      case .cutTime: Fraction(1, 2)
      case .fractional(let n, let d): d == 8 && n % 3 == 0 && n > 3 ? Fraction(3, 8) : Fraction(1, d)
      }
    }

    mutating func write(_ components: [any MeasureComponent], scale: Fraction = Fraction(1, 1), chained: Bool = true) {
      for component in components {
        switch component {
        case let note as Note:
          append(noteToken(note, chained: chained, scale: scale))
          syllables.append(lyric(note.marks))
        case let chord as Chord:
          append(chordToken(chord, chained: chained, scale: scale))
          syllables.append(lyric(chord.marks))
        case let rest as Rest:
          append(restToken(rest, chained: chained, scale: scale))
        case let tuplet as Tuplet:
          writeTuplet(tuplet, scale: scale)
        case let grace as Grace:
          // Before the main note, as they are written: an accidental on one carries to it.
          let notes = grace.graceNotes.compactMap { $0 as? Note }.map { note in
            pitch(note) + (note.duration.map { length(Fraction($0)) } ?? "")
          }
          var token: Token
          let marks: [NoteMark]
          if let chord = grace.main as? Chord {
            token = chordToken(chord, chained: false, scale: scale)
            marks = chord.marks
          } else if let note = grace.main as? Note {
            token = noteToken(note, chained: false, scale: scale)
            marks = note.marks
          } else {
            diagnostics.append(ABCWriter.unsupported(grace.main, voice: voice, measure: measure))
            break
          }
          if !notes.isEmpty { token.pre = "{" + (grace.slashed ? "/" : "") + notes.joined() + "}" + token.pre }
          append(token)
          syllables.append(lyric(marks))
        case let slur as Slur:
          span(slur.components, scale: scale, chained: chained, open: { $0.pre = "(" + $0.pre }, close: { $0.post += ")" })
        case let hairpin as Crescendo:
          span(hairpin.components, scale: scale, chained: chained,
               open: { $0.pre = "!<(!" + $0.pre }, close: { $0.pre = "!<)!" + $0.pre })
        case let hairpin as Decrescendo:
          span(hairpin.components, scale: scale, chained: chained,
               open: { $0.pre = "!>(!" + $0.pre }, close: { $0.pre = "!>)!" + $0.pre })
        case let overlay as Overlay:
          writeOverlay(overlay)
        case is BeamBreak:
          if !tokens.isEmpty { tokens[tokens.count - 1].spaceAfter = true }
        case let barline as Barline:
          tokens.append(Token(text: " " + ABCWriter.barline(barline.value), spaceAfter: true))
          accidentals = BarAccidentals(key: accidentals.key)
        case let text as Words:
          pending += quoted("^" + text.value)
        case is Segno: pending += "!segno!"
        case is Coda: pending += "!coda!"
        case is Fine: pending += "!fine!"
        case let jump as DaCapo: pending += "!D.C." + Self.suffix(jump.target) + "!"
        case let jump as DalSegno: pending += "!D.S." + Self.suffix(jump.target) + "!"
        case let lowering as MeasureLowering:
          for problem in (lowering as? RhythmicNotes)?.problems ?? [] {
            diagnostics.append(DSLDiagnostic(severity: .warning, code: DSLDiagnostic.Code.rhythmPattern,
                                             message: problem, voice: voice, measure: measure))
          }
          write(lowering.lowered(), scale: scale, chained: chained)
        default:
          diagnostics.append(ABCWriter.unsupported(component, voice: voice, measure: measure))
        }
      }
    }

    private static func suffix(_ target: JumpTarget?) -> String {
      switch target {
      case nil: ""
      case .fine: "alfine"
      case .coda: "alcoda"
      }
    }

    // MARK: Elements

    private mutating func append(_ token: Token) {
      var token = token
      token.pre = pending + token.pre
      pending = ""
      tokens.append(token)
    }

    /// Moves the clock by a written length; true when that lands on a beat, where the beam ends.
    private mutating func advance(_ duration: Fraction, scale: Fraction) -> Bool {
      if duration <= .zero {
        diagnostics.append(ABCWriter.invalid("a length has to be more than zero", voice: voice, measure: measure))
      }
      lengths.append(duration)
      position = position + duration * scale
      return (position / beat).den == 1
    }

    private mutating func resolve(_ length: NoteLength?, chained: Bool) -> Fraction {
      guard let length else { return chained ? current : unit }
      let value = Fraction(length)
      if chained { current = value }
      return value
    }

    private mutating func noteToken(_ note: Note, chained: Bool, scale: Fraction) -> Token {
      let duration = resolve(note.duration, chained: chained)
      var token = Token(text: pitch(note) + length(duration), isNote: true)
      decorate(&token, note.marks)
      token.spaceAfter = advance(duration, scale: scale)
      return token
    }

    private mutating func chordToken(_ chord: Chord, chained: Bool, scale: Fraction) -> Token {
      if let n = chord.missingInversion {
        diagnostics.append(DSLDiagnostic(severity: .warning, code: DSLDiagnostic.Code.voicingSkipped,
                                         message: "this chord has no inversion \(n); the nearest one is used",
                                         voice: voice, measure: measure))
      }
      let duration = resolve(chord.duration, chained: chained)
      let notes = chord.notes.compactMap { $0 as? Note }
      if notes.count != chord.notes.count {
        diagnostics.append(ABCWriter.unsupported(chord.notes.first { !($0 is Note) }!, voice: voice, measure: measure))
      }
      if notes.isEmpty {
        diagnostics.append(ABCWriter.invalid("a chord with no notes is written as a rest", voice: voice, measure: measure))
        return Token(text: "z" + length(duration), spaceAfter: advance(duration, scale: scale))
      }
      var token = Token(text: "[" + notes.map { pitch($0) }.joined() + "]" + length(duration), isNote: true)
      decorate(&token, chord.marks)
      token.spaceAfter = advance(duration, scale: scale)
      return token
    }

    private mutating func restToken(_ rest: Rest, chained: Bool, scale: Fraction) -> Token {
      if let measures = rest.measures {
        isMultiMeasureRest = true
        var token = Token(text: "Z" + (measures > 1 ? String(measures) : ""))
        decorate(&token, rest.marks)
        position = ABCWriter.barLength(meter)
        return token
      }
      let duration = resolve(rest.duration, chained: chained)
      var token = Token(text: "z" + length(duration))
      decorate(&token, rest.marks)
      token.spaceAfter = advance(duration, scale: scale)
      return token
    }

    private mutating func writeTuplet(_ tuplet: Tuplet, scale: Fraction) {
      let start = tokens.count, firstLength = lengths.count
      let inner = scale * Fraction(tuplet.inTimeOf, max(tuplet.count, 1))
      write(tuplet.components, scale: inner, chained: false)
      let timed = tokens[start...].filter { $0.isNote || $0.text.hasPrefix("z") }.count
      guard tokens.count > start else { return }
      for i in start..<tokens.count - 1 { tokens[i].spaceAfter = false }
      tokens[start].pre = "(\(tuplet.count):\(tuplet.inTimeOf):\(timed)" + tokens[start].pre
      // abcjs ends such a tuplet after `count` times its first length, whatever its notes add up to.
      let inside = lengths[firstLength...]
      if inside.count == tuplet.count, let first = inside.first,
         inside.reduce(.zero, +) != first * Fraction(tuplet.count, 1) {
        diagnostics.append(DSLDiagnostic(
          severity: .warning, code: DSLDiagnostic.Code.tupletTiming,
          message: "the tuplet's lengths make it play too long or too short, so what follows it is out of time "
            + "(Docs/KNOWN-ABCJS-ISSUES.md)",
          voice: voice, measure: measure))
      }
    }

    private mutating func writeOverlay(_ overlay: Overlay) {
      // The first layer goes on from the notes before the overlay; every other one is a voice of its own.
      let layers = overlay.layers.enumerated().map { i, layer in
        var writer = MeasureWriter(unit: unit, octave: octave, meter: meter, voice: voice, measure: measure,
                                   accidentals: i == 0 ? accidentals : BarAccidentals(key: accidentals.key))
        writer.write(layer.components)
        return writer
      }
      guard let first = layers.first, let last = layers.last else { return }
      accidentals = last.accidentals  // notes after it belong to the last layer
      position = position + first.position
      syllables += first.syllables
      diagnostics += layers.flatMap(\.diagnostics)
      sounded += layers.flatMap(\.sounded)
      if Set(layers.map(\.position)).count > 1 {
        diagnostics.append(DSLDiagnostic(severity: .warning, code: DSLDiagnostic.Code.measureLength,
                                         message: "the overlay's layers have different lengths", voice: voice, measure: measure))
      }
      append(Token(text: layers.map(\.text).joined(separator: " & "), isNote: true))
      pending = layers.map(\.pending).joined()  // what ends a layer goes before the next note, or the bar line
    }

    private mutating func span(_ components: [any MeasureComponent], scale: Fraction, chained: Bool,
                               open: (inout Token) -> Void, close: (inout Token) -> Void) {
      let start = tokens.count
      write(components, scale: scale, chained: chained)
      guard let first = tokens[start...].firstIndex(where: \.isNote),
            let last = tokens[start...].lastIndex(where: \.isNote) else { return }
      open(&tokens[first])
      close(&tokens[last])
    }

    // MARK: Spelling

    private func decorate(_ token: inout Token, _ marks: [NoteMark]) {
      var symbols = "", texts = "", decorations = "", staccato = ""
      for mark in marks where !mark.isOff {
        switch mark.kind {
        case .chordSymbol(let text): symbols += quoted(text)
        case .text(let text): texts += quoted("^" + text)
        // abcts draws a staccato only from the `.` shorthand, not from `!staccato!`.
        case .decoration("staccato"): staccato = "."
        case .decoration(let name): decorations += "!\(name)!"
        case .dynamic(let dynamic): decorations += "!\(dynamic.rawValue)!"
        case .tie: token.post += "-"
        case .lyric: break
        }
      }
      token.pre += symbols + texts + decorations + staccato
    }

    /// The note's own syllable, kept to one note: a space inside is `~` in ABC, and `*` skips the note.
    private func lyric(_ marks: [NoteMark]) -> String? {
      for mark in marks where !mark.isOff {
        if case .lyric(let text) = mark.kind {
          let words = ABCWriter.text(text).split(whereSeparator: \.isWhitespace)
          return words.isEmpty ? "*" : words.joined(separator: "~")
        }
      }
      return nil
    }

    private func quoted(_ text: String) -> String {
      "\"" + ABCWriter.text(text).replacingOccurrences(of: "\"", with: "'") + "\""
    }

    /// Accidental, letter and octave marks: `^f'`, `_B,`. Call it for each note, in the order they are written.
    private mutating func pitch(_ note: Note) -> String {
      let (written, sounding) = accidentals.spell(note, defaultOctave: octave)
      // A plain note's own pitch: the range check reads it without its key.
      sounded.append(note.origin == nil ? note.pitch(defaultOctave: octave) : sounding)
      let accidental = switch written.accidental {
      case nil: ""
      case .sharp: "^"
      case .flat: "_"
      case .natural: "="
      case .doubleSharp: "^^"
      case .doubleFlat: "__"
      case .quarterSharp: "^/"
      case .quarterFlat: "_/"
      }
      let octave = written.octave
      let letter = octave >= 1 ? written.step.rawValue : String(written.step.letter)
      let marks = octave >= 1 ? String(repeating: "'", count: octave - 1) : String(repeating: ",", count: -octave)
      return accidental + letter + marks
    }

    /// A length as a multiple of `L:`: `""`, `"2"`, `"/2"`, `"3/2"`.
    func length(_ duration: Fraction) -> String {
      let ratio = duration / ABCWriter.writtenUnit
      switch (ratio.num, ratio.den) {
      case (1, 1): return ""
      case (let n, 1): return String(n)
      case (1, let d): return "/\(d)"
      case (let n, let d): return "\(n)/\(d)"
      }
    }
  }
}
