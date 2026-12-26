# Playing and exporting

Choose the sound of each part, play a score with its notes lit as they sound, and save it as SVG, MIDI or PDF.

## The sound of a score

A voice plays on a General MIDI instrument. ``Accompaniment`` adds a bass-and-chord part played from the chord
symbols, and ``BeatAccents`` sets how much louder the strong beats are.

```swift
Key(.gMajor); TimeSignature(3, 4); Tempo(132)
Accompaniment(.waltz, bass: .acousticBass, chords: .acousticGuitarNylon)
BeatAccents(downbeat: 110, strong: 90, other: 70)
Voice("Fiddle") {
    Measure { Note(.g).chordSymbol("G"); Note(.b); Note(.d, octave: 5) }
    Measure { Note(.c, octave: 5).chordSymbol("C"); Note(.e, octave: 5).half }
}.instrument(.violin)
```

![A waltz tune with chord symbols.](doc-band)

These settings change the sound only; nothing extra is drawn.

## Playing

``ScorePlayer`` plays a score. ``ScoreView/highlighting(_:)`` lights the notes the player is sounding, while it plays
that view's score.

```swift
@State private var player = ScorePlayer()

var body: some View {
    VStack {
        ScoreView(score: tune).highlighting(player)
        Button(player.isPlaying ? "Stop" : "Play") {
            if player.isPlaying { player.stop(); return }
            player.mutedVoices = ["Bass"]
            Task { try await player.play(tune, transpose: 2, loop: true, countIn: true) }
        }
    }
}
```

``PlayButton`` does the same with less code: `PlayButton(tune) { try await player.play(tune, countIn: true) }` plays
your way, and it shows a spinner while the score renders and reads Stop while it plays.

`play` can move the sound by semitones, loop, and count in a bar first. The player's settings ``ScorePlayer/rate``,
``ScorePlayer/mutedVoices`` and ``ScorePlayer/soloedVoices`` set the speed and mute or solo voices by name. The player
is observable: `isPlaying` and `progress` update as it plays.

The instruments and drums come from GeneralUser GS, the General MIDI SoundFont built into the package, on macOS and
iPadOS alike.

On iPhone and iPad the audio session is your app's: the player never sets it. With the system's own category the silent
switch mutes the music. To play through it, set the category once, at launch:

```swift
try AVAudioSession.sharedInstance().setCategory(.playback)
```

A phone call, or a change of output that stops the sound (such as unplugged headphones), pauses the player:
``ScorePlayer/isPaused`` turns true and ``ScorePlayer/resume()`` carries on from the same place. If the sound can't start again,
the player stays paused and ``ScorePlayer/lastError`` says why.

A `visualTranspose` in ``RenderOptions`` moves the drawing only. Give `play` the same number as `transpose` to hear it too.

## Exporting

```swift
let svg = tune.toSVG()
let midi = try tune.toMIDI()
let pdf = tune.toPDF()
```

``Score/toSVG(options:)`` returns the drawing as SVG text, ``Score/toMIDI()`` a Standard MIDI File, and ``Score/toPDF(options:)`` a
vector PDF.

## Topics

### Sound

- ``InstrumentSound``
- ``Accompaniment``
- ``BeatAccents``
