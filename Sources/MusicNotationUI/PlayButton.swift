// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import SwiftUI

public extension EnvironmentValues {
  /// The player that ``PlayButton`` uses when it isn't given one; set it with ``SwiftUICore/View/scorePlayer(_:)``.
  @Entry var scorePlayer: ScorePlayer? = nil
}

public extension View {
  /// Makes `player` the player of every ``PlayButton`` inside, lights the notes it sounds in every ``ScoreView``
  /// inside, and stops it when this view goes away.
  ///
  /// ```swift
  /// @State private var player = ScorePlayer()
  ///
  /// VStack {
  ///     ScoreView(score: score)    // lights the notes `player` sounds
  ///     PlayButton(score)          // plays with `player`
  /// }
  /// .scorePlayer(player)
  /// ```
  /// - Parameter player: The player; keep it in `@State`.
  func scorePlayer(_ player: ScorePlayer) -> some View {
    environment(\.scorePlayer, player)
      .highlighting(player)
      .onDisappear { player.stop() }
  }
}

/// A button that plays a score, and stops it while it plays.
///
/// ```swift
/// @State private var player = ScorePlayer()
///
/// VStack {
///     ScoreView(score: score).highlighting(player)
///     PlayButton(score)                                                     // the scope's player
///     PlayButton("Loop", systemImage: "repeat", score: score, loop: true)    // its own label, looping
///     PlayButton(score) { try await player.play(score, countIn: true) }      // play your way
/// }
/// .scorePlayer(player)
/// ```
/// It plays with the player given, else the one set with ``SwiftUICore/View/scorePlayer(_:)``, else one of its own.
/// It stops when `score` changes while it is playing, so a picker that changes the music never leaves the old music
/// sounding. Several buttons can share one player: each reads Stop (to VoiceOver too) only while its own music
/// plays. A press that fails to start leaves the button at its title and the reason in the player's
/// ``ScorePlayer/lastError``.
public struct PlayButton: View {
  let score: Score
  let player: ScorePlayer?
  let play: ((ScorePlayer) async throws -> Void)?
  /// The idle label's title; nil reads Play.
  let title: Text?
  let image: Image
  @Environment(\.scorePlayer) private var scoped
  /// The player when neither the call nor the environment gives one.
  @State private var own = ScorePlayer()
  /// The tune this button's last press is playing: its `play` closure may play a score other than `score`.
  @State private var started: String?
  /// Between the press and the music starting, while the score renders.
  @State private var starting = false
  /// The last press, to call off while it is starting.
  @State private var press: Task<Void, Never>?

  /// The symbol a play button shows when nothing names one.
  public static let defaultSystemImage = "play.fill"

  /// Creates a play/stop button.
  /// - Parameters:
  ///   - score: The score it plays, and stops when it changes.
  ///   - player: The player; nil uses the ``SwiftUICore/View/scorePlayer(_:)`` one, else one of the button's own.
  ///   - loop: Play it again from the start at the end, until stopped. Ignored when `play` is given.
  ///   - play: How to play it, for options such as a count-in; nil plays `score` with the player's settings.
  public init(_ score: Score, player: ScorePlayer? = nil, loop: Bool = false,
              play: (() async throws -> Void)? = nil) {
    self.init(nil, Image(systemName: Self.defaultSystemImage), score, player, Self.action(score, loop: loop, play: play))
  }

  /// Creates a play/stop button with its own title and symbol, as a `Button(_:systemImage:)` has. While its music
  /// plays it reads Stop.
  /// - Parameters:
  ///   - title: What the button says when it would play, such as "Loop the Passage".
  ///   - systemImage: Its SF Symbol then, such as `"repeat"`.
  ///   - score: The score it plays, and stops when it changes.
  ///   - player: The player; nil uses the ``SwiftUICore/View/scorePlayer(_:)`` one, else one of the button's own.
  ///   - loop: Play it again from the start at the end, until stopped. Ignored when `play` is given.
  ///   - play: How to play it; nil plays `score` with the player's settings.
  public init(_ title: LocalizedStringKey, systemImage: String, score: Score, player: ScorePlayer? = nil,
              loop: Bool = false, play: (() async throws -> Void)? = nil) {
    self.init(Text(title), Image(systemName: systemImage), score, player, Self.action(score, loop: loop, play: play))
  }

  /// Creates a play/stop button with its own title and an image from your asset catalog, as a
  /// `Button(_:image:)` has. While its music plays it reads Stop.
  /// - Parameters:
  ///   - title: What the button says when it would play.
  ///   - image: Its image then, such as `.metronome` from your asset catalog.
  ///   - score: The score it plays, and stops when it changes.
  ///   - player: The player; nil uses the `scorePlayer(_:)` one, else one of the button's own.
  ///   - loop: Play it again from the start at the end, until stopped. Ignored when `play` is given.
  ///   - play: How to play it; nil plays `score` with the player's settings.
  public init(_ title: LocalizedStringKey, image: ImageResource, score: Score, player: ScorePlayer? = nil,
              loop: Bool = false, play: (() async throws -> Void)? = nil) {
    self.init(Text(title), Image(image), score, player, Self.action(score, loop: loop, play: play))
  }

  private init(_ title: Text?, _ image: Image, _ score: Score, _ player: ScorePlayer?,
               _ play: ((ScorePlayer) async throws -> Void)?) {
    self.title = title
    self.image = image
    self.score = score
    self.player = player
    self.play = play
  }

  /// What a press runs: the caller's closure, a loop, or nil to play `score` once.
  private static func action(_ score: Score, loop: Bool, play: (() async throws -> Void)?)
    -> ((ScorePlayer) async throws -> Void)? {
    if let play { return { _ in try await play() } }
    return loop ? { try await $0.play(score, loop: true) } : nil
  }

  public var body: some View {
    let player = player ?? scoped ?? own
    let busy = starting || Self.isBusy(player, playing: score.abc, started: started)
    Button {
      if busy {
        return stop(player)
      }
      starting = true
      press = Task { [player, score, play] in
        await Self.start(player, score, play.map { play in { try await play(player) } })
        guard !Task.isCancelled else { return }  // stopped since, and maybe pressed again
        started = player.loaded?.abc
        starting = false
      }
    } label: {
      // Looked up in the app's string catalog, so an app can translate them; English when it has no entry.
      Label {
        busy ? Text("Stop") : (title ?? Text("Play"))
      } icon: {
        if starting {
          ProgressView().controlSize(.small)
        } else {
          busy ? Image(systemName: "stop.fill") : image
        }
      }
    }
    .onChange(of: score.abc) { old, _ in
      if starting || (player.isPlaying && player.loaded?.abc == old) { stop(player) }
    }
    .onDisappear { if self.player == nil, scoped == nil { stop(own) } }
  }

  /// Stops the music, or the press that is still starting it.
  private func stop(_ player: ScorePlayer) {
    press?.cancel()
    starting = false
    player.stop()
  }

  /// Plays `score` (or runs `play`), keeping why it failed in the player's ``ScorePlayer/lastError``.
  static func start(_ player: ScorePlayer, _ score: Score, _ play: (() async throws -> Void)?) async {
    player.lastError = nil
    do {
      if let play { try await play() } else { try await player.play(score) }
    } catch is CancellationError {
    } catch {
      player.lastError = error
    }
  }

  /// Whether a button for the tune `abc` reads Stop: the player is playing that tune, or what that button's last
  /// press started, not merely anything. Several buttons can share one player.
  static func isBusy(_ player: ScorePlayer, playing abc: String, started: String?) -> Bool {
    guard player.isPlaying, let playing = player.loaded?.abc else { return false }
    return playing == abc || playing == started
  }
}

#Preview("Play buttons") {
  let tune = Score { Voice("1") { Measure { Note(.c); Note(.e); Note(.g); Note(.c, octave: 5) } } }
  VStack {
    PlayButton(tune)
    PlayButton("Loop", systemImage: "repeat", score: tune, loop: true)
  }
  .padding()
}
