// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
#if os(macOS)
import MusicNotationUI
import SwiftUI

extension LabPage {
  static let playback = LabPage(
    id: "playback", title: "Playback",
    summary: "Play with a moving highlight, transpose the sound, mute or solo a voice, loop, and count in. Each "
      + "voice plays on its own instrument, from the SoundFont built into the package.",
    file: #filePath, scores: [duet]) { AnyView(PlaybackSample()) }
}

// sample:begin
let duet = Score {
  Title("Duet"); Key(.gMajor); TimeSignature(4, 4); Tempo(100)
  Voice("Flute") {
    Measure { Note(.d, octave: 5); Note(.b); Note(.g); Note(.b) }
    Measure { Note(.c, octave: 5); Note(.a); Note(.f, accidental: .sharp).half }
    Measure { Note(.g).whole }
  }.instrument(.flute)
  Voice("Bass") {
    Measure { Note(.g).half; Note(.d).half }
    Measure { Note(.a).half; Note(.d).half }
    Measure { Note(.g, octave: 2).whole }
  }.octave(3).clef(.bass)
}

struct PlaybackSample: View {
  @State private var player = ScorePlayer()
  @State private var transpose = 0
  @State private var muteBass = false
  @State private var soloFlute = false
  @State private var loop = false
  @State private var countIn = true

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Button(player.isPlaying ? "Stop" : "Play") {
          if player.isPlaying { player.stop(); return }
          Task {
            player.mutedVoices = muteBass ? ["Bass"] : []
            player.soloedVoices = soloFlute ? ["Flute"] : []
            try? await player.play(duet, transpose: transpose, loop: loop, countIn: countIn)
          }
        }
        Button("−") { transpose -= 1 }
        Text("Transpose \(transpose)").monospacedDigit()
        Button("+") { transpose += 1 }
      }
      HStack {
        Toggle("Mute bass", isOn: $muteBass)
        Toggle("Solo flute", isOn: $soloFlute)
        Toggle("Loop", isOn: $loop)
        Toggle("Count-in", isOn: $countIn)
      }
      ScoreView(score: duet).highlighting(player)
      Capsule().fill(.quaternary).frame(height: 4)
        .overlay(alignment: .leading) { GeometryReader { Capsule().fill(.tint).frame(width: $0.size.width * player.progress) } }
    }
  }
}
// sample:end
#endif
