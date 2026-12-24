# Staves and layout

Several voices and staves, clefs, line breaks and the settings that shape the page.

## A grand staff

``GrandStaff`` braces its voices together, one staff each, as piano music is written.

```swift
Key(.dMajor); TimeSignature(3, 4)
GrandStaff {
    Voice("Right") {
        Measure { Note(.f); Note(.a); Note(.d, octave: 5) }
    }
    Voice("Left") {
        Measure { Note(.d).dottedHalf }
    }.octave(3).clef(.bass)
}
```

![A grand staff.](doc-grandStaff)

`.clef(.bass)` gives a voice its clef; the others are `.treble`, `.alto`, `.tenor` and `.percussion`.

## Staff groups and shared staves

``StaffGroup`` joins staves with a `.brace` or a `.bracket`. Inside it, a ``Staff`` puts several voices on one staff.

```swift
TimeSignature(4, 4)
StaffGroup(.bracket) {
    Staff {
        Voice("S") { Measure { Note(.e, octave: 5).half; Note(.d, octave: 5).half } }
        Voice("A") { Measure { Note(.c, octave: 5).half; Note(.b).half } }
    }
    Voice("B") { Measure { Note(.c).half; Note(.g, octave: 2).half } }.octave(3).clef(.bass)
}
```

![Three voices on two bracketed staves.](doc-choir)

For a second line of music within a single measure, use an ``Overlay``:

```swift
Measure {
    Overlay {
        Layer { Note(.e, octave: 5).half; Note(.d, octave: 5).half }
        Layer { Note(.c).whole }
    }
}
```

![Two lines of music in one measure.](doc-overlay)

## Line breaks, text and settings

``ScoreView`` fits the music to its width, four measures to a line unless you set otherwise. ``SystemBreak`` starts a
new line. A ``Setting`` changes the layout of the whole score. ``TextBlock`` prints a paragraph above the music, and
``Verses`` prints verses after it.

```swift
Title("Layout")
Setting(.staffWidth(500)); Setting(.barNumbers(.everyLine)); Setting(.barsPerLine(2))
TextBlock("Play gently.", alignment: .center)
Voice {
    Measure { Note(.c).whole }
    Measure { Note(.d).whole }
    SystemBreak()
    Measure { Note(.e).whole }
    Verses("Verses printed after the music.")
}
```

![Text, bar numbers and two measures to a line.](doc-layout)

Settings also cover margins, the scale of everything, whether the tempo is printed, and the size of each kind of
text. See ``Setting/Kind``. `.font(_:for:)` on the score sets the font of several kinds of text at once, or of all
of them; a `Setting(.font(_:for:))` in the score wins for its kind:

```swift
let small = Score { Voice { Measure { Note(.c).whole }; Lyrics("Hush") } }
  .font(FontSpec(family: "Times", size: 12), for: .lyrics, .verses)
```

A font by name keeps each text's own size, unless you give one:

```swift
let friendly = Score { Title("Lullaby"); Voice { Measure { Note(.c).whole }; Lyrics("Hush") } }
  .font("Gill Sans", size: 24, for: .title)
  .font("Georgia")
```

The names are those of ``FontSpec/installedFamilies``: the system's fonts, and any your app brings and lists in its
Info.plist. For a name that isn't there the usual font is drawn, and ``Score/diagnostics`` has a `missing-font` warning.
To let someone choose, show a ``ScoreFontPicker``. A font already set in the score, as the title's here, stays:

```swift
@State private var family: String?

var body: some View {
  VStack {
    ScoreFontPicker("Font", selection: $family)
    ScoreView(score: friendly.font(family))
  }
}
```

## Topics

### Voices and staves

- ``Voice``
- ``Staff``
- ``GrandStaff``
- ``StaffGroup``
- ``Clef``
- ``ClefKind``

### Layout

- ``SystemBreak``
- ``PageBreak``
- ``StaffSystem``
- ``Setting``
- ``BarNumbering``
- ``FontSpec``
- ``ScoreFontPicker``
- ``ScoreText``
- ``FontWeight``
- ``FontStyle``

### Text

- ``TextBlock``
- ``VerticalSpace``
- ``TextAnnotation``
