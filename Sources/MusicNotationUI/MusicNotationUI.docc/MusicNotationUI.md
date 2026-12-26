# ``MusicNotationUI``

Write music in Swift, then show it, play it and export it in SwiftUI on macOS and iPadOS.

## Overview

You build a score with the `Score { }` DSL: voices, measures, notes, chords, lyrics, marks and repeats.
``ScoreView`` draws it, ``ScorePlayer`` plays it with a moving highlight, and the score exports itself as SVG,
a Standard MIDI File or a vector PDF.

```swift
import MusicNotationUI
import SwiftUI

struct TuneView: View {
    var body: some View {
        ScoreView {
            Title("Scale"); Key(.dMajor); TimeSignature(4, 4)
            Voice {
                Measure { .d4; .e4; .f4; .g4 }
                Measure { .a4; .b4; .c5; .d5 }
            }
        }
    }
}
```

The drawing and the sound come from abcts, a TypeScript port of abcjs, running in JavaScriptCore. A score is drawn as
abcjs 6.7.3 draws it, and its MIDI file is abcjs's. ``ScorePlayer`` plays those notes on the instruments built into the package.
[Known abcjs issues](https://github.com/ICMLabs/MusicNotationUI/blob/main/Docs/KNOWN-ABCJS-ISSUES.md) lists the behavior
you may run into, and the one place the drawing differs.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:CheatSheet>
- <doc:UIKitAndAppKit>
- ``Score``
- ``ScoreView``
- ``ScorePlayer``
- ``PlayButton``

### Writing music

- <doc:WritingNotes>
- <doc:MarksAndDynamics>
- <doc:StavesAndLayout>
- <doc:RepeatsAndNavigation>
- <doc:WritingHelpers>
- <doc:Harmony>
- <doc:ProgrammingMusic>

### Sound and files

- <doc:PlayingAndExporting>

### In your app's own text

- <doc:MusicSignsInText>
- ``MusicSign``

### Checking a score

- ``DSLDiagnostic``

### Building blocks

The protocols and result builders behind the `{ }` blocks. You need them only to write your own components.

- ``ScoreComponent``
- ``HeaderComponent``
- ``VoiceComponent``
- ``MeasureComponent``
- ``ChordComponent``
- ``ScoreBuilder``
- ``VoiceBuilder``
- ``MeasureBuilder``
- ``ChordBuilder``
- ``StaffBuilder``
- ``StaffGroupBuilder``
- ``OverlayBuilder``

### About this edition

- <doc:OpenAndPro>
- <doc:MigratingTo0.5>
- <doc:MigratingTo0.4>
