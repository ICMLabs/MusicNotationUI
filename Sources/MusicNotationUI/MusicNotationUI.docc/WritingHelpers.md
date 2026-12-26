# Writing helpers

Scales, chords by quality, arpeggios, motif transforms, rhythm patterns and written-out repeats. Each helper writes
plain notes, so the result looks and plays as if you had written every note yourself.

## Scales, chords and arpeggios

```swift
Measure { Scale(.major, tonic: .d4).eighth }
Measure { Scale(.minorPentatonic, tonic: .a3).eighth.first(6); Rest(.quarter) }
Measure { Chord(.dom7, root: .g3).half.arpeggiate(); Chord(.major, root: .c4).arpeggio(.up, .eighth); Rest(.eighth) }
```

- ``Scale`` takes a ``ScaleKind`` (major and minor forms, the modes, pentatonics, blues, whole-tone and others) and
  a tonic. `.direction(_:)`, `.octaves(_:)`, `.first(_:)` and `.from(_:)` shape it, and
  `chord(on:size:)` builds a chord on a degree.
- `Chord(_:root:)` builds a chord from a quality: `.major`, `.minor`, `.dom7`, `.maj7`, `.min7`, `.dim7`, `.sus4`
  and more.
- `.arpeggiate()` rolls a chord with a wavy line. `.arpeggio(_:_:)` writes it out as single notes, in a
  ``Direction`` (`.up`, `.down` or `.upAndDown`), and returns a ``Notes`` run, so `.staccato()`, `.lyrics(_:)` and
  the other run modifiers work on it.

## Motifs

Keep a motif in an array of notes and reuse it, changed:

```swift
let motif: [Note] = [Note(.c).eighth, Note(.d).eighth, Note(.e).quarter]
```

```swift
Measure { motif; motif.transposed(steps: 2, in: .cMajor) }
Measure { motif.inverted(around: .e4, in: .cMajor); motif.retrograde }
```

![A scale, arpeggios and a motif transformed.](doc-helpers)

`transposed(steps:in:)` and `inverted(around:in:)` move by letter names in a key, so the key signature supplies the
accidentals. `transposed(by:)` moves notes, measures and voices by semitones instead. `augmented(by:)` and
`diminished(by:)` stretch and shrink the lengths.

## Rhythm patterns

A ``RhythmPattern`` is a rhythm written as text, given pitches later. `q` is a quarter, `e` an eighth, `h` a half,
`q.` a dotted quarter, `r` a rest and `3(e e e)` a triplet.

```swift
Measure { RhythmPattern("q. q. q").notes(.c4, .e4, .g4) }
Measure { RhythmPattern("3(e e e) h").notes(.c4, .e4, .g4); Note(.c, octave: 5).quarter }
```

![Rhythm patterns given pitches.](doc-rhythms)

``Notes`` writes a run of notes in one line. Its length and articulations go on every note; a dynamic or chord
symbol goes on the first, and a tie on the last.

## Written-out repeats

```swift
Measure { Notes(.c, .e, .g, .e) }.copies(2)
Phrase {
    Measure { Notes(.d, .f, .a, .f) }
    Measure { Note(.c).whole }
}.copies(2)
```

![A measure and a phrase written out twice.](doc-copies)

`copies(_:)` writes a measure or a ``Phrase`` out again, rather than drawing repeat signs.

A modifier on a ``MusicGroup`` or a ``Phrase`` reaches every note and chord inside, and `.length(_:)` the rests too.
`.length(_:)` and `.octave(_:)` give a length or octave to what states none, and leave a note that states its own alone;
`.octave(by:)`, `.transposed(by:)` and the articulations change every note.

## Topics

### Runs and scales

- ``Notes``
- ``Scale``
- ``ScaleKind``
- ``Direction``
- ``ScaleDegree``
- ``ChordSize``

### Chords

- ``ArpeggiatedChord``

### Rhythm

- ``RhythmPattern``
- ``RhythmicNotes``

### Grouping

- ``MusicGroup``
- ``Phrase``
- ``RepeatedMeasure``
