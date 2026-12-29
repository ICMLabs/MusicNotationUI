// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Writes a DSL tree as one ABC 2.1 tune, the text abcts draws and plays. Written from the ABC 2.1 standard:
// header fields (X T C O R M L Q K, V for voices), notes as letter + octave marks + length relative to L:,
// decorations as !name!, chord symbols and annotations as quoted strings, w: lyrics after each music line.
import Foundation

/// A fraction of a whole note, kept in lowest terms.
struct Fraction: Hashable, Comparable {
  var num: Int
  var den: Int

  init(_ num: Int, _ den: Int) {
    let g = Self.gcd(abs(num), abs(den))
    let sign = den < 0 ? -1 : 1
    self.num = g == 0 ? 0 : sign * num / g
    self.den = g == 0 ? 1 : sign * den / g
  }

  init(_ length: NoteLength) {
    let (n, d) = length.fraction
    self.init(n, d)
  }

  static let zero = Fraction(0, 1)
  static func + (a: Fraction, b: Fraction) -> Fraction { Fraction(a.num * b.den + b.num * a.den, a.den * b.den) }
  static func * (a: Fraction, b: Fraction) -> Fraction { Fraction(a.num * b.num, a.den * b.den) }
  static func / (a: Fraction, b: Fraction) -> Fraction { Fraction(a.num * b.den, a.den * b.num) }
  static func < (a: Fraction, b: Fraction) -> Bool { a.num * b.den < b.num * a.den }

  private static func gcd(_ a: Int, _ b: Int) -> Int { b == 0 ? a : gcd(b, a % b) }
}

enum ABCWriter {
  /// The `L:` every tune is written with. Any unit works; lengths are written relative to it.
  static let writtenUnit = Fraction(1, 8)
  /// A note with no length, first in its bar, with no ``DefaultNoteLength`` in the score.
  static let defaultLength = NoteLength.quarter
  /// Measures on one line of music unless a ``SystemBreak`` says otherwise.
  static let measuresPerLine = 4
  /// Scientific octave of a note that states none, in a voice and measure that state none.
  static let defaultOctave = 4

  /// What the writer produced: the tune, its findings, and the voice IDs in the order abcts numbers voices.
  struct Output {
    var abc: String
    var diagnostics: [DSLDiagnostic]
    var voiceIDs: [String]
    /// Each voice's lowest and highest pitch, for the voices that sound any.
    var ranges: [String: ClosedRange<Pitch>] = [:]
  }

  static func write(_ components: [any ScoreComponent]) -> Output {
    var header = Header()
    var voices: [Voice] = []
    var staves = StaffLayout()
    var diagnostics: [DSLDiagnostic] = []
    for component in numbered(expanded(components)) {
      switch component {
      case let voice as Voice:
        voices.append(voice)
        staves.items.append(.staff([voice]))
      case let staff as Staff:
        voices += staff.voices
        staves.items.append(.staff(staff.voices))
      case let group as StaffGroup:
        voices += group.voices
        staves.items.append(.group(group.kind, group.staves))
      case let group as GrandStaff:
        voices += group.voices
        staves.items.append(.group(.brace, group.staves))
      case let header_ as any HeaderComponent: header.take(header_)
      default:
        diagnostics.append(unsupported(component, voice: nil, measure: nil))
      }
    }
    if voices.isEmpty { voices = [Voice("1") {}] }
    var ids: Set<String> = []
    for voice in voices where !ids.insert(voiceID(voice.id)).inserted {
      diagnostics.append(invalid("two voices are named \(voice.id), so they are written as one", voice: voice.id))
    }
    diagnostics += [header.tempo.flatMap(problem), header.meter.flatMap(problem)].compactMap(\.self)

    let unit = header.unit ?? defaultLength
    let meter = header.meter ?? .fractional(4, 4)
    var written = voices.map { voice in
      VoiceWriter(voice: voice, unit: Fraction(unit), meter: meter, key: header.key ?? .cMajor,
                  isPercussion: (voice.clef ?? header.clef) == .percussion).run(&diagnostics)
    }
    // abcts draws one lyric line under a staff (a second w: line is dropped), so a voice keeps its first lyric
    // source: the notes' own `.lyric(_:)` syllables, else its first `Lyrics` verse.
    for (voice, w) in zip(voices, written) {
      let sources = (w.bars.contains { $0.syllables.contains { $0 != nil } } ? 1 : 0) + w.verses.count
      if sources > 1 {
        diagnostics.append(DSLDiagnostic(
          severity: .warning, code: DSLDiagnostic.Code.unsupportedComponent,
          message: "only one line of lyrics is drawn under a staff; \(sources - 1) more left out", voice: voice.id))
      }
    }
    var ranges: [String: ClosedRange<Pitch>] = [:]
    for (voice, w) in zip(voices, written) {
      let pitches = w.bars.flatMap(\.pitches)
      if let low = pitches.min(), let high = pitches.max() { ranges[voice.id] = low...high }
      if let range = voice.playableRange ?? voice.program.flatMap(InstrumentRange.of) {
        diagnostics += InstrumentRange.check(w.bars.map(\.pitches), range: range, voice: voice.id)
      }
    }
    // Every voice breaks its lines at the first voice's breaks, so the systems line up.
    let breaks = lineBreaks(written[0].bars, perLine: header.barsPerLine ?? measuresPerLine)
    for i in written.indices { written[i].lines = lines(of: written[i], breaks: breaks) }

    let multi = voices.count > 1
    var out = header.lines(voices: voices, staves: staves)
    // Each voice's instrument, after `V:` in the body: in the header a `%%MIDI program` is the whole tune's.
    if multi {
      for voice in voices { if let program = voice.program { out += ["V:\(voiceID(voice.id))", "%%MIDI program \(program)"] } }
    }
    out += written.flatMap(\.before)
    for line in 0..<breaks.count {
      for (voice, w) in zip(voices, written) where line < w.lines.count {
        let written = w.lines[line]
        let prefix = multi ? "[V:\(voiceID(voice.id))] " : ""
        if written.directives.isEmpty {
          out.append(prefix + written.music)
        } else if multi {
          // `[V:x] \` then the directives keep them in this voice, and the music on the same line of score.
          out += [prefix + "\\"] + written.directives + [written.music]
        } else {
          out += written.directives + [written.music]
        }
        out += written.lyrics.map { "w:" + $0 }
      }
      out += written.flatMap { line < $0.lines.count ? $0.lines[line].after : [] }
    }
    out += written.flatMap(\.words).map { "W:" + $0 }
    return Output(abc: out.joined(separator: "\n") + "\n", diagnostics: diagnostics, voiceIDs: voices.map(\.id),
                  ranges: ranges)
  }

  /// Unnamed voices (`Voice { … }`) numbered "1", "2", … in score order, skipping a number a named voice uses.
  static func numbered(_ components: [any ScoreComponent]) -> [any ScoreComponent] {
    func voices(_ component: any ScoreComponent) -> [Voice] {
      switch component {
      case let voice as Voice: [voice]
      case let staff as Staff: staff.voices
      case let group as StaffGroup: group.voices
      case let group as GrandStaff: group.voices
      default: []
      }
    }
    let used = Set(components.flatMap(voices).filter { !$0.isUnnamed }.map(\.id))
    var next = 0
    func named(_ voice: Voice) -> Voice {
      guard voice.isUnnamed else { return voice }
      var copy = voice
      repeat { next += 1 } while used.contains(String(next))
      copy.id = String(next)
      copy.isUnnamed = false
      return copy
    }
    return components.map { component -> any ScoreComponent in
      switch component {
      case let voice as Voice: named(voice)
      case let staff as Staff: Staff(voices: staff.voices.map(named))
      case let group as StaffGroup: StaffGroup(kind: group.kind, staves: group.staves.map { $0.map(named) })
      case let group as GrandStaff: GrandStaff(staves: group.staves.map { $0.map(named) })
      default: component
      }
    }
  }

  /// Score components with the ones that stand for others (a lead sheet) replaced by what they stand for.
  static func expanded(_ components: [any ScoreComponent]) -> [any ScoreComponent] {
    components.flatMap { component -> [any ScoreComponent] in
      (component as? ScoreLowering).map { expanded($0.lowered()) } ?? [component]
    }
  }

  /// A number as ABC writes it: `12`, `0.5`.
  static func number(_ value: Double) -> String {
    value == value.rounded() && abs(value) < 1e9 ? String(Int(value)) : String(value)
  }

  /// Text for a one-line directive.
  static func oneLine(_ text: some StringProtocol) -> String {
    text.split(whereSeparator: \.isNewline).joined(separator: " ")
  }

  /// Text for a field or between quotes, the one way an app's own text gets into the tune: on one line, since a line
  /// break would start a line of ABC, and with `%` written `\%`, since a bare one hides the rest of the line. Text that
  /// already says `\%` stays as it is.
  static func text(_ text: some StringProtocol) -> String {
    oneLine(text).replacingOccurrences(of: "\\%", with: "%").replacingOccurrences(of: "%", with: "\\%")
  }

  /// The eighth-note slots in a bar of `meter`: what abcts's accompaniment patterns count in.
  static func eighths(_ meter: Meter) -> Int {
    let bar = barLength(meter)
    return max(bar.num * 8 / bar.den, 1)
  }

  static func unsupported(_ component: Any, voice: String?, measure: Int?) -> DSLDiagnostic {
    DSLDiagnostic(severity: .warning, code: DSLDiagnostic.Code.unsupportedComponent,
                  message: "\(type(of: component)) can't be placed here and was left out", voice: voice, measure: measure)
  }

  /// Voice IDs are single tokens in ABC; `%` starts a comment, and brackets mean something else on a `V:` or `%%score` line.
  static func voiceID(_ id: String) -> String {
    let token = String(id.split(whereSeparator: \.isWhitespace).joined(separator: "_").map { "%()[]{}|".contains($0) ? "_" : $0 })
    return token.isEmpty ? "1" : token
  }

  // MARK: - Lines

  /// The bar index each line ends after (exclusive), from the first voice.
  static func lineBreaks(_ bars: [Bar], perLine: Int) -> [Int] {
    var breaks: [Int] = []
    var count = 0
    for (i, bar) in bars.enumerated() {
      count += 1
      if bar.breakAfter || count >= (bar.perLine ?? perLine) || i == bars.count - 1 {
        breaks.append(i + 1)
        count = 0
      }
    }
    return breaks.isEmpty ? [0] : breaks
  }

  static func lines(of voice: WrittenVoice, breaks: [Int]) -> [Line] {
    var result: [Line] = []
    var start = 0
    let verses = voice.verses.map(Verse.init)
    var cursors = [0]
    for (n, end) in breaks.enumerated() {
      let stop = n == breaks.count - 1 ? voice.bars.count : min(end, voice.bars.count)
      let bars = start < stop ? Array(voice.bars[start..<stop]) : []
      // A bar with directives (a change of accompaniment) starts a continued source line: `\` ends the one before.
      var music = ""
      for (k, bar) in bars.enumerated() {
        if k > 0 { music += bar.directives.isEmpty ? " " : " \\\n" + bar.directives.joined(separator: "\n") + "\n" }
        music += bar.leading + bar.body + bar.endMarks + bar.close
      }
      if music.isEmpty { music = "x8|" }  // shortcut: a voice shorter than the first gets an invisible bar per line
      var lyrics: [String] = []
      let syllables = bars.flatMap(\.syllables)
      if syllables.contains(where: { $0 != nil }) {
        lyrics.append(syllables.map { $0 ?? "*" }.joined(separator: " "))
      }
      if lyrics.isEmpty, let verse = verses.first {
        let text = verse.take(bars: bars, from: &cursors[0])
        if !text.isEmpty { lyrics.append(text) }
      }
      result.append(Line(music: music, lyrics: lyrics, directives: bars.first?.directives ?? [],
                         after: bars.last?.after ?? []))
      start = stop
    }
    return result
  }

  struct Line {
    var music: String
    var lyrics: [String]
    /// `%%` lines before the line's first bar.
    var directives: [String] = []
    /// `%%` lines after the line, between it and the next system.
    var after: [String] = []
  }

  /// The `%%score` structure: staves and groups of staves, in order.
  struct StaffLayout {
    enum Item {
      case staff([Voice])
      case group(StaffGroup.Kind, [[Voice]])
    }

    var items: [Item] = []

    /// Whether `%%score` is needed: a group, or voices sharing a staff.
    var isNeeded: Bool {
      items.contains { if case .staff(let voices) = $0 { voices.count > 1 } else { true } }
    }

    var line: String {
      func staff(_ voices: [Voice]) -> String {
        let ids = voices.map { ABCWriter.voiceID($0.id) }
        return ids.count == 1 ? ids[0] : "(" + ids.joined(separator: " ") + ")"
      }
      return "%%score " + items.map { item in
        switch item {
        case .staff(let voices): staff(voices)
        case .group(let kind, let staves):
          (kind == .brace ? "{" : "[") + staves.map(staff).joined(separator: " ") + (kind == .brace ? "}" : "]")
        }
      }.joined(separator: " ")
    }

    /// `stem=up` for the top voice of a shared staff, `stem=down` for the others.
    func stem(of voice: Voice) -> String? {
      for item in items {
        let staves: [[Voice]] = switch item {
        case .staff(let voices): [voices]
        case .group(_, let staves): staves
        }
        for voices in staves where voices.count > 1 {
          if let i = voices.firstIndex(where: { $0.id == voice.id }) { return i == 0 ? "up" : "down" }
        }
      }
      return nil
    }
  }
}

// MARK: - Header

extension ABCWriter {
  struct Header {
    var number = 1
    var titles: [String] = []
    var subtitles: [String] = []
    var composer: String?
    var origin: String?
    var rhythm: String?
    var meter: Meter?
    var unit: NoteLength?
    var tempo: Tempo?
    var key: KeySignature?
    var clef: ClefKind?
    var settings: [String] = []
    var barsPerLine: Int?
    var midi: [String] = []
    var accompaniment: Accompaniment?
    var texts: [String] = []

    mutating func take(_ component: any HeaderComponent) {
      switch component {
      case let c as ReferenceNumber: number = c.value
      case let c as Title: titles = [c.value]
      case let c as Subtitle: subtitles = [c.value]
      case let c as Composer: composer = c.value
      case let c as Credit:
        switch c.kind { case .origin: origin = c.text }
      case let c as Rhythm: rhythm = c.value
      case let c as TimeSignature: meter = c.value
      case let c as DefaultNoteLength: unit = c.value
      case let c as Tempo: tempo = c
      case let c as Key: key = c.value
      case let c as Clef: clef = c.value
      case let c as Setting:
        if case .barsPerLine(let n) = c.kind { barsPerLine = max(n, 1) }
        if let line = c.line { settings.append(line) }
      case let c as BeatAccents: midi.append(c.line)
      case let c as Accompaniment: accompaniment = c
      case let c as TextBlock: texts += c.lines
      default: break
      }
    }

    func lines(voices: [Voice], staves: StaffLayout) -> [String] {
      var out = ["X:\(number)"]
      out += (titles + subtitles).map { "T:" + ABCWriter.text($0) }
      if let composer { out.append("C:" + ABCWriter.text(composer)) }
      if let origin { out.append("O:" + ABCWriter.text(origin)) }
      if let rhythm { out.append("R:" + ABCWriter.text(rhythm)) }
      out.append("M:" + ABCWriter.meter(meter ?? .fractional(4, 4)))
      out.append("L:\(ABCWriter.writtenUnit.num)/\(ABCWriter.writtenUnit.den)")
      if let tempo { out.append("Q:" + ABCWriter.tempo(tempo)) }
      out += settings + midi
      if voices.count == 1, let program = voices[0].program { out.append("%%MIDI program \(program)") }
      if let accompaniment {
        out += accompaniment.lines(eighths: ABCWriter.eighths(meter ?? .fractional(4, 4)), inBody: false)
      }
      out += texts
      if staves.isNeeded { out.append(staves.line) }
      if voices.count > 1 {
        for voice in voices {
          let clef = (voice.clef ?? self.clef).map { " clef=" + ABCWriter.clef($0) } ?? ""
          let stem = staves.stem(of: voice).map { " stem=" + $0 } ?? ""
          out.append("V:\(ABCWriter.voiceID(voice.id))\(clef)\(stem)")
        }
        out.append("K:" + ABCWriter.key(key ?? .cMajor))
      } else {
        let clef = (voices.first?.clef ?? self.clef).map { " clef=" + ABCWriter.clef($0) } ?? ""
        out.append("K:" + ABCWriter.key(key ?? .cMajor) + clef)
      }
      return out
    }
  }

  static func meter(_ meter: Meter) -> String {
    switch meter {
    case .commonTime: "C"
    case .cutTime: "C|"
    case .fractional(let n, let d): "\(n)/\(d)"
    }
  }

  static func problem(_ meter: Meter) -> DSLDiagnostic? {
    if case .fractional(let n, let d) = meter, n < 1 || d < 1 { return invalid("\(n)/\(d) is not a time signature") }
    return nil
  }

  static func problem(_ tempo: Tempo) -> DSLDiagnostic? {
    tempo.bpm < 1 || Fraction(tempo.beat) <= .zero ? invalid("a tempo has to be at least 1 beat a minute") : nil
  }

  static func invalid(_ message: String, voice: String? = nil, measure: Int? = nil) -> DSLDiagnostic {
    DSLDiagnostic(severity: .warning, code: DSLDiagnostic.Code.invalidValue, message: message, voice: voice, measure: measure)
  }

  static func tempo(_ tempo: Tempo) -> String {
    let beat = Fraction(tempo.beat)
    return "\(beat.num)/\(beat.den)=\(tempo.bpm)"
  }

  static func clef(_ clef: ClefKind) -> String {
    clef == .percussion ? "perc" : clef.rawValue
  }

  static func key(_ key: KeySignature) -> String {
    switch key {
    case .custom(let text): return ABCWriter.text(text)
    case .modal(let step, let mode):
      let suffix: [Mode: String] = [.ionian: "", .dorian: "dor", .phrygian: "phr", .lydian: "lyd",
                                    .mixolydian: "mix", .aeolian: "m", .locrian: "loc"]
      return String(step.letter) + suffix[mode]!
    default:
      return key.tonic.asciiName + (key.mode == .aeolian ? "m" : "")
    }
  }
}

// MARK: - Lyrics

extension ABCWriter {
  /// A verse split into the units that each take one note (`*` and `_` included), or into bars when it uses `|`.
  struct Verse {
    let units: [String]
    let byBars: Bool

    init(_ text: String) {
      byBars = text.contains("|")
      var units: [String] = []
      var word = ""
      func flush() { if !word.isEmpty { units.append(word); word = "" } }
      for ch in text {
        switch ch {
        case " ", "\t", "\n": flush()
        case "-": word.append(ch); flush()
        case "*", "_", "|": flush(); units.append(String(ch))
        default: word.append(ch)
        }
      }
      flush()
      self.units = units
    }

    /// The part of the verse under `bars`, moving `cursor` past it.
    func take(bars: [Bar], from cursor: inout Int) -> String {
      var taken: [String] = []
      if byBars {
        var seen = 0
        while cursor < units.count, seen < bars.count {
          if units[cursor] == "|" { seen += 1 }
          taken.append(units[cursor])
          cursor += 1
        }
      } else {
        let slots = bars.map(\.syllables.count).reduce(0, +)
        let end = min(units.count, cursor + slots)
        taken = Array(units[cursor..<end])
        cursor = end
      }
      // "Lan-" "terns" is written "Lan-terns": a space after the hyphen would read as a held syllable.
      return taken.reduce("") { text, unit in
        text.isEmpty || text.hasSuffix("-") ? text + unit : text + " " + unit
      }
    }
  }
}
