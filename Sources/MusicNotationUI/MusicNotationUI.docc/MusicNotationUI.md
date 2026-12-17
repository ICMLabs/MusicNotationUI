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
                Measure { Note(.d); Note(.e); Note(.f); Note(.g) }
                Measure { Note(.a); Note(.b); Note(.c, octave: 5); Note(.d, octave: 5) }
            }
        }
    }
}
```

The drawing and the sound come from abcts, a TypeScript port of abcjs, running in JavaScriptCore. They match
abcjs 6.7.3 exactly.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:CheatSheet>
- ``Score``
- ``ScoreView``
- ``ScorePlayer``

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
