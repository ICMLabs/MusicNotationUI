# Marks and dynamics

Articulations, ornaments, dynamics, hairpins, slurs, chord symbols and text on the notes.

## Marks on a note

Each mark is a modifier on a ``Note`` or a ``Chord``, and they chain: `Note(.c).half.staccato().p`.

```swift
Measure { Note(.c).staccato(); Note(.d).accent(); Note(.e).tenuto(); Note(.f).marcato() }
Measure { Note(.g).trill(); Note(.a).mordent(); Note(.b).turn(); Note(.c, octave: 5).fermata() }
Measure { Note(.c).p; Note(.e).mf; Note(.g).f; Note(.c, octave: 5).dynamic(.sfz) }
Measure { Note(.g).chordSymbol("G7"); Note(.f).words("dolce"); Note(.e).half.breathMark() }
```

![Articulations, ornaments, dynamics and text.](doc-marks)

- Articulations: `.staccato()`, `.accent()`, `.tenuto()`, `.marcato()`, `.upBow()`, `.downBow()`.
- Ornaments: `.trill()`, `.mordent()`, `.turn()`, `.roll()`, `.fermata()`, `.breathMark()`.
- Dynamics: `.pppp` through `.ffff`, and `.sfz`, or `.dynamic(_:)` with a ``Dynamic``.
- Text: `.chordSymbol(_:)` above the staff, `.words(_:)` above the note.

Each articulation and ornament takes a `Bool`, so a mark can follow your data: `Note(.c).staccato(isShort)`.
`false` takes the mark away. On a note, it also wins over the mark of the `Notes`, `MusicGroup` or `Phrase` around it.

A ``Rest`` takes `.fermata()`, `.breathMark()`, `.chordSymbol(_:)` and dynamics too.

## Slurs and hairpins

``Slur``, ``Crescendo`` and ``Decrescendo`` wrap the notes they span, within a measure.

```swift
Measure { Slur { Note(.c); Note(.d); Note(.e) }; Note(.f) }
Measure { Crescendo { Note(.c); Note(.e); Note(.g); Note(.c, octave: 5) } }
Measure { Decrescendo { Note(.c, octave: 5).half; Note(.g).half } }
```

![A slur, a crescendo and a decrescendo.](doc-spans)

``Diminuendo`` is another name for ``Decrescendo``.

## Topics

### Marks

- ``NoteMarkable``
- ``NoteMark``
- ``Dynamic``
- ``Words``

### Spans

- ``Slur``
- ``Crescendo``
- ``Decrescendo``
- ``Diminuendo``
