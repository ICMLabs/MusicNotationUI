// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

extension ABCWriter {
  /// One written measure, before it is placed on a line.
  struct Bar {
    /// Volta number and inline fields, written before the notes.
    var leading = ""
    var body = ""
    /// Words and navigation marks after the last note, drawn at the bar line that ends the measure.
    var endMarks = ""
    /// The bar line that ends the measure.
    var close = "|"
    /// A bar line the measure asked to start with; it replaces the previous measure's plain one.
    var open: String?
    var openRepeat = false
    var breakAfter = false
    /// One entry per note or chord that takes a lyric syllable, with its own lyric if it has one.
    var syllables: [String?] = []
    var duration = Fraction.zero
    /// Shorter than its meter: excused as a pickup when it is the voice's first or last bar.
    var isShort = false
    /// The pitches the bar sounds.
    var pitches: [Pitch] = []
    /// `%%` lines that take effect from this bar (an accompaniment change), written before it.
    var directives: [String] = []
    /// `%%` lines after this bar, which then ends its line (text, space, a new page).
    var after: [String] = []
    /// Bars per line in force at this bar, from a ``StaffSystem``; `nil` for the score's.
    var perLine: Int?
  }

  struct WrittenVoice {
    var bars: [Bar]
    var verses: [String]
    var words: [String]
    /// `%%` lines before the voice's first bar.
    var before: [String] = []
    var lines: [Line] = []
  }

  struct VoiceWriter {
    let voice: Voice
    let unit: Fraction
    var meter: Meter
    /// The key in force.
    private var key: KeySignature
    /// A percussion staff has no key signature.
    private let isPercussion: Bool
    private var bars: [Bar] = []
    private var verses: [String] = []
    private var words: [String] = []
    private var pendingFields = ""
    private var pendingDirectives: [String] = []
    private var before: [String] = []
    private var perLine: Int?

    init(voice: Voice, unit: Fraction, meter: Meter, key: KeySignature, isPercussion: Bool) {
      self.voice = voice
      self.unit = unit
      self.meter = meter
      self.key = isPercussion ? .cMajor : key
      self.isPercussion = isPercussion
    }

    consuming func run(_ diagnostics: inout [DSLDiagnostic]) -> WrittenVoice {
      walk(voice.components, &diagnostics)
      for i in bars.indices where i > 0 {
        if bars[i].openRepeat { mergeOpen("|:", into: i) }
        if let open = bars[i].open { mergeOpen(open, into: i) }
      }
      if let first = bars.first?.open { bars[0].leading = first + bars[0].leading }
      // A short last bar is the other half of a pickup, as in print. An over-full one is still wrong.
      if bars.last?.isShort == true {
        diagnostics.removeAll {
          $0.code == DSLDiagnostic.Code.measureLength && $0.voice == voice.id && $0.measure == bars.count
        }
      }
      if !pendingDirectives.isEmpty, !bars.isEmpty { bars[bars.count - 1].after += pendingDirectives }
      return WrittenVoice(bars: bars, verses: verses, words: words, before: before)
    }

    /// A bar line at the start of bar `i` replaces a plain one before it; `:|` then `|:` share `::`.
    private mutating func mergeOpen(_ open: String, into i: Int) {
      switch bars[i - 1].close {
      case "|": bars[i - 1].close = open
      case ":|" where open == "|:": bars[i - 1].close = "::"
      case open: break
      default: bars[i].leading = open + bars[i].leading
      }
    }

    private mutating func walk(_ components: [any VoiceComponent], _ diagnostics: inout [DSLDiagnostic]) {
      for (i, component) in components.enumerated() {
        let endingNext = i + 1 < components.count && components[i + 1] is Ending
        switch component {
        case let measure as Measure:
          bars.append(writeMeasure(measure, &diagnostics))
        case let section as Repeat:
          let start = bars.count
          walk(section.components, &diagnostics)
          guard bars.count > start else { break }
          bars[start].openRepeat = true
          // Endings written inside: only one that is played again gets the end sign, and the music goes on after the last.
          let endings = section.components.compactMap { $0 as? Ending }
          let last = section.components.last is Ending ? endings.last : nil
          if last.map({ endings.count == 1 || $0.numbers.count > 1 || endingNext }) ?? !endingNext {
            closeRepeat(bars.count - 1)
          }
        case let ending as Ending:
          let start = bars.count
          walk(ending.components, &diagnostics)
          guard bars.count > start else { break }
          bars[start].leading = "[" + ending.numbers.map(String.init).joined(separator: ",") + " " + bars[start].leading
          if endingNext { closeRepeat(bars.count - 1) }
        case is SystemBreak:
          if !bars.isEmpty { bars[bars.count - 1].breakAfter = true }
        case let key as Key:
          if !isPercussion { self.key = key.value }
          pendingFields += "[K:\(ABCWriter.key(key.value))]"
        case let time as TimeSignature:
          meter = time.value
          if let problem = ABCWriter.problem(time.value) { diagnostics.append(problem) }
          pendingFields += "[M:\(ABCWriter.meter(time.value))]"
        case let tempo as Tempo:
          if let problem = ABCWriter.problem(tempo) { diagnostics.append(problem) }
          pendingFields += "[Q:\(ABCWriter.tempo(tempo))]"
        case let clef as Clef:
          pendingFields += "[K:clef=\(ABCWriter.clef(clef.value))]"
        case let lyrics as Lyrics:
          verses.append(ABCWriter.text(lyrics.text))
        case let text as Verses:
          words += text.text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map { ABCWriter.text($0) }
        case let accompaniment as Accompaniment:
          pendingDirectives += accompaniment.lines(eighths: ABCWriter.eighths(meter), inBody: true)
        case let text as TextBlock:
          endLine(with: text.lines)
        case let space as VerticalSpace:
          endLine(with: ["%%vskip \(ABCWriter.number(space.points))"])
        case is PageBreak:
          endLine(with: ["%%newpage"])
        case let system as StaffSystem:
          if !bars.isEmpty { bars[bars.count - 1].breakAfter = true }
          let outer = perLine
          perLine = system.barsPerLine ?? outer
          walk(system.components, &diagnostics)
          perLine = outer
          if !bars.isEmpty { bars[bars.count - 1].breakAfter = true }
        case let lowering as VoiceLowering:
          walk(lowering.lowered(), &diagnostics)
        default:
          diagnostics.append(ABCWriter.unsupported(component, voice: voice.id, measure: bars.count))
        }
      }
    }

    /// Ends the line after the last bar and puts `lines` between it and the next; before any bar, above the music.
    private mutating func endLine(with lines: [String]) {
      if bars.isEmpty {
        before += lines
      } else {
        bars[bars.count - 1].breakAfter = true
        bars[bars.count - 1].after += lines
      }
    }

    private mutating func closeRepeat(_ i: Int) {
      bars[i].close = bars[i].close == "|]" ? ":|]" : ":|"
    }

    private mutating func writeMeasure(_ measure: Measure, _ diagnostics: inout [DSLDiagnostic]) -> Bar {
      var components = measure.components
      var bar = Bar()
      if components.contains(where: { ($0 as? Barline)?.value == .dotted }) {
        diagnostics.append(DSLDiagnostic(
          severity: .warning, code: DSLDiagnostic.Code.dottedBarline,
          message: "a dotted bar line is drawn as a plain one (Docs/KNOWN-ABCJS-ISSUES.md)",
          voice: voice.id, measure: bars.count + 1))
      }
      if let first = components.first as? Barline {
        bar.open = ABCWriter.barline(first.value)
        components.removeFirst()
      }
      if let last = components.last as? Barline {
        bar.close = ABCWriter.barline(last.value)
        components.removeLast()
      }
      var writer = MeasureWriter(unit: unit, octave: measure.octave ?? voice.octave ?? ABCWriter.defaultOctave,
                                 meter: meter, voice: voice.id, measure: bars.count + 1,
                                 accidentals: BarAccidentals(key: key))
      writer.write(components)
      bar.body = writer.text
      bar.endMarks = writer.pending
      bar.syllables = writer.syllables
      bar.pitches = writer.sounded
      bar.duration = writer.position
      bar.leading = pendingFields + bar.leading
      pendingFields = ""
      bar.directives = pendingDirectives
      pendingDirectives = []
      bar.perLine = perLine
      diagnostics += writer.diagnostics
      let full = ABCWriter.barLength(meter)
      bar.isShort = writer.position < full
      // A short first bar is a pickup; an over-full one is still wrong.
      let pickup = bars.isEmpty && bar.isShort
      if writer.position != full, !writer.isMultiMeasureRest, !pickup, writer.position != .zero {
        diagnostics.append(DSLDiagnostic(
          severity: .warning, code: DSLDiagnostic.Code.measureLength,
          message: "the measure holds \(writer.position.num)/\(writer.position.den) of a whole note; the meter asks for \(full.num)/\(full.den)",
          voice: voice.id, measure: bars.count + 1))
      }
      return bar
    }
  }

  static func barLength(_ meter: Meter) -> Fraction {
    switch meter {
    case .commonTime: Fraction(1, 1)
    case .cutTime: Fraction(1, 1)
    case .fractional(let n, let d): Fraction(n, d)
    }
  }

  static func barline(_ model: BarlineModel) -> String {
    switch model {
    case .standard: "|"
    case .double: "||"
    case .final: "|]"
    case .thickThin: "[|"
    case .repeatStart: "|:"
    case .repeatEnd: ":|"
    case .repeatBoth: "::"
    case .doubleRepeatStart: "[|:"
    case .dotted: "|"  // abcts reads `.|` as a staccato on the next note; drawn plain, with a warning
    case .invisible: "[|]"
    }
  }
}
