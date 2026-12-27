# Harmony

Intervals, pitch sets, chord moves, inversions, slash chords, Roman-numeral progressions and ranges. Like the
other helpers, each one writes plain notes.

## Intervals

Add or subtract a named interval to move a pitch. The result is spelled by the interval, so C4 up a major third is
E4, and C4 up an augmented fourth is F♯4, not G♭4:

```swift
Measure { Note(.c4); Note(.c4 + .majorThird); Note(.c4 + .perfectFifth); Note(.c5 - .minorSecond) }
```

The names run from `.perfectUnison` and `.minorSecond` to `.octave` and `.majorThirteenth`, with `.tritone` for the
augmented fourth. `Interval(number:quality:)` builds any other.

## Pitch sets

A `PitchSet` holds sounding pitches, lowest first, each once. Combine sets, move them by an interval, and draw one
as a chord or as single notes:

```swift
let cMajor = PitchSet(.c4, .e4, .g4)
let aMinor = PitchSet(.a3, .c4, .e4)
```

```swift
Measure { Chord(cMajor).half; Chord(cMajor + .perfectFifth).half }
Measure { Chord(cMajor.union(aMinor)).half; Chord(cMajor.intersection(aMinor)).half }
```

- `union(_:)`, `intersection(_:)` and `subtracting(_:)` combine sets. C♯4 and D♭4 count as the same pitch, so
  two spellings of one sound are kept once.
- `+` and `-` move every pitch by an interval.
- `pitchClasses` lists the pitch classes the set uses, 0 to 11 with C as 0, whatever the octave.
- `Chord(_:)` and `Notes(_:)` write a set; `chord.pitchSet` reads one back.

## Chord moves

Three moves turn a major or minor triad into another by moving one note a step, the changes film scores lean on.
Each keeps the voicing and returns `nil` unless the set is a major or minor triad:

```swift
Measure { Chord(cMajor).half; Chord(cMajor.parallel!).half }
Measure { Chord(cMajor.relative!).half; Chord(cMajor.leadingToneExchange!).half }
```

- `parallel` swaps major and minor on the same root: C to C minor.
- `relative` goes to the relative minor or major: C to A minor, A minor to C.
- `leadingToneExchange` goes from a major triad to the minor triad on its third, or back: C to E minor.

## Inversions and slash chords

`.inv1`, `.inv2` and `.inv3` (or `.inversion1` and so on) move a chord's lowest notes up an octave. `.inv(n)` takes
the inversion as a number, 0 for none, when it comes from a picker or a loop. `.over(_:)` puts a bass note under a
chord and adds it to the chord symbol after a slash:

```swift
Measure { Chord(.c4, .major).quarter; Chord(.c4, .major).inv1; Chord(.c4, .major).inv2; Rest() }
Measure { Chord(.c4, .major).chordSymbol("C").over(.e3).half; Chord(.g3, 7).chordSymbol("G7").over(.b2).half }
```

## Progressions

``Progression`` reads Roman numerals in a major or minor key and gives the chords and their chord symbols:

```swift
let progression = Progression(romanNumerals: "I vi ii7 V7 I", in: .cMajor)!
```

```swift
Voice("Piano") {
    for (chord, symbol) in zip(progression.chords, progression.symbols) {
        Measure { chord.chordSymbol(symbol).whole }
    }
}
```

- Upper case is a major chord and lower case a minor one. `°` (or `o`) makes it diminished, `ø` half-diminished
  and `+` augmented.
- `7` adds a seventh: a dominant one on an upper-case numeral, a minor one on a lower-case numeral. `maj7` adds a
  major seventh.
- `6` and `64` invert a triad; `65`, `43` and `42` invert a seventh chord.
- A leading `♭` (or `b`) or `♯` (or `#`) moves the root: `♭VII` in C is B♭.
- `V/V` is an applied chord, the dominant of the dominant. `N6` is the Neapolitan sixth.
- In a minor key, `V` and `vii°` stand on the raised leading tone, as in harmonic minor.

The chords are in close position, starting in the octave above middle C, and written for the key you give: no
accidental where the key signature supplies it. The initializer returns `nil` for a numeral it can't read, or for a
modal key.

## Ranges

``Score/range(of:)`` gives the lowest and highest note a voice sounds, or the whole score's:

```swift
Voice("Violin") {
    Measure { Notes(.g3, .b3, .d4, .g4) }
}.instrument(.violin)
```

```swift
violin.range(of: "Violin")   // G3...G4
```

A voice played on an instrument (`.instrument(.violin)`) is checked against what that instrument can play.
A note outside it gets an `out-of-range` warning in ``Score/diagnostics``, one for each bar, such as "D3 is
outside the voice's range, G3–A7". `InstrumentSound.range` gives each range, at sounding pitch.

The built-in ranges are generous: they flag notes the instrument can't play, not ones a beginner would avoid.
Set your own with `.playableRange(_:)`, for a player's limits, a singer, or an instrument the table doesn't
know. It replaces the instrument's range, and works on a voice with no instrument:

```swift
Voice("Soprano") { Measure { Notes(.c4, .e4, .g4, .c5) } }.playableRange(.c4 ... .a5)
```

The Pro edition also reads the augmented sixths (`It+6`, `Fr+6`, `Ger+6`) and names a chord from its notes.

## Topics

- ``Progression``
- ``Chord``
