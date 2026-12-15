// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import Foundation
import MusicNotationEngine
import MusicNotationUI
import SwiftUI

/// One page of the Lab: a title, a line about it, the scores it draws and its content.
///
/// The Swift shown beside the page is read from the page's own file, between the `// sample:begin` and
/// `// sample:end` lines, so it is the code that runs. shortcut: the file is read from the checkout, so a copy of
/// the built app without the sources shows no code; embed the text as a resource if the Lab is ever shipped.
struct LabPage: Identifiable {
  let id: String
  let title: String
  let summary: String
  let file: String
  /// The scores the page draws, so snapshots can lay them out first.
  let scores: [Score]
  let content: @MainActor () -> AnyView

  static let all: [LabPage] = [.notes, .staves, .repeats, .marks, .helpers, .playback, .export]

  /// The sample's source text, its common indent removed.
  var source: String {
    guard let text = try? String(contentsOfFile: file, encoding: .utf8) else { return "// Source not found: \(file)" }
    let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
    guard let start = lines.firstIndex(where: { $0.contains("// sample:begin") }),
          let end = lines.firstIndex(where: { $0.contains("// sample:end") }), start < end else { return text }
    let body = lines[(start + 1)..<end]
    let indent = body.filter { !$0.allSatisfy(\.isWhitespace) }.map { $0.prefix(while: { $0 == " " }).count }.min() ?? 0
    return body.map { String($0.dropFirst(min(indent, $0.count))) }.joined(separator: "\n")
  }
}

struct LabPageView: View {
  let page: LabPage
  var snapshot = false

  var body: some View {
    HStack(alignment: .top, spacing: 0) {
      VStack(alignment: .leading, spacing: 12) {
        Text(page.title).font(.title2.bold())
        Text(page.summary).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        page.content()
      }
      .padding(20)
      .frame(maxWidth: .infinity, alignment: .topLeading)
      Divider()
      Group {
        if snapshot {
          code.fixedSize(horizontal: false, vertical: true)
        } else {
          ScrollView([.vertical, .horizontal]) { code.fixedSize() }
        }
      }
      .frame(width: 600, alignment: .topLeading)
      .background(Color.secondary.opacity(0.06))
    }
  }

  private var code: some View {
    Text(page.source)
      .font(.system(size: 11.5, design: .monospaced))
      .textSelection(.enabled)
      .padding(16)
  }
}

/// A score on a page. In the window it is the package's `ScoreView`; for a snapshot it draws a layout made ahead.
struct LabScore: View {
  let abc: String
  var highlighted: [NoteBox] = []

  init(_ score: Score, highlighted: [NoteBox] = []) {
    abc = score.abc
    self.highlighted = highlighted
  }

  @MainActor static var preloaded: [String: ScoreLayout] = [:]

  /// Lays out `abc` and keeps it for snapshots.
  @MainActor static func preload(_ abc: String) {
    let semaphore = DispatchSemaphore(value: 0)
    // A class box, not a captured var: Swift 6.2 rejects sending a closure that mutates a local.
    final class Box: @unchecked Sendable { var layout: ScoreLayout? }
    let box = Box()
    Task.detached {
      box.layout = try? await ScoreLayout.make(abc: abc)
      semaphore.signal()
    }
    semaphore.wait()
    preloaded[abc] = box.layout
  }

  var body: some View {
    if let layout = Self.preloaded[abc] {
      ScoreTiles(drawing: layout.drawing, highlighted: highlighted, lazy: false)
    } else {
      ScoreView(abc: abc, highlighted: highlighted)
    }
  }
}
#endif
