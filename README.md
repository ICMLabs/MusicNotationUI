# MusicNotationUI

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FICMLabs%2FMusicNotationUI%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/ICMLabs/MusicNotationUI)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FICMLabs%2FMusicNotationUI%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/ICMLabs/MusicNotationUI)

Write music in Swift, and show it, play it and export it in SwiftUI.

<table>
<tr><th>Swift</th><th>Notation</th></tr>
<tr>
<td>

```swift
let tune = Score {
    Title("Scale")
    Key(.dMajor)
    TimeSignature(4, 4)
    Tempo(100)
    Setting(.staffWidth(360))
    Voice("1") {
        Measure { .d4; .e4; .f4; .g4 }
        Measure { .a4; .b4; .c5; .d5 }
    }
}
```

</td>
<td>
<picture>
<source media="(prefers-color-scheme: dark)" srcset="Docs/Images/scale~dark.png">
<img src="Docs/Images/scale.png" width="420" alt="A D major scale in 4/4, two measures of quarter notes from D4 to D5, titled Scale, at 100 beats a minute">
</picture>
</td>
</tr>
</table>

Show it in a SwiftUI view, and light each note as it plays:

```swift
import MusicNotationUI
import SwiftUI

struct TuneView: View {
    @State private var player = ScorePlayer()
    var body: some View {
        VStack {
            ScoreView(score: tune).highlighting(player)
            Button("Play") { Task { try await player.play(tune) } }
        }
    }
}
```

<picture>
<source media="(prefers-color-scheme: dark)" srcset="Docs/Images/scale-playing~dark.gif">
<img src="Docs/Images/scale-playing.gif" width="420" alt="The same scale while it plays: each note lights up in turn, from D4 to D5">
</picture>

With sound, and a waltz whose accompaniment plays from its chord symbols:

https://github.com/user-attachments/assets/7bf09150-aa7c-46e8-9a7b-36c761e5591d

More, each picture with its code:

![A lead sheet written with the DSL: melody, chord symbols, a tuplet, a grace note and lyrics](Docs/Images/notes.png)

![A grand staff and a choir score](Docs/Images/staves.png)

## What it does

- **A declarative score DSL.** Notes, rests, chords, ties, tuplets, grace notes, chord symbols, lyrics,
  dynamics and articulations; repeats, endings and jumps; several voices, staves, grand staves and staff
  groups; scales, arpeggios and transposition helpers; intervals, pitch sets, inversions, slash chords and
  Roman-numeral progressions. Mistakes come back as diagnostics, not crashes.
- **`ScoreView`** draws the score with SwiftUI, and lights the notes as they play (`.highlighting(player)`).
- **`ScorePlayer`** plays it, with tempo, transposition, muting and looping, on real instruments and drums
  from a built-in General MIDI SoundFont, on the Mac and iPad alike.
- **Fonts and signs.** Any installed font for each kind of text (`.font("Georgia")`), with a ready-made picker, and
  music signs for your app's own text (`Image(music: .trebleClef)`).
- **Export** to SVG (`toSVG()`), MIDI (`toMIDI()`) and vector PDF (`toPDF()`).
- **Works in UIKit and AppKit apps too.** Host `ScoreView` in a `UIHostingController` or `NSHostingView`;
  the DSL, the player and export are plain Swift. See
  [Using MusicNotationUI in UIKit and AppKit](https://swiftpackageindex.com/ICMLabs/MusicNotationUI/documentation/musicnotationui/uikitandappkit).

The engine is [abcts](https://github.com/ICMLabs/abcts) (MIT), a TypeScript port of
[abcjs](https://github.com/paulrosen/abcjs), running in JavaScriptCore. abcjs is by Paul Rosen and
Gregory Dyke, and is released under the MIT License; our thanks to them and to its contributors. The engine
draws and exports what abcjs 6.7.3 does; [Known abcjs issues](Docs/KNOWN-ABCJS-ISSUES.md) lists the
behavior you may run into.

## Requirements

macOS 14 or iOS 17 and later; Swift 6.2.

The platforms badge shows where the Swift Package Index builds the package. We test on macOS and iPadOS only;
the package builds for visionOS and tvOS, but they aren't tested or supported.

## Installation

In Xcode choose File ▸ Add Package Dependencies and enter the repository URL, or add it to `Package.swift`:

```swift
.package(url: "https://github.com/ICMLabs/MusicNotationUI.git", .upToNextMinor(from: "0.10.0"))
```

and depend on the `MusicNotationUI` product.

Upgrading? The next version puts the root first in `Chord(.g3, 7)` and `Scale(.d, .dorian)`; the old forms are gone.
Version 0.8 gives `TextAnnotation`, `.textDecoration(_:)` and `TextBlock`'s alignment shorter names: the
[CHANGELOG](CHANGELOG.md) lists them. From an older version, see also
[Migrating to 0.4](Sources/MusicNotationUI/MusicNotationUI.docc/MigratingTo0.4.md) and
[Migrating to 0.5](Sources/MusicNotationUI/MusicNotationUI.docc/MigratingTo0.5.md).

## Documentation and demo

- The documentation (a getting-started guide and the full symbol reference) is in
  `Sources/MusicNotationUI/MusicNotationUI.docc`, and hosted on the Swift Package Index.
- The demo app shows each area of the DSL with its Swift beside the result:

```bash
swift run MusicNotationDemo
```

## MusicNotationUI Pro

The same DSL, on ICM Labs' native engine, with editing, input, practice tools, converters and more.
See [Open and Pro](Sources/MusicNotationUI/MusicNotationUI.docc/OpenAndPro.md).

To see both editions running, try **Music Notation UI Lab**, a Mac app (macOS 26.4 or later) that shows each feature
with its code. Pages marked Open run on this package as written; the rest use Pro.
[Join the Lab's TestFlight beta](https://testflight.apple.com/join/Ptnx5Y1n).

## Development

```bash
swift build
swift test
xcodebuild test -scheme MusicNotationUI-Package -destination "platform=iOS Simulator,name=<an iPad simulator>"
```

The engine bundle is checked in. To rebuild it from abcts, run
`Scripts/build-engine.sh <abcts-repo> [commit]`, then refresh the test goldens with
`node Scripts/make-goldens.cjs`.

## License

Apache License 2.0; see [LICENSE](LICENSE) and [NOTICE](NOTICE). The bundled engine includes MIT and
SIL OFL 1.1 components: [third-party licenses](Sources/AbctsEngine/Resources/THIRD-PARTY-LICENSES.txt).
The instrument sounds are the [GeneralUser GS](https://www.schristiancollins.com/generaluser) SoundFont by
S. Christian Collins: [its license](Sources/MusicNotationUI/Resources/GeneralUser-GS-LICENSE.txt).
