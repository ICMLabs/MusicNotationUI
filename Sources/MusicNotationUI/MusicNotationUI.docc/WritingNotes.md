# Writing notes

Pitches, lengths, rests, chords, tuplets, grace notes, ties and lyrics, and the header fields above them.

## Pitches

A ``Note`` takes a letter, with an optional accidental and octave. Octaves are scientific: middle C is in octave 4,
which is where a note goes when nothing says otherwise. A pitch constant such as `.c4` or `.e4.flat` says the same
thing in one word.

```swift
Measure { Note(.c); Note(.d, octave: 5); Note(.b, octave: 3); Note(.f, accidental: .sharp) }
Measure { Note(.c4); Note(.e4.flat); Note(.g4.sharp); Note(.c5) }
```

![Notes at several pitches.](doc-pitches)

Inside a measure or a chord, the pitch name alone is the note, as SwiftUI's `.buttonStyle(.bordered)` leaves out
the type. Lengths and accidentals chain on, and `.rest(_:)` and `.chord(_:)` work the same way:

```swift
Measure { .c4; .e4; .f4.sharp.half }
Measure { .chord(.c4, .e4, .g4); .g4; .rest(.half) }
Measure { Chord { .c4; .e4; .g4 } }
```

A ``Voice`` or a ``Measure`` can set the octave for the notes inside it: `Voice("Left") { … }.octave(3)`.

Accidentals follow the key, as on paper: in G major, `Note(.f)` is already F♯. Write an accidental only where the
music shows one.

## Lengths

A note's length is a modifier: `.whole`, `.half`, `.quarter`, `.eighth`, `.sixteenth` and `.thirtySecond`, each with a
dotted form such as `.dottedQuarter`. A note with no length takes the length of the note before it; the first note
of a voice is a quarter.

```swift
Measure { Note(.c).half; Note(.d).eighth; Note(.e).eighth; Note(.f).quarter }
Measure { Note(.g).dottedQuarter; Note(.a).eighth; Note(.b, .half) }
Measure { Note(.c, octave: 5).length(.custom(3, 4)); Rest(.quarter) }
```

![Notes of several lengths.](doc-lengths)

`.custom(3, 4)` is any length as a fraction of a whole note. ``Score/diagnostics`` reports a measure whose notes
don't fill the time signature.

## Rests and chords

```swift
Measure { Rest(.half); Chord([.c4, .e4, .g4]).half }
Measure { Chord { Note(.f); Note(.a); Note(.c, octave: 5) }.whole }
Measure { Rest(measures: 2) }
```

![Rests and chords.](doc-restsAndChords)

A ``Chord`` takes pitch constants in an array, or notes in a block. Its length and marks apply to the whole chord.
`Rest(measures:)` is a multi-measure rest.

## Tuplets, grace notes, ties and beams

```swift
Measure { Tuplet(3, inTimeOf: 2) { Note(.c).eighth; Note(.d).eighth; Note(.e).eighth }; Note(.f).dottedHalf }
Measure { Grace(main: Note(.g).half) { Note(.a).sixteenth }; Note(.e).half.tied() }
Measure { Note(.e).quarter; Note(.d).eighth; BeamBreak(); Note(.c).eighth; Note(.d).half }
```

![A triplet, a grace note, a tie and a broken beam.](doc-groups)

- ``Tuplet`` fits its notes into the time of others: three eighths in the time of two.
- ``Grace`` puts grace notes before a main note. They take no time in the measure.
- `.tied()` ties a note to the next one.
- Eighths and shorter beam together; ``BeamBreak`` breaks the beam between two of them.

## Lyrics

``Lyrics`` sets syllables under the notes of the voice it follows. A hyphen splits a word across notes; `_` holds a
syllable over the next note.

```swift
Measure { Note(.c); Note(.c).eighth; Note(.d).eighth; Note(.c) }
Measure { Note(.f); Note(.e).half }
Lyrics("Hap-py birth-day to you")
```

![A melody with lyrics.](doc-lyrics)

To put a syllable on one note, use `.lyric("la")`. Spaces in it stay under that note, and `.lyric("")` leaves the note without.

## Header fields

The header sits at the top of the score, before the voices.

```swift
ReferenceNumber(1)
Title("The Kesh"); Subtitle("Jig"); Composer("Trad."); Origin("Ireland")
Rhythm(.jig); Key(.gMajor); TimeSignature(6, 8); DefaultNoteLength(.eighth)
Tempo(116, beat: .dottedQuarter)
```

![A score with a full header.](doc-header)

- ``Key`` takes a major or minor key: `.gMajor`, `.fSharpMinor`.
- ``TimeSignature`` takes numbers, or `.commonTime` and `.cutTime`.
- ``Tempo`` is beats per minute, a quarter note a beat unless you say otherwise.
- ``DefaultNoteLength`` changes the length a note has when none is written and none comes before it.

## Topics

### Notes and rests

- ``Note``
- ``Rest``
- ``Chord``
- ``NoteLength``
- ``LengthSettable``
- ``NoteLetter``

### Groups

- ``Tuplet``
- ``Grace``
- ``BeamBreak``
- ``Overlay``
- ``Layer``

### Lyrics and verses

- ``Lyrics``
- ``Verses``

### Header

- ``ReferenceNumber``
- ``Title``
- ``Subtitle``
- ``Composer``
- ``Origin``
- ``Rhythm``
- ``RhythmStyle``
- ``Key``
- ``TimeSignature``
- ``Meter``
- ``DefaultNoteLength``
- ``Tempo``
