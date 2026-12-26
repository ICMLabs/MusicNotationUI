# Repeats and navigation

Repeat signs, first and second endings, and the segno, coda and *D.C.* and *D.S.* jumps.

## Repeats and endings

``Repeat`` puts repeat signs around its measures. ``Ending`` marks the measures played on a given time through.

```swift
TimeSignature(3, 4)
Voice {
    Repeat {
        Measure { Note(.g); Note(.b); Note(.d, octave: 5) }
    }
    Ending(1) { Measure { Note(.g); Note(.a); Note(.b) } }
    Ending(2) { Measure { Note(.g).dottedHalf }.barline(.final) }
}
```

![A repeat with first and second endings.](doc-repeats)

The endings can also come last inside the `Repeat`; they play the same. The last
ending's bracket runs to the next double or final bar line, so where music follows, end it with `.barline(.double)`.

`Ending(1, 2) { … }` is played on both the first and second times. `.barline(_:)` changes the bar line that ends a
measure: `.double`, `.final` and others. This edition draws `.dotted` as a plain bar line, and ``Score/diagnostics`` says so.

## Jumps

``Segno``, ``Coda`` and ``Fine`` mark places in the music; ``DaCapo`` and ``DalSegno`` jump back to the start or to the
segno, optionally playing on to the fine or the coda.

```swift
TimeSignature(4, 4)
Voice {
    Measure { Segno(); Note(.c); Note(.e); Note(.g); Note(.e) }
    Measure { Note(.f).half; Note(.d).half; Fine() }
    Measure { Note(.c).whole; DalSegno(al: .fine) }
}
```

![A segno, a fine and a D.S. sign](doc-navigation)

Playback follows repeats and endings, but not the jumps: they are drawn, and the music plays straight through
once. Where a jump can be written as a repeat with endings, write it that way to hear it. 
[Known abcjs issues](https://github.com/ICMLabs/MusicNotationUI/blob/main/Docs/KNOWN-ABCJS-ISSUES.md) lists this and
other behavior you may run into.

## Topics

### Repeats

- ``Repeat``
- ``Ending``
- ``Barline``
- ``BarlineModel``

### Jumps

- ``Segno``
- ``Coda``
- ``Fine``
- ``DaCapo``
- ``DalSegno``
- ``JumpTarget``
