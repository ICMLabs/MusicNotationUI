# Getting started

Add the package, build a score, then show it, play it and export it.

## Add the package

In Xcode, choose File > Add Package Dependencies and add this package. In a `Package.swift`, depend on the
`MusicNotationUI` product:

```swift
.target(name: "MyApp", dependencies: [.product(name: "MusicNotationUI", package: "MusicNotationUI")])
```

The package needs macOS 14 or iOS 17 and later.

## Build a score

A ``Score`` holds header fields (title, key, meter, tempo) and voices. A voice holds measures; a measure holds
notes, rests, chords and marks.

```swift
let tune = Score {
    Title("Evening Song"); Key(.fMajor); TimeSignature(4, 4); Tempo(84)
    Voice("Melody") {
        Measure { Note(.f).chordSymbol("F"); Note(.a).eighth; Note(.c, octave: 5).eighth; Note(.f, octave: 5).half }
        Measure { Note(.e, octave: 5).chordSymbol("C7"); Note(.d, octave: 5); Note(.c, octave: 5).half }
        Lyrics("Eve-ning comes, the lamps are lit")
    }
}
```

Check ``Score/diagnostics`` for problems such as a measure that is too long.

## Show it

```swift
ScoreView(score: tune)
```

The view fits the score to its width, draws in the foreground style (so it follows dark mode), and VoiceOver
reads it as sheet music with its title.

## Play it

```swift
@State private var player = ScorePlayer()

VStack {
    ScoreView(score: tune)
    PlayButton(tune)
}
.scorePlayer(player)
```

``PlayButton`` plays the score and reads Stop while it plays. ``SwiftUICore/View/scorePlayer(_:)`` hands the player to
every button inside and lights the notes it sounds in every score inside, while it plays that score, so one player
can serve a page of several scores; ``ScoreView/highlighting(_:)`` does the lighting for one score.

``ScorePlayer/play(_:transpose:loop:countIn:)`` can move the sound by semitones, loop, and count in a bar first;
the player's ``ScorePlayer/rate``, ``ScorePlayer/mutedVoices`` and ``ScorePlayer/soloedVoices`` set the speed and
mute or solo voices. Each MIDI channel gets its own sampler with its General MIDI program. On
macOS the sounds come from the system's General MIDI bank; iPadOS has no such bank, so there every part plays a
plain tone.

## Export it

```swift
let svg = tune.toSVG()
let midi = try tune.toMIDI()
let pdf = tune.toPDF()
```

## Try the Lab

The package's `MusicNotationDemo` target is a small Mac app with a page for each area, each showing its Swift
beside the result: `swift run MusicNotationDemo`.
