// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import AppKit
import MusicNotationUI
import SwiftUI
import UniformTypeIdentifiers

extension LabPage {
  static let export = LabPage(
    id: "export", title: "Export",
    summary: "The same score as SVG, a Standard MIDI File and a vector PDF.",
    file: #filePath, scores: [exportScore]) { AnyView(ExportSample()) }
}

// sample:begin
let exportScore = Score {
  Title("Export me"); Key(.dMajor); TimeSignature(4, 4)
  Voice("1") {
    Measure { Note(.d); Note(.f); Note(.a); Note(.d, octave: 5) }
    Measure { Note(.c5.sharp).half; Note(.a).half }
    Measure { Note(.d, octave: 5).whole }
  }
}

struct ExportSample: View {
  var body: some View {
    let svg = Data(exportScore.toSVG().utf8)
    let midi = (try? exportScore.toMIDI()) ?? Data()
    let pdf = exportScore.toPDF() ?? Data()
    VStack(alignment: .leading, spacing: 12) {
      LabScore(exportScore)
      HStack {
        Button("Save SVG…") { save(svg, as: .svg) }
        Button("Save MIDI…") { save(midi, as: .midi) }
        Button("Save PDF…") { save(pdf, as: .pdf) }
      }
      Text("SVG \(svg.count) bytes, MIDI \(midi.count) bytes, PDF \(pdf.count) bytes").foregroundStyle(.secondary)
    }
  }

  private func save(_ data: Data, as type: UTType) {
    let panel = NSSavePanel()
    panel.allowedContentTypes = [type]
    panel.nameFieldStringValue = "Export me"
    if panel.runModal() == .OK, let url = panel.url { try? data.write(to: url) }
  }
}
// sample:end
#endif
