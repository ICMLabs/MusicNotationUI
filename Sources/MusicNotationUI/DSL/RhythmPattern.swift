// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// A rhythm with no pitches: lengths, rests, ties and tuplets. Give it pitches with ``notes(_:)-(Pitch...)``.
///
/// ```swift
/// let clave: RhythmPattern = "q. q. q | r q q r"
/// Measure { clave.notes(.c4, .e4, .g4) }
/// ```
///
/// The text form, tokens separated by spaces:
///
/// | Token | Means |
/// |---|---|
/// | `w` `h` `q` `e` `s` | a whole, half, quarter, eighth or sixteenth note |
/// | `q.` `h..` | dotted, double-dotted |
/// | `r`, `re`, `rh.` | a rest: a quarter, or of the length after it |
/// | `h-` | tied to the next note, which sounds on as part of it |
/// | `3(e e e)` | a tuplet: 2 in 3, 3 in 2, 4 in 3, 6 in 2, 8 in 3, others in 2 |
/// | `\|` | a bar line |
///
/// Bar lines are left to the measure: in a ``Measure`` a pattern's notes follow one another without them. Text that
/// can't be read is listed in ``problems`` and reported in ``Score/diagnostics`` where the pattern is used.
public struct RhythmPattern: Sendable, Hashable, ExpressibleByStringLiteral {
  /// One step of a pattern.
  public enum Element: Sendable, Hashable {
    /// A hit of this length; `tied` holds it into the next note, which takes no pitch of its own.
    case note(NoteLength, tied: Bool = false)
    /// A rest of this length.
    case rest(NoteLength)
    /// `count` notes in the time ABC gives that count.
    case tuplet(Int, [Element])
    /// A bar line.
    case bar

    public static let whole = Element.note(.whole)
    public static let half = Element.note(.half)
    public static let quarter = Element.note(.quarter)
    public static let eighth = Element.note(.eighth)
    public static let sixteenth = Element.note(.sixteenth)
    public static let dottedQuarter = Element.note(.dottedQuarter)
  }

  /// The steps, in order.
  public let elements: [Element]
  /// What couldn't be read in the text form; empty for a clean pattern.
  public let problems: [String]

  /// A pattern built in code: `RhythmPattern([.quarter, .eighth, .rest(.eighth)])`.
  public init(_ elements: [Element]) {
    self.elements = elements
    problems = []
  }

  /// A pattern read from its text form.
  public init(_ text: String) {
    var reader = Reader(text)
    elements = reader.elements(until: nil)
    problems = reader.problems
  }

  public init(stringLiteral text: String) { self.init(text) }

  /// Quarter notes filling a 4/4 bar.
  public static let quarters = RhythmPattern([.quarter, .quarter, .quarter, .quarter])
  /// Eighth notes filling a 4/4 bar.
  public static let eighths = RhythmPattern(Array(repeating: .eighth, count: 8))

  /// How many pitches the pattern takes: its hits, not counting rests or notes tied from the one before.
  public var hits: Int { Self.hits(elements, tiedIn: false).count }

  private static func hits(_ elements: [Element], tiedIn: Bool) -> (count: Int, tiedOut: Bool) {
    var count = 0, tied = tiedIn
    for element in elements {
      switch element {
      case .note(_, let tiedOn):
        if !tied { count += 1 }
        tied = tiedOn
      case .rest: tied = false
      case .tuplet(_, let inner):
        let result = hits(inner, tiedIn: tied)
        count += result.count
        tied = result.tiedOut
      case .bar: break
      }
    }
    return (count, tied)
  }

  /// The pattern's notes, its hits taking `pitches` in turn (from the first again when they run out):
  /// `clave.notes(.c4, .e4, .g4)`.
  /// - Parameter pitches: The pitches for the hits, in order.
  /// - Returns: The notes, rests and tuplets the pattern makes, to put in a ``Measure``.
  public func notes(_ pitches: Pitch...) -> RhythmicNotes { notes(pitches) }

  /// The pattern's notes, its hits taking `pitches` in turn: `clave.notes(Scale(.g, .major).pitches)`.
  /// - Parameter pitches: The pitches for the hits, in order.
  /// - Returns: The notes, rests and tuplets the pattern makes, to put in a ``Measure``.
  public func notes(_ pitches: some Sequence<Pitch>) -> RhythmicNotes { filled(with: pitches.map { Note($0) }) }

  /// The notes and rests for `notes` (only their pitches are used).
  func filled(with notes: [Note]) -> RhythmicNotes {
    var next = 0, previous: Note?
    var extra: [String] = []
    if notes.count > hits {
      extra.append("\(notes.count) pitches for \(hits) hits; the last \(notes.count - hits) left out")
    }
    func build(_ elements: [Element]) -> [any MeasureComponent] {
      elements.compactMap { element -> (any MeasureComponent)? in
        switch element {
        case .note(let length, let tied):
          let note: Note
          if let held = previous {
            note = held
          } else if notes.isEmpty {
            note = Note(.b)
          } else {
            note = notes[next % notes.count]
            next += 1
          }
          var written = Note(note.step, length, accidental: note.accidental, octave: note.scientificOctave)
          written.octaveShift = note.octaveShift
          previous = tied ? note : nil
          return tied ? written.tied() : written
        case .rest(let length):
          previous = nil
          return Rest(length)
        case .tuplet(let count, let inner):
          return Tuplet(count, inTimeOf: Self.inTimeOf(count)) { build(inner) }
        case .bar:
          return nil
        }
      }
    }
    return RhythmicNotes(components: build(elements), problems: problems + extra)
  }

  /// The time ABC 2.1 gives `count` notes of a tuplet: 2 in 3, 3 in 2, 4 in 3, 6 in 2, 8 in 3, others in 2.
  static func inTimeOf(_ count: Int) -> Int {
    switch count {
    case 2, 4, 8: 3
    default: 2
    }
  }

  /// Reads the text form, collecting problems instead of failing.
  private struct Reader {
    var tokens: [Substring]
    var index = 0
    var problems: [String] = []

    init(_ text: String) {
      var spaced = text
      for mark in ["(", ")", "|"] { spaced = spaced.replacingOccurrences(of: mark, with: " \(mark) ") }
      tokens = spaced.split(whereSeparator: \.isWhitespace)
    }

    mutating func elements(until close: Substring?) -> [Element] {
      var out: [Element] = []
      while index < tokens.count {
        let token = tokens[index]
        index += 1
        if token == close { return out }
        if token == "|" { out.append(.bar); continue }
        if token == ")" { problems.append("a \")\" with no \"(\" before it"); continue }
        if index < tokens.count, tokens[index] == "(", let count = Int(token), count > 1 {
          index += 1
          out.append(.tuplet(count, elements(until: ")")))
          continue
        }
        if let element = Self.element(token) { out.append(element) } else { problems.append("can't read \"\(token)\"") }
      }
      if close != nil { problems.append("a \"(\" with no \")\" after it") }
      return out
    }

    /// `q`, `h.`, `e-`, `r`, `re.`.
    static func element(_ token: Substring) -> Element? {
      var text = token
      let rest = text.first == "r"
      if rest { text = text.dropFirst() }
      let tied = text.last == "-"
      if tied { text = text.dropLast() }
      let dots = text.reversed().prefix { $0 == "." }.count
      text = text.dropLast(dots)
      guard dots <= 3 else { return nil }
      let base: (Int, Int)
      switch text {
      case "w": base = (1, 1)
      case "h": base = (1, 2)
      case "q": base = (1, 4)
      case "" where rest: base = (1, 4)
      case "e": base = (1, 8)
      case "s": base = (1, 16)
      default: return nil
      }
      // Each dot adds half the value before it: n dots make (2^(n+1) - 1) / 2^n.
      let scale = 1 << dots
      let length = NoteLength.custom(base.0 * (2 * scale - 1), base.1 * scale)
      if rest { return tied ? nil : .rest(length) }
      return .note(length, tied: tied)
    }
  }
}

/// A ``RhythmPattern`` filled with pitches: the notes, rests and tuplets it makes. Put it in a ``Measure``.
///
/// It takes the note modifiers as a ``Notes`` run does: `clave.notes(.c4, .e4).staccato().f` puts a staccato on
/// every note, the dynamic on the first, a tie on the last.
public struct RhythmicNotes: MeasureComponent {
  let components: [any MeasureComponent]
  let problems: [String]
  var marks: [NoteMark] = []
}

extension RhythmicNotes: MeasureLowering, NoteMarkable {
  @_documentation(visibility: internal)
  public func marked(_ mark: NoteMark) -> RhythmicNotes {
    var copy = self
    copy.marks.add(mark)
    return copy
  }

  func lowered() -> [any MeasureComponent] {
    var out = components
    var count = 0
    _ = NoteMapping.map(out) { count += 1; return $0 }
    for mark in marks where count > 0 {
      var index = 0
      out = NoteMapping.map(out) { note in
        defer { index += 1 }
        switch mark.kind {
        case .decoration: return note.taking(mark, over: note.marks)
        case .tie: return index == count - 1 ? note.taking(mark, over: note.marks) : note
        default: return index == 0 ? note.taking(mark, over: note.marks) : note
        }
      }
    }
    return out
  }
}
