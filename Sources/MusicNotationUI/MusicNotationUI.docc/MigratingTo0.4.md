# Migrating to 0.4

Update code written for MusicNotationUI 0.3 to the 0.4 API.

## Overview

Version 0.4 renames and removes API so that there is one spelling for each idea, and so that the same code means the
same thing in MusicNotationUI and MusicNotationUI Pro. The old spellings are gone, not deprecated: the compiler
points at every line to change, and the tables below give the new spelling.

Later versions changed some of these names again, and the examples here are written for the latest one. After this
guide, read <doc:MigratingTo0.5> and the
[changelog](https://github.com/ICMLabs/MusicNotationUI/blob/main/CHANGELOG.md).

One change compiles unchanged but draws and plays different notes; the next section describes it. Read it even if
your code builds.

## Behavior change: length and octave on a group

`.length(_:)` and `.octave(_:)` on a ``MusicGroup`` or a ``Phrase`` now give a length or an octave only to the notes
that state none. A note with its own length or octave keeps it. In 0.3 they overwrote every note. `.octave(by:)`,
`.transposed(by:)` and the articulations still change every note.

``Notes/octave(_:)`` now moves the run as one, so that its first note lands in the octave and the others keep their
distance from it. In 0.3 it put each note in that octave, which could fold a rising run back on itself.

```swift
Measure { MusicGroup { Note(.c).half; Note(.d); Note(.e) }.length(.quarter) }
// 0.3: C, D and E are all quarters. 0.4: C stays a half; D and E are quarters.
Measure { MusicGroup { Note(.c); Note(.b, octave: 3); Note(.d).half }.octave(5) }
// 0.3: C5 B5 D5. 0.4: C5 B3 D5, because the B states its own octave.
Measure { Notes(.b4, .c5, .d5).octave(5); Rest() }
// 0.3: B5 C5 D5. 0.4: B5 C6 D6, because the run moves as one.
```

Why: this is what the modifiers already mean in MusicNotationUI Pro, and what `.octave(_:)` means on a ``Voice`` or
a ``Measure``: a default for the notes that don't say. To get the 0.3 result, remove the length or octave from the
notes inside, or set it on each note.

A run of ``Notes`` with a length counts as stating it for each of its notes, so
`MusicGroup { Notes(.c, .d).half; Note(.e) }.length(.quarter)` keeps C and D as halves.

## Notes

| 0.3 | 0.4 |
|---|---|
| `Note(.c4, length: .half)` | `Note(.c4, .half)` or `Note(.c4).half` |
| `Note(.c, length: .half)`, `Note(.c, octave: 5, length: .half)` | `Note(.c, .half)`, `Note(.c, .half, octave: 5)` |
| `Notes.duration`, `Scale.duration` | ``Notes/writtenLength``, ``Scale/writtenLength`` (read-only) |
| `Notes.lyricSyllables` | set with ``Notes/lyrics(_:)-(String...)``; no longer public |

Why: one spelling for a note's length (the positional one), and a run's settings are made with its modifiers, so
there is nothing stored to read back that the modifiers didn't write.

## Octaves on voices, measures and phrases

| 0.3 | 0.4 |
|---|---|
| `Voice("1", octave: 3) { … }` | `Voice("1") { … }.octave(3)` |
| `Measure(octave: 5) { … }` | `Measure { … }.octave(5)` |
| `Phrase(octave: 5) { … }` | `Phrase { … }.octave(5)` |
| `voice.octave = 3`, `voice.clef = .bass` | `.octave(3)`, `.clef(.bass)` (the properties are read-only) |

Why: every other setting on a voice, measure or phrase is a modifier, so the octave is one too.

Before:

```
Voice("Left", octave: 3) {
    Measure(octave: 2) { Note(.d).half; Note(.a).half }
    Phrase(octave: 3) { Measure { Note(.d); Note(.f); Note(.a).half } }.copies(2)
}.clef(.bass)
```

After:

```swift
Voice("Left") {
    Measure { Note(.d).half; Note(.a).half }.octave(2)
    Phrase { Measure { Note(.d); Note(.f); Note(.a).half } }.octave(3).copies(2)
}.octave(3).clef(.bass)
```

## Groups of measures

| 0.3 | 0.4 |
|---|---|
| `MusicGroup(measures: { … })` | `Phrase { … }` |
| `MusicGroup.components: [any Sendable]` | `[any MeasureComponent]`; a ``MusicGroup`` goes in a ``Measure`` only |

Why: a ``Phrase`` already is a group of measures that modifiers reach. It now also takes ``Phrase/transposed(by:)``
and ``Phrase/dynamic(_:)``, the two modifiers a measure group had that a phrase lacked.

Before:

```
MusicGroup(measures: { Measure { Note(.d).dottedHalf } }).transposed(by: -2).dynamic(.mp)
```

After:

```swift
Phrase { Measure { Note(.d).dottedHalf } }.transposed(by: -2).dynamic(.mp)
```

## Arpeggios and directions

| 0.3 | 0.4 |
|---|---|
| `chord.arpeggiateUp(.eighth)` | `chord.arpeggio(.up, .eighth)` |
| `chord.arpeggiateDown(.eighth)` | `chord.arpeggio(.down, .eighth)` |
| `chord.arpeggio(_:_:)` returns `ArpeggioFlattened` | returns ``Notes`` |
| `ArpeggioDirection`, `ScaleDirection` | ``Direction`` |
| `.upDown`, `.roundTrip` | `.upAndDown` |
| `ScaleDirection.ascending`, `.descending` | `Direction.up`, `.down` |
| `Accompaniment(.arpeggio(.upDown))` | `Accompaniment(.arpeggio(.upAndDown))` |

Why: one direction type for scales, broken chords and accompaniment, and an arpeggio is a run of notes that takes
every run modifier (`.staccato()`, `.lyrics(_:)`, `.transposed(by:)`). Version 0.5 did the same for ``Scale``: `.direction(.up)`.

After:

```swift
Measure { Chord(.c4, .major).arpeggio(.upAndDown, .eighth).staccato(); Chord(.a3, .m).arpeggio(.up, .eighth) }
```

## Harmony and rhythm

| 0.3 | 0.4 |
|---|---|
| `Progression("ii7 V7 I", in: .cMajor)` | `Progression(romanNumerals: "ii7 V7 I", in: .cMajor)` |
| `pattern.with(.c4, .e4, .g4)` | `pattern.notes(.c4, .e4, .g4)` |

Why: text that is parsed gets a label that names its format, and a method's name says what it makes.

```swift
let progression = Progression(romanNumerals: "ii7 V7 I", in: .cMajor)!
```

```swift
Measure { RhythmPattern("q. q. q").notes(.c4, .e4, .g4) }
```

## Header, sound and text

| 0.3 | 0.4 |
|---|---|
| `UnitNoteLength(.eighth)` | `DefaultNoteLength(.eighth)` |
| `GMInstrument` | ``InstrumentSound`` (same cases) |
| `Words("…")` | `Verses("…")`. Since 0.8 `Words` is something else, text above the music, so look for it yourself |
| `ClefKind.perc` | `ClefKind.percussion` |

Why: names in plain musical English rather than file-format or MIDI jargon, and `Verses` no longer reads as a
synonym of ``Lyrics`` (lyrics sit under the notes; verses are printed after the music).

## Playback

| 0.3 | 0.4 |
|---|---|
| `player.play(score, rate: 0.8)` | `player.rate = 0.8`, then `player.play(score)` |
| `player.play(score, muting: ["Bass"])` | `player.mutedVoices = ["Bass"]`, then `player.play(score)` |
| `player.play(score, soloing: ["Flute"])` | `player.soloedVoices = ["Flute"]`, then `player.play(score)` |

Why: the speed, mute and solo are settings of the player, set one way; ``ScorePlayer/play(_:transpose:loop:countIn:)``
uses them. A change to any of them applies at once, since 0.5 for the muted and soloed voices.

```swift
player.rate = 0.8
player.mutedVoices = ["Bass"]
try await player.play(tune, loop: true)
```

## Diagnostics

| 0.3 | 0.4 |
|---|---|
| `diagnostic.code` is a `String` | ``DSLDiagnostic/Code``, compared with `.measureDuration` (since 0.5, `.measureLength`) |
| `$0.code == DSLDiagnostic.Code.measureDuration` | unchanged, or `$0.code == .measureDuration` |
| `$0.code == "measure-duration"` | `$0.code.rawValue == "measure-duration"` |
| `DSLDiagnostic(severity:code: "x", …)` | `DSLDiagnostic(severity:code: .init(rawValue: "x"), …)` |

Why: a typed code gets leading-dot autocomplete and can't be misspelled.

```swift
let overfull = score.diagnostics.filter { $0.code == .measureLength }
let codes = overfull.map(\.code.rawValue)
```

## Documentation only

The `marked(_:)` requirement of ``NoteMarkable`` is no longer in the documentation or autocomplete. It is how the
note modifiers are built, and its argument can't be made outside the package; the modifiers (`.staccato()`, `.mf`,
`.chordSymbol(_:)` and the rest) are unchanged.
