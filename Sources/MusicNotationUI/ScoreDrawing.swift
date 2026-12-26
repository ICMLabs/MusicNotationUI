// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import CoreGraphics
import Foundation

/// abcjs's SVG (as abcts writes it in strict mode) reduced to draw calls: filled and stroked paths and text runs in
/// SVG user units, split into one tile per system so a long score draws only what is on screen.
///
/// Reads the vocabulary abcjs writes: `svg` (`width`/`height`, or a `viewBox`), `g` (`transform`, inherited `fill`,
/// `stroke` and `stroke-width`), `path` (`M m L l H h V v C c S s Q q Z z`), `use`, `rect`, `polygon`, and `text`
/// with its `tspan` lines. `style` and `title` carry no ink. Anything else is counted in `ignored` so a new
/// element type shows up in tests rather than vanishing.
package struct ScoreDrawing: @unchecked Sendable {  // CGPath is immutable once built.
  package struct TextRun: Hashable {
    package var string: String
    /// The baseline origin.
    package var origin: CGPoint
    /// The font family, as the SVG names it.
    package var family: String
    package var size: CGFloat
    package var bold: Bool
    package var italic: Bool
    /// 0 start, 0.5 middle, 1 end.
    package var anchor: CGFloat
  }

  package enum Item {
    case fill(CGPath)
    /// An outline drawn with a pen this wide (abcjs's hairpins, brace and bracket edges, tuplet lines).
    case stroke(CGPath, width: CGFloat)
    case text(TextRun)
  }

  package struct Tile {
    /// The tile's band of the page, full page width.
    package var rect: CGRect
    package var items: [Item]
  }

  package private(set) var viewBox: CGRect = .zero
  package private(set) var tiles: [Tile] = []
  package private(set) var ignored: [String: Int] = [:]
  /// Whether the SVG was read to its end; if not, part or all of the drawing is missing.
  package private(set) var isComplete = true

  package var itemCount: Int { tiles.reduce(0) { $0 + $1.items.count } }

  /// - Parameters:
  ///   - svg: The SVG document.
  ///   - systemTops: Where each system starts, in SVG units (the engine's system bands); one tile per system.
  ///     Empty draws the page as one tile.
  package init(svg: String, systemTops: [CGFloat] = []) {
    let reader = Reader()
    let parser = XMLParser(data: Data(Self.xmlSafe(svg).utf8))
    parser.delegate = reader
    let complete = parser.parse()
    viewBox = reader.viewBox
    ignored = reader.ignored
    isComplete = complete
    if !complete { ignored["xml-error", default: 0] += 1 }  // the rest of the drawing is missing
    tiles = Self.tile(reader.items, viewBox: viewBox, systemTops: systemTops)
  }

  /// The three ways abcjs's SVG isn't XML, put right; `XMLParser` stops at each. It writes an empty lyric syllable
  /// (`*`) as the HTML entity `&nbsp;`, which XML doesn't define (the numeric form is the same character), it writes the
  /// title's double quotes as they are inside `aria-label="…"`, and it keeps control characters, which XML forbids.
  package static func xmlSafe(_ svg: String) -> String {
    var svg = svg.replacingOccurrences(of: "&nbsp;", with: "&#160;")
    svg.unicodeScalars.removeAll { scalar in
      switch scalar.value {
      case 0x9, 0xA, 0xD: false
      case 0..<0x20, 0xFFFE, 0xFFFF: true
      default: false
      }
    }
    // The label ends at the last `" width="` of the root tag, and a title's own `<` is escaped, so the tag ends at the next.
    if let label = svg.range(of: "aria-label=\""),
       let tag = svg[label.upperBound...].firstIndex(of: "<"),
       let end = svg.range(of: "\" width=\"", options: .backwards, range: label.upperBound..<tag) {
      let value = label.upperBound..<end.lowerBound
      svg.replaceSubrange(value, with: svg[value].replacingOccurrences(of: "\"", with: "&quot;"))
    }
    return svg
  }

  /// Bands run from one system's top to the next; each item goes to the band holding its middle.
  private static func tile(_ items: [Item], viewBox: CGRect, systemTops: [CGFloat]) -> [Tile] {
    var edges = systemTops.dropFirst().filter { $0 > viewBox.minY && $0 < viewBox.maxY }
    edges.insert(viewBox.minY, at: 0)
    edges.append(viewBox.maxY)
    var tiles = zip(edges, edges.dropFirst()).map {
      Tile(rect: CGRect(x: viewBox.minX, y: $0, width: viewBox.width, height: $1 - $0), items: [])
    }
    guard !tiles.isEmpty else { return [] }
    for item in items {
      let mid: CGFloat
      switch item {
      case .fill(let path), .stroke(let path, _): mid = path.boundingBoxOfPath.midY
      case .text(let run): mid = run.origin.y
      }
      let index = tiles.lastIndex { $0.rect.minY <= mid } ?? 0
      tiles[index].items.append(item)
    }
    return tiles
  }

  /// The SVG presentation attributes that inherit down the tree.
  private struct Paint {
    var transform = CGAffineTransform.identity
    /// `false` is `none`. SVG's initial fill is black, i.e. ink.
    var fill: Bool = true
    var stroke: Bool = false
    var strokeWidth: CGFloat = 1

    func applying(_ a: [String: String]) -> Paint {
      var p = self
      p.transform = ScoreDrawing.transform(a["transform"]).concatenating(transform)
      if let f = a["fill"] { p.fill = f != "none" && f != "transparent" }
      if let s = a["stroke"] { p.stroke = s != "none" && s != "transparent" }
      if let w = a["stroke-width"].flatMap(Double.init) { p.strokeWidth = CGFloat(w) }
      return p
    }
  }

  private final class Reader: NSObject, XMLParserDelegate {
    var viewBox = CGRect.zero
    var items: [Item] = []
    var ignored: [String: Int] = [:]
    private var defs: [String: CGPath] = [:]
    private var stack: [Paint] = [Paint()]
    private var defsDepth = 0
    /// Inside `style` or `title`: text there is not ink.
    private var silentDepth = 0
    private var text: (attributes: [String: String], paint: Paint, x: CGFloat, y: CGFloat)?
    private var line: (x: CGFloat, y: CGFloat, buffer: String)?

    private func emit(_ path: CGPath, _ paint: Paint) {
      guard let placed = path.copy(using: [paint.transform]) else { return }
      if paint.fill { items.append(.fill(placed)) }
      if paint.stroke { items.append(.stroke(placed, width: paint.strokeWidth * Swift.abs(paint.transform.a == 0 ? 1 : paint.transform.a))) }
    }

    func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?,
                qualifiedName: String?, attributes a: [String: String] = [:]) {
      let paint = (stack.last ?? Paint()).applying(a)
      func number(_ key: String) -> CGFloat { CGFloat(Double(a[key] ?? "") ?? 0) }
      switch name {
      case "svg":
        let v = (a["viewBox"] ?? "").split(whereSeparator: { $0 == " " || $0 == "," }).compactMap { Double($0) }
        if viewBox == .zero {
          if v.count == 4 { viewBox = CGRect(x: v[0], y: v[1], width: v[2], height: v[3]) }
          else { viewBox = CGRect(x: 0, y: 0, width: number("width"), height: number("height")) }
        }
        stack.append(paint)
      case "g":
        stack.append(paint)
      case "defs":
        defsDepth += 1
      case "style", "title":
        silentDepth += 1
      case "path":
        let path = ScoreDrawing.path(a["d"] ?? "")
        if defsDepth > 0 {
          if let id = a["id"] { defs[id] = path }
        } else {
          emit(path, paint)
        }
      case "use":
        let id = String((a["href"] ?? a["xlink:href"] ?? "").dropFirst())
        var at = paint
        at.transform = CGAffineTransform(translationX: number("x"), y: number("y")).concatenating(paint.transform)
        if let glyph = defs[id] { emit(glyph, at) } else { ignored["use without def", default: 0] += 1 }
      case "rect":
        emit(CGPath(rect: CGRect(x: number("x"), y: number("y"), width: number("width"), height: number("height")),
                    transform: nil), paint)
      case "polygon":
        let n = (a["points"] ?? "").split(whereSeparator: { $0 == " " || $0 == "," }).compactMap { Double($0) }
        let polygon = CGMutablePath()
        polygon.addLines(between: stride(from: 0, to: n.count - 1, by: 2).map { CGPoint(x: n[$0], y: n[$0 + 1]) })
        polygon.closeSubpath()
        emit(polygon, paint)
      case "text":
        let x = number("x"), y = number("y")
        text = (a, paint, x, y)
        line = (x, y, "")
      case "tspan":
        guard let t = text else { ignored[name, default: 0] += 1; return }
        flushLine()
        let size = CGFloat(Double(t.attributes["font-size"] ?? "") ?? ScoreDrawing.defaultFontSize)
        let previous = line ?? (t.x, t.y, "")
        // abcjs writes each line as `<tspan x=… dy="1.2em">`: x absolute, y relative to the line before.
        var y = a["y"].flatMap(Double.init).map { CGFloat($0) } ?? previous.y
        if let dy = a["dy"] {
          let value = CGFloat(Double(dy.replacingOccurrences(of: "em", with: "")) ?? 0)
          y += dy.hasSuffix("em") ? value * size : value
        }
        line = (a["x"].flatMap(Double.init).map { CGFloat($0) } ?? previous.x, y, "")
      default:
        ignored[name, default: 0] += 1
      }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
      if silentDepth == 0, text != nil { line?.buffer += string }
    }

    /// The current line of the open `text` as a run, if it holds anything.
    private func flushLine() {
      guard let t = text, let l = line, !l.buffer.isEmpty else { return }
      let a = t.attributes
      let anchor: CGFloat = a["text-anchor"] == "middle" ? 0.5 : a["text-anchor"] == "end" ? 1 : 0
      items.append(.text(TextRun(
        string: l.buffer, origin: CGPoint(x: l.x, y: l.y).applying(t.paint.transform),
        family: a["font-family"] ?? "serif",
        size: CGFloat(Double(a["font-size"] ?? "") ?? ScoreDrawing.defaultFontSize)
          * Swift.abs(t.paint.transform.a == 0 ? 1 : t.paint.transform.a),
        bold: a["font-weight"] == "bold", italic: a["font-style"] == "italic", anchor: anchor)))
      line?.buffer = ""
    }

    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
      switch name {
      case "defs": defsDepth -= 1
      case "style", "title": silentDepth -= 1
      case "g", "svg": stack.removeLast()
      case "tspan": flushLine()
      case "text":
        flushLine()
        text = nil
        line = nil
      default: break
      }
    }
  }

  /// The font size of a `text` without a `font-size`: SVG's initial value is CSS `medium`, 16 px, but abcjs always
  /// writes one, so this only covers a text that lost it (12, as the drawing has always used).
  static let defaultFontSize = 12.0

  /// SVG `transform`: `translate()` and `scale()`, the only two abcts writes.
  static func transform(_ s: String?) -> CGAffineTransform {
    guard let s else { return .identity }
    var result = CGAffineTransform.identity
    for m in s.matches(of: /(translate|scale)\(([^)]*)\)/) {
      let v = m.2.split(whereSeparator: { $0 == "," || $0 == " " }).compactMap { Double($0) }
      guard let first = v.first else { continue }
      let op = m.1 == "translate"
        ? CGAffineTransform(translationX: first, y: v.count > 1 ? v[1] : 0)
        : CGAffineTransform(scaleX: first, y: v.count > 1 ? v[1] : first)
      result = op.concatenating(result)  // the rightmost function applies first
    }
    return result
  }

  /// SVG path data for the commands abcjs writes. Stops at the first malformed number.
  static func path(_ d: String) -> CGPath {
    let path = CGMutablePath()
    let u = Array(d.utf8)
    var i = 0, command: UInt8 = UInt8(ascii: "M")
    var current = CGPoint.zero, start = CGPoint.zero
    /// The last cubic's second control point, which a following `s` mirrors.
    var lastControl: CGPoint?

    let separators = Set(" ,\n\t".utf8)
    func skipSeparators() { while i < u.count, separators.contains(u[i]) { i += 1 } }
    func isDigit(_ byte: UInt8) -> Bool { (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(byte) }
    func number() -> CGFloat? {
      skipSeparators()
      var j = i
      if j < u.count, u[j] == UInt8(ascii: "-") || u[j] == UInt8(ascii: "+") { j += 1 }
      while j < u.count, isDigit(u[j]) || u[j] == UInt8(ascii: ".") { j += 1 }
      if j < u.count, u[j] == UInt8(ascii: "e") || u[j] == UInt8(ascii: "E") {
        j += 1
        if j < u.count, u[j] == UInt8(ascii: "-") || u[j] == UInt8(ascii: "+") { j += 1 }
        while j < u.count, isDigit(u[j]) { j += 1 }
      }
      guard j > i, let v = Double(String(decoding: u[i..<j], as: UTF8.self)) else { return nil }
      i = j
      return CGFloat(v)
    }

    while true {
      skipSeparators()
      guard i < u.count else { break }
      let c = u[i]
      if (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(c) || (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(c) {
        command = c
        i += 1
        if c == UInt8(ascii: "Z") || c == UInt8(ascii: "z") {
          path.closeSubpath()
          current = start
          continue
        }
      }
      let relative = command >= UInt8(ascii: "a")
      let previousControl = lastControl
      lastControl = nil
      func point() -> CGPoint? {
        guard let x = number(), let y = number() else { return nil }
        return relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
      }
      switch command | 0x20 {  // lowercase
      case UInt8(ascii: "m"):
        guard let p = point() else { return path }
        path.move(to: p)
        current = p; start = p
        command = relative ? UInt8(ascii: "l") : UInt8(ascii: "L")  // implicit lineto after a moveto
      case UInt8(ascii: "l"):
        guard let p = point() else { return path }
        path.addLine(to: p)
        current = p
      case UInt8(ascii: "h"):
        guard let x = number() else { return path }
        current.x = relative ? current.x + x : x
        path.addLine(to: current)
      case UInt8(ascii: "v"):
        guard let y = number() else { return path }
        current.y = relative ? current.y + y : y
        path.addLine(to: current)
      case UInt8(ascii: "c"):
        // All three points are relative to the segment's START, so read them before moving.
        guard let c1 = point(), let c2 = point(), let p = point() else { return path }
        path.addCurve(to: p, control1: c1, control2: c2)
        current = p
        lastControl = c2
      case UInt8(ascii: "s"):
        // The first control point mirrors the previous curve's second one about the start.
        let c1 = previousControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
        guard let c2 = point(), let p = point() else { return path }
        path.addCurve(to: p, control1: c1, control2: c2)
        current = p
        lastControl = c2
      case UInt8(ascii: "q"):
        guard let c = point(), let p = point() else { return path }
        path.addQuadCurve(to: p, control: c)
        current = p
      default:
        return path
      }
    }
    return path
  }
}
