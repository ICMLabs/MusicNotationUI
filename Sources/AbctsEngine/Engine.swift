// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import Foundation
import JavaScriptCore

/// How abcts draws and plays a tune. The open edition always runs abcts in `abcjs-strict`
/// so it draws and plays what abcjs 6.7.3 does; the mode is hard-wired in `Engine/entry.ts`, not an option.
package struct EngineOptions: Sendable, Hashable {
  /// Semitones. abcjs's `visualTranspose`: applied at parse time, so the drawing AND the sound move.
  package var transpose: Int
  /// Semitones for the sound alone (abcts `midiTranspose`); the drawing and the note timings do not move.
  /// As in abcjs, a `clef=perc` voice and the count-in clicks stay where they are; any other voice on the drum
  /// channel moves. The DSL has no way to write one.
  package var soundTranspose: Int
  /// Voices to play silently, by `V:` id (abcts `voicesOff`). A voice's overlays (`&`) go silent with it.
  package var silentVoices: [String]
  /// One bar of side-stick clicks before the music.
  package var countIn: Bool

  package init(transpose: Int = 0, soundTranspose: Int = 0, silentVoices: [String] = [], countIn: Bool = false) {
    self.transpose = transpose
    self.soundTranspose = soundTranspose
    self.silentVoices = silentVoices
    self.countIn = countIn
  }

  /// The options that change the drawing: the sound-only ones dropped, for layout caches.
  package var drawing: EngineOptions { EngineOptions(transpose: transpose) }

  var json: [String: Any] {
    ["transpose": transpose, "soundTranspose": soundTranspose, "silentVoices": silentVoices, "countIn": countIn]
  }
}

/// One drawn note or rest: its box in SVG user units, where it came from, and when it sounds.
package struct NoteBox: Sendable, Hashable, Codable {
  package var x, y, w, h: Double
  package var system, staff, voice: Int
  /// UTF-16 offsets into the ABC source (abcts's `startChar`/`endChar`).
  package var startChar, endChar: Int
  /// Every onset in milliseconds; a note inside a repeat sounds more than once.
  package var ms: [Double]
  /// The written duration at the tune's opening tempo.
  package var durationMs: Double
  package var rest: Bool

  package var rect: CGRect { CGRect(x: x, y: y, width: w, height: h) }
}

/// The vertical extent of one system, in SVG user units.
package struct SystemBand: Sendable, Hashable, Codable {
  package var top, bottom: Double
}

/// What one layout produced: the SVG and the geometry read from the same layout.
package struct Rendering: Sendable, Hashable, Codable {
  package var svg: String
  package var systems: [SystemBand]
  package var notes: [NoteBox]
  package var warnings: [String]
}

/// A sounding note from abcts's audio flattener. `start` and `duration` are in whole notes.
package struct NoteEvent: Sendable, Hashable, Codable {
  package var track: Int
  package var pitch: Int
  package var start: Double
  package var duration: Double
  package var volume: Double
  package var instrument: Int
}

package enum EngineError: Error, Equatable {
  case bundleMissing
  case javaScript(String)
  case badOutput
}

/// abcts running in one `JSContext`. Calls are synchronous and serialized by a lock, so exports can be
/// synchronous; views call from a background task (`ScoreLayout.make` is `@concurrent`).
package final class Engine: Sendable {
  /// The shared engine. Creating it evaluates the bundle (~10 ms on a Mac); call `warmUp()` early.
  package static let shared = Engine()

  // NSLock, not Mutex: Mutex needs macOS 15 / iOS 18. Every use of `context` holds `lock`.
  nonisolated(unsafe) private let context: JSContext
  private let lock = NSLock()
  /// Milliseconds spent evaluating the bundle, for the timing report.
  package let startupMs: Double

  package init() {
    let start = CFAbsoluteTimeGetCurrent()
    let context = JSContext()!
    context.name = "abcts"
    // abcts's only host dependency is `console`, on its debug paths.
    let log: @convention(block) (String) -> Void = { _ in }
    context.setObject(log, forKeyedSubscript: "__log" as NSString)
    context.evaluateScript("globalThis.console = {log: (...a) => __log(a.join(' ')), warn: (...a) => __log(a.join(' ')), error: (...a) => __log(a.join(' '))}")
    let measure: @convention(block) (String, Double, String, String, String) -> [Double] = { text, size, family, weight, style in
      let size = TextFont.size(text, TextFont.make(family, size: size, bold: weight == "bold", italic: style == "italic"))
      return [size.width, size.height]
    }
    context.setObject(measure, forKeyedSubscript: "__measureText" as NSString)
    if let url = Bundle.module.url(forResource: "abcts.min", withExtension: "js"),
       let source = try? String(contentsOf: url, encoding: .utf8) {
      context.evaluateScript(source, withSourceURL: url)
    }
    self.context = context
    startupMs = (CFAbsoluteTimeGetCurrent() - start) * 1000
  }

  /// A file shipped with the engine, by its whole name.
  static func resource(_ name: String) -> URL? { Bundle.module.url(forResource: name, withExtension: nil) }

  /// The abcts commit the bundle was built from.
  package static var engineVersion: String {
    guard let url = Bundle.module.url(forResource: "ENGINE-VERSION", withExtension: "txt") else { return "unknown" }
    return (try? String(contentsOf: url, encoding: .utf8)) ?? "unknown"
  }

  /// Renders a tiny tune once so the first real render does not pay for JIT-less cold paths.
  package func warmUp() {
    _ = try? render(abc: "X:1\nK:C\nC|", options: EngineOptions())
  }

  /// SVG plus system bands, note map and parser warnings, all from one layout.
  package func render(abc: String, options: EngineOptions = EngineOptions()) throws -> Rendering {
    // abcjs's tables know its own fonts only; text in any other is measured, or wide lyrics run together.
    try decode(Rendering.self, call("render", abc, options, measuresText: TextFont.isNamed(in: abc)))
  }

  package func svg(abc: String, options: EngineOptions = EngineOptions()) throws -> String {
    try render(abc: abc, options: options).svg
  }

  package func noteMap(abc: String, options: EngineOptions = EngineOptions()) throws -> [NoteBox] {
    try render(abc: abc, options: options).notes
  }

  /// A Standard MIDI File (format 1, 480 ticks per quarter).
  package func midi(abc: String, options: EngineOptions = EngineOptions()) throws -> Data {
    let prefix = "data:audio/midi,"
    let url = try call("midi", abc, options)
    guard url.hasPrefix(prefix) else { throw EngineError.badOutput }
    return Self.percentDecoded(url.dropFirst(prefix.count))
  }

  /// How much later the music starts with `options` than without: the count-in, in milliseconds.
  package func leadInMs(abc: String, options: EngineOptions) throws -> Double {
    guard let ms = Double(try call("leadInMs", abc, options)) else { throw EngineError.badOutput }
    return ms
  }

  package func events(abc: String, options: EngineOptions = EngineOptions()) throws -> [NoteEvent] {
    struct Events: Decodable { var notes: [NoteEvent] }
    return try decode(Events.self, call("events", abc, options)).notes
  }

  // MARK: - Bridge

  private func call(_ function: String, _ abc: String, _ options: EngineOptions, measuresText: Bool = false) throws -> String {
    try lock.withLock {
      guard let mne = context.objectForKeyedSubscript("MNE"), !mne.isUndefined else { throw EngineError.bundleMissing }
      context.exception = nil
      let result = mne.invokeMethod(function, withArguments: [abc, options.json.merging(["measuresText": measuresText]) { $1 }])
      if let exception = context.exception {
        context.exception = nil
        throw EngineError.javaScript(exception.toString() ?? "unknown JavaScript error")
      }
      guard let result, result.isString, let string = result.toString() else { throw EngineError.badOutput }
      return string
    }
  }

  private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
    try JSONDecoder().decode(type, from: Data(json.utf8))
  }

  /// abcjs's MIDI data URL escapes bytes as `%XX` and leaves printable ASCII bare.
  static func percentDecoded(_ s: Substring) -> Data {
    let bytes = Array(s.utf8)
    var out = Data(capacity: bytes.count)
    var i = 0
    while i < bytes.count {
      if bytes[i] == UInt8(ascii: "%"), i + 2 < bytes.count,
         let b = UInt8(String(decoding: bytes[i + 1...i + 2], as: UTF8.self), radix: 16) {
        out.append(b)
        i += 3
      } else {
        out.append(bytes[i])
        i += 1
      }
    }
    return out
  }
}
