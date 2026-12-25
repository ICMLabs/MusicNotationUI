# Music signs in text

Put a clef, a note or a dynamic in a label, a button or a sentence.

## Overview

A ``MusicSign`` works where an SF Symbol does. It takes the size and color of the text around it.

```swift
Text("Count the \(music: .quarterNote), then rest: \(music: .quarterRest)")
Label("Loud", music: .forte)
Image(music: .trebleClef).font(.largeTitle).foregroundStyle(.blue)
```

VoiceOver reads a sign by its name, in English, German or French: "Count the quarter note". In a `Label` it reads the
title alone.

Every sign has the same thickness: a bold font doesn't make it bolder.

To let someone choose a sign, list them all:

```swift
ForEach(MusicSign.allCases) { sign in Label(sign.localizedName, music: sign) }
```
