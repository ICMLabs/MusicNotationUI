# Programming Music the SwiftUI Way

Make music from code with the tools you use to make views: control flow, data, your own components and optional
parts.

## Overview

A recording or a picture of a score is fixed. A score written with MusicNotationUI is a Swift value: a loop can
write it, a parameter can change it, a function can make a hundred variations of it, and a ``ScoreView`` redraws it
when your state changes. Where an idea is the same as in SwiftUI, the spelling is the same.

| In SwiftUI | In MusicNotationUI |
|---|---|
| `if`, `switch`, `for`, `if let`, `#available` in a `@ViewBuilder` | The same, in every builder: ``ScoreBuilder``, ``VoiceBuilder``, ``MeasureBuilder``, ``ChordBuilder``, ``StaffBuilder``, ``StaffGroupBuilder`` and ``OverlayBuilder`` |
| An optional view in a builder | An optional component in a builder: `nil` adds nothing |
| Your own `View` with a `body` | Your own component with a `body` (``ComposedComponent``) |
| `@ViewBuilder var body` | `@MeasureBuilder var body` (or the builder of the level it sits at) |
| A function that takes `@ViewBuilder content` | A function that takes `@MeasureBuilder content` |
| `@State` driving a view | `@State` driving a ``ScoreView`` |

## Control flow and data

Every builder takes Swift's control flow, so the music can come from data. A ``Voice`` made without a name is
numbered for you.

```swift
enum Role: CaseIterable { case melody, bass }
let arpeggio: [Pitch] = [.c4, .e4, .g4, .c5]
let fromData = Score {
  for role in Role.allCases {
    Voice {
      switch role {
      case .melody: Measure { for p in arpeggio { Note(p).quarter } }
      case .bass: Measure { Note(.c3).whole }
      }
    }
  }
}
```

An optional component adds nothing when it's `nil`, as an optional view does:

```swift
let startsOnUpbeat = true
let pickup: Note? = startsOnUpbeat ? Note(.g4).quarter : nil
let upbeat = Score { Voice { Measure { pickup; Note(.c5).half; Rest(.quarter) } } }
```

## Choices held in a variable

A name such as `.trill()` is quickest when you know what you want as you write. When a person picks it, or your code works it
out, every choice also takes a value:

```swift
let chosenMark = NoteMark.trill, isMarked = true, dotCount = 2
let letters: [NoteLetter] = [.d, .fs, .a]
let chosen = Score {
  Voice {
    Measure { Note(.c5).half.dots(dotCount).marked(chosenMark, isMarked); Note(.b4).eighth }
    Measure(letters).quarter
  }
}
```

| To choose | Write | A picker lists |
|---|---|---|
| A mark, or several | `.marked(mark)`, `.marked(mark, isOn)`, `.marked([.accent, .trill])` | `NoteMark.allCases` |
| A length and its dots | `.length(length)`, `.dots(n)` | `NoteLength.allCases` |
| A dynamic | `.dynamic(dynamic)` | `Dynamic.allCases` |
| An accidental, or none | `Note(.f4).altered(sign)` | `Accidental.allCases` |
| A kind of chord, an inversion | `Chord(.c4, quality)`, `.inv(n)` | `ChordQuality.allCases` |

A call that takes several things in commas takes them in an array too: `Notes(steps)`, `Measure(pitches)`, `.lyrics(syllables)`,
`.grace(pitches)`, `Ending(passes) { … }`, `.font("Georgia", for: texts)`. An empty array adds or changes nothing.

## Your own components

A component is a type with a `body`, as a view is. Adopt the level protocol it belongs at (``MeasureComponent``,
``VoiceComponent``, ``ScoreComponent`` or ``ChordComponent``) and ``ComposedComponent``, and write the body with
that level's builder:

```swift
struct Cadence: MeasureComponent, ComposedComponent {
  var into: Pitch = .c5
  @MeasureBuilder var body: some MeasureComponent {
    Note(.g4).half
    Note(into).half
  }
}
let cadences = Score { Voice { Measure { Cadence() }; Measure { Cadence(into: .e5) } } }
```

A body's parts land where the component stands, exactly as if you had written them there. A component can take
content of its own, as a container view takes a `@ViewBuilder` closure:

```swift
struct Twice: VoiceComponent, ComposedComponent {
  let content: [any MeasureComponent]
  init(@MeasureBuilder _ content: () -> [any MeasureComponent]) { self.content = content() }
  @VoiceBuilder var body: some VoiceComponent {
    Measure { content }
    Measure { content }
  }
}
let twice = Score { Voice { Twice { Note(.c4).half; Note(.g4).half } } }
```

A plain function with a builder parameter works too, when you don't need a type:

```swift
func repeated(_ n: Int, @MeasureBuilder _ content: () -> [any MeasureComponent]) -> [Measure] {
  let bar = Measure(content)
  return Array(repeating: bar, count: n)
}
let fourBars = Score { Voice { repeated(4) { Note(.c4).half; Note(.e4).half } } }
```

## Driving a score from state

A score is a value, so a ``ScoreView`` redraws whenever the state it's built from changes:

```swift
struct Exercise: View {
  @State private var semitones = 0
  var body: some View {
    VStack {
      ScoreView { Voice { Measure { Cadence() } }.transposed(by: semitones) }
      Stepper("Transpose: \(semitones)", value: $semitones, in: -12 ... 12)
    }
  }
}
```

## Topics

### Your own components

- ``ComposedComponent``

### Builders

- ``ScoreBuilder``
- ``VoiceBuilder``
- ``MeasureBuilder``
- ``ChordBuilder``
- ``StaffBuilder``
- ``StaffGroupBuilder``
- ``OverlayBuilder``
