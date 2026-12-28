// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import AbctsEngine
import SwiftUI

/// A laid-out tune ready to draw: abcts's rendering plus its SVG parsed into paths.
package struct ScoreLayout: Sendable {
  package var rendering: Rendering
  package var drawing: ScoreDrawing

  /// Renders on the engine actor, then parses the SVG off the main actor. Cached by input.
  @concurrent
  package static func make(abc: String, options: EngineOptions = EngineOptions()) async throws -> ScoreLayout {
    let key = LayoutCache.Key(abc: abc, options: options)
    if let hit = await LayoutCache.shared.value(for: key) { return hit }
    let rendering = try Engine.shared.render(abc: abc, options: options)
    let drawing = ScoreDrawing(svg: rendering.svg, systemTops: rendering.systems.map { CGFloat($0.top) })
    guard drawing.isComplete else { throw EngineError.badOutput }
    let layout = ScoreLayout(rendering: rendering, drawing: drawing)
    await LayoutCache.shared.store(layout, for: key)
    return layout
  }
}

/// Recently drawn tunes, so a view that re-appears does not re-render or re-parse.
actor LayoutCache {
  struct Key: Hashable { var abc: String; var options: EngineOptions }
  static let shared = LayoutCache()
  /// Enough for a list of tunes scrolling past; a tunebook view would want an LRU.
  private static let limit = 32
  private var entries: [Key: ScoreLayout] = [:]

  func value(for key: Key) -> ScoreLayout? { entries[key] }
  func store(_ layout: ScoreLayout, for key: Key) {
    if entries.count >= Self.limit { entries.removeAll() }  // shortcut: flush instead of LRU; upgrade for tunebooks
    entries[key] = layout
  }
}

/// Shows a score, fit to the available width.
///
/// ```swift
/// ScoreView {
///     Title("Scale"); Key(.dMajor)
///     Voice("1") { Measure { Note(.d); Note(.e); Note(.f); Note(.g) } }
/// }
/// ```
///
/// Each system (line of music) is drawn in its own `Canvas`, in the foreground style, so it follows dark mode and
/// `.foregroundStyle(_:)`. VoiceOver reads it as "Sheet music: <title>".
public struct ScoreView: View {
  private let abc: String
  private let options: EngineOptions
  private let highlighted: [NoteBox]
  /// Lights the notes it sounds while it plays this view's score; see ``highlighting(_:)``.
  private var player: ScorePlayer?
  /// The player set with `View.highlighting(_:)` around this view; this view's own wins.
  @Environment(\.highlightingPlayer) private var scopedPlayer
  @State private var layout: ScoreLayout?
  @State private var failed = false

  /// Shows the score the builder makes.
  public init(@ScoreBuilder _ builder: () -> [any ScoreComponent]) {
    self.init(score: Score(builder))
  }

  /// Shows a score, drawn with the given options (`visualTranspose`).
  public init(score: Score, options: RenderOptions? = nil) {
    self.init(abc: score.abc, options: (options ?? RenderOptions()).engine)
  }

  package init(abc: String, options: EngineOptions = EngineOptions(), highlighted: [NoteBox] = []) {
    self.abc = abc
    self.options = options
    self.highlighted = highlighted
  }

  public var body: some View {
    Group {
      if let layout {
        ScoreTiles(drawing: layout.drawing, highlighted: litNotes, lazy: true)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(Self.accessibilityLabel(abc: abc))
          .accessibilityAddTraits(.isImage)
      } else if failed {
        Text("This tune could not be drawn.").foregroundStyle(.secondary)
      } else {
        // Read by VoiceOver as in progress, not as a picture that isn't there yet.
        ProgressView().frame(maxWidth: .infinity)
      }
    }
    .task(id: LayoutCache.Key(abc: abc, options: options)) {
      let made = try? await ScoreLayout.make(abc: abc, options: options)
      guard !Task.isCancelled else { return }  // another tune has taken this one's place
      layout = made
      failed = made == nil
    }
  }

  /// Lights the notes `player` is sounding while it plays this view's score, and nothing while it plays another
  /// one, so one player can serve a page of several scores. A view drawn with a `visualTranspose` lights its notes too.
  ///
  /// ```swift
  /// @State private var player = ScorePlayer()
  ///
  /// ScoreView(score: tune).highlighting(player)
  /// Button("Play") { Task { try await player.play(tune) } }
  /// ```
  public func highlighting(_ player: ScorePlayer) -> ScoreView {
    var view = self
    view.player = player
    return view
  }

  private var litNotes: [NoteBox] {
    guard let player = player ?? scopedPlayer else { return highlighted }
    return Self.lit(player.activeNotes, playing: player.loaded, shown: LayoutCache.Key(abc: abc, options: options.drawing),
                    drawn: layout?.rendering.notes ?? [])
  }

  /// The player's sounding notes when it plays the tune this view draws; otherwise none. Drawn transposed, the notes have
  /// other boxes, so they are found among those `drawn` by their place in the tune's text, which doesn't move.
  nonisolated static func lit(_ active: [NoteBox], playing: LayoutCache.Key?, shown: LayoutCache.Key,
                              drawn: [NoteBox]) -> [NoteBox] {
    guard let playing, playing.abc == shown.abc else { return [] }
    if playing == shown { return active }
    return drawn.filter { note in
      active.contains { $0.startChar == note.startChar && $0.staff == note.staff && $0.voice == note.voice }
    }
  }

  /// "Sheet music: <first title>", as abcjs labels its SVG.
  nonisolated static func accessibilityLabel(abc: String) -> String {
    let title = abc.split(whereSeparator: \.isNewline)
      .first { $0.hasPrefix("T:") }
      .map { $0.dropFirst(2).trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\\%", with: "%") }
    return title.map { String(localized: "Sheet music: \($0)", bundle: .module) } ?? String(localized: "Sheet music", bundle: .module)
  }
}

extension EnvironmentValues {
  /// The player whose notes every score inside lights.
  @Entry var highlightingPlayer: ScorePlayer? = nil
}

public extension View {
  /// Lights the notes `player` sounds in every score inside while it plays that score, as
  /// ``ScoreView/highlighting(_:)`` does; it works after any other modifier. A score's own `highlighting(_:)` wins.
  ///
  /// ```swift
  /// ScoreView(score: tune)
  ///     .padding()
  ///     .highlighting(player)
  /// ```
  func highlighting(_ player: ScorePlayer) -> some View {
    environment(\.highlightingPlayer, player)
  }
}

/// The tiles of one drawing. `lazy: false` for export, since `ImageRenderer` skips lazy stacks.
package struct ScoreTiles: View {
  package let drawing: ScoreDrawing
  package var highlighted: [NoteBox] = []
  package var lazy = true

  package init(drawing: ScoreDrawing, highlighted: [NoteBox] = [], lazy: Bool = true) {
    self.drawing = drawing
    self.highlighted = highlighted
    self.lazy = lazy
  }

  package var body: some View {
    if lazy {
      LazyVStack(spacing: 0) { tiles }
    } else {
      VStack(spacing: 0) { tiles }
    }
  }

  private var tiles: some View {
    ForEach(drawing.tiles.indices, id: \.self) { index in
      TileCanvas(tile: drawing.tiles[index], pageWidth: drawing.viewBox.width,
                 highlighted: highlighted.filter { $0.system == index })
    }
  }
}

/// One system. Ink is drawn in the foreground style, so it follows dark mode; its text follows Dynamic Type, and the
/// lit notes show by shape as well as color when the reader asks for that.
struct TileCanvas: View {
  let tile: ScoreDrawing.Tile
  let pageWidth: CGFloat
  let highlighted: [NoteBox]
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
  @Environment(\.colorSchemeContrast) private var contrast

  /// A lit note's wash, and under Increase Contrast. App choice.
  static let litOpacity = 0.25
  static let litOpacityIncreasedContrast = 0.45
  /// Under Differentiate Without Color a lit note is outlined too, so it doesn't show by hue alone. App choice.
  static let litOutlineWidth: CGFloat = 1.5

  /// How much larger than the default (Large) a Dynamic Type size draws text: Apple's body sizes over 17 pt.
  // shortcut: the text grows in place, without re-laying out the score, so the sizes stop at xxxLarge (about a
  // third larger), past which words would run into the notes; lift the cap when the engine can lay text out larger.
  static func textScale(for size: DynamicTypeSize) -> CGFloat {
    let body: CGFloat = switch size {
    case .xSmall: 14
    case .small: 15
    case .medium: 16
    case .large: defaultBodySize
    case .xLarge: 19
    case .xxLarge: 21
    default: 23
    }
    return body / defaultBodySize
  }

  /// The body text size at the default Dynamic Type size, Large (Apple's Human Interface Guidelines, Typography).
  static let defaultBodySize: CGFloat = 17

  var body: some View {
    Canvas { context, size in
      let scale = size.width / max(pageWidth, 1)
      context.scaleBy(x: scale, y: scale)
      context.translateBy(x: -tile.rect.minX, y: -tile.rect.minY)
      let litOpacity = contrast == .increased ? Self.litOpacityIncreasedContrast : Self.litOpacity
      for note in highlighted {
        let box = Path(roundedRect: note.rect.insetBy(dx: -2, dy: 0), cornerRadius: 3)
        context.fill(box, with: .color(.accentColor.opacity(litOpacity)))
        if differentiateWithoutColor {
          context.stroke(box, with: .color(.accentColor), lineWidth: Self.litOutlineWidth)
        }
      }
      for item in tile.items {
        switch item {
        case .fill(let path):
          context.fill(Path(path), with: .foreground)
        case .stroke(let path, let width):
          context.stroke(Path(path), with: .foreground, lineWidth: width)
        case .text(let run):
          draw(run, in: &context)
        }
      }
    }
    .aspectRatio(tile.rect.width / max(tile.rect.height, 1), contentMode: .fit)
  }

  private func draw(_ run: ScoreDrawing.TextRun, in context: inout GraphicsContext) {
    let font = TextFont.make(run.family, size: run.size * Self.textScale(for: dynamicTypeSize), bold: run.bold, italic: run.italic)
    var resolved = context.resolve(Text(run.string).font(Font(font)))
    resolved.shading = .foreground
    // SVG places text by its baseline; SwiftUI draws from the top-left.
    let size = resolved.measure(in: CGSize(width: 100_000, height: 100_000))
    let baseline = resolved.firstBaseline(in: size)
    context.draw(resolved, in: CGRect(x: run.origin.x - run.anchor * size.width, y: run.origin.y - baseline,
                                      width: size.width, height: size.height))
  }
}

#Preview("A scale") {
  ScoreView {
    Title("Scale"); TimeSignature(4, 4)
    Voice("1") {
      Measure { Note(.c); Note(.d); Note(.e); Note(.f) }
      Measure { Note(.g); Note(.a); Note(.b); Note(.c, octave: 5) }
    }
  }
  .padding()
}
