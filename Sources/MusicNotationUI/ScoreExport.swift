// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import CoreGraphics
import CoreText
import Foundation
import MusicNotationEngine

/// How a score is drawn. The open edition has one option, the transposition.
public struct RenderOptions: Sendable {
  /// Semitones to move the music by, drawing and sound together: `2` draws G major as A major and plays it a
  /// tone higher. `nil` or 0 leaves it as written.
  public var visualTranspose: Int?

  public init() {}

  var engine: EngineOptions { EngineOptions(transpose: visualTranspose ?? 0) }
}

public extension Score {
  /// The score as an SVG document (well-formed XML), as the view draws it. Empty if the engine fails.
  func toSVG(options: RenderOptions = RenderOptions()) -> String {
    (try? Engine.shared.svg(abc: abc, options: options.engine)).map(ScoreDrawing.xmlSafe) ?? ""
  }

  /// The score as a Standard MIDI File (format 1, 480 ticks per quarter), as the player plays it.
  func toMIDI() throws -> Data {
    try Engine.shared.midi(abc: abc)
  }

  /// The score as a one-page vector PDF the size of the drawing, ink in black. `nil` if the engine fails.
  func toPDF(options: RenderOptions = RenderOptions()) -> Data? {
    let svg = toSVG(options: options)
    return svg.isEmpty ? nil : ScoreExport.pdf(ScoreDrawing(svg: svg))
  }
}

/// SVG, MIDI and PDF from ABC text, for the package's own use.
package enum ScoreExport {
  package static func svg(abc: String, options: EngineOptions = EngineOptions()) throws -> String {
    try Engine.shared.svg(abc: abc, options: options)
  }

  package static func midi(abc: String, options: EngineOptions = EngineOptions()) throws -> Data {
    try Engine.shared.midi(abc: abc, options: options)
  }

  package static func pdf(abc: String, options: EngineOptions = EngineOptions()) throws -> Data {
    pdf(ScoreDrawing(svg: try Engine.shared.svg(abc: abc, options: options)))
  }

  /// One page the size of the drawing: the paths filled and the text set with Core Text.
  package static func pdf(_ drawing: ScoreDrawing) -> Data {
    let data = NSMutableData()
    var box = CGRect(origin: .zero, size: drawing.viewBox.size)
    guard let consumer = CGDataConsumer(data: data as CFMutableData),
          let pdf = CGContext(consumer: consumer, mediaBox: &box, nil) else { return Data() }
    pdf.beginPDFPage(nil)
    // SVG runs y down from the view box's corner; PDF runs y up from the page's.
    pdf.translateBy(x: 0, y: box.height)
    pdf.scaleBy(x: 1, y: -1)
    pdf.translateBy(x: -drawing.viewBox.minX, y: -drawing.viewBox.minY)
    pdf.setFillColor(CGColor(gray: 0, alpha: 1))
    for item in drawing.tiles.flatMap(\.items) {
      switch item {
      case .fill(let path):
        pdf.addPath(path)
        pdf.fillPath()
      case .stroke(let path, let width):
        pdf.addPath(path)
        pdf.setLineWidth(width)
        pdf.setStrokeColor(CGColor(gray: 0, alpha: 1))
        pdf.strokePath()
      case .text(let run):
        draw(run, in: pdf)
      }
    }
    pdf.endPDFPage()
    pdf.closePDF()
    return data as Data
  }

  private static func draw(_ run: ScoreDrawing.TextRun, in context: CGContext) {
    var traits: CTFontSymbolicTraits = []
    if run.bold { traits.insert(.traitBold) }
    if run.italic { traits.insert(.traitItalic) }
    let base = CTFontCreateWithName((run.serif ? "Times New Roman" : "Helvetica") as CFString, run.size, nil)
    let font = CTFontCreateCopyWithSymbolicTraits(base, run.size, nil, traits, traits) ?? base
    let text = NSAttributedString(string: run.string, attributes: [
      NSAttributedString.Key(kCTFontAttributeName as String): font,
      NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true,
    ])
    let line = CTLineCreateWithAttributedString(text)
    let width = CTLineGetTypographicBounds(line, nil, nil, nil)
    context.saveGState()
    context.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
    context.textPosition = CGPoint(x: run.origin.x - run.anchor * width, y: run.origin.y)
    CTLineDraw(line, context)
    context.restoreGState()
  }
}
