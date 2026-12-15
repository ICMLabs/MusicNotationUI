// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Lab (Open): a Mac showcase of what the open edition does. Each page builds its music with the DSL and shows that
// Swift beside the result.
//   swift run MusicNotationDemo                    opens the window
//   swift run MusicNotationDemo --png-dir DIR      writes a PNG of every page into DIR and exits
#if os(macOS)
import AppKit
import MusicNotationEngine
import MusicNotationUI
import SwiftUI

@main
struct LabApp: App {
  init() {
    let args = CommandLine.arguments
    if let i = args.firstIndex(of: "--png-dir"), i + 1 < args.count {
      LabSnapshots.write(to: URL(fileURLWithPath: args[i + 1], isDirectory: true))
      exit(0)
    }
    NSApplication.shared.setActivationPolicy(.regular)
  }

  var body: some Scene {
    WindowGroup("Lab (Open)") {
      LabRoot().frame(minWidth: 1280, minHeight: 640)
    }
    .defaultSize(width: 1440, height: 900)
  }
}

struct LabRoot: View {
  @State private var selection: String? = LabPage.all.first?.id

  var body: some View {
    NavigationSplitView {
      List(LabPage.all, selection: $selection) { page in
        Text(page.title).tag(page.id)
      }
      .navigationSplitViewColumnWidth(min: 200, ideal: 230)
    } detail: {
      // The page scrolls as a whole. A page taller than the window, or a code column that scrolls on its own,
      // leaves NavigationSplitView's detail column blank.
      if let page = LabPage.all.first(where: { $0.id == selection }) {
        ScrollView { LabPageView(page: page) }
      }
    }
  }
}

/// Writes a picture of each page. Scores are laid out first, because `ImageRenderer` doesn't wait for `.task`.
@MainActor
enum LabSnapshots {
  static func write(to folder: URL) {
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    for (index, page) in LabPage.all.enumerated() {
      for score in page.scores { LabScore.preload(score.abc) }
      let view = LabPageView(page: page)
        .frame(width: 1400)
        .background(Color.white)
        .environment(\.colorScheme, .light)
      let renderer = ImageRenderer(content: view)
      renderer.scale = 1.5
      let url = folder.appendingPathComponent(String(format: "%02d-%@.png", index + 1, page.id))
      guard let image = renderer.cgImage,
            let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
        print("could not draw \(page.id)")
        continue
      }
      try? data.write(to: url)
      print("wrote \(url.path)")
    }
  }
}
#else
@main
enum LabApp {
  static func main() {}
}
#endif
