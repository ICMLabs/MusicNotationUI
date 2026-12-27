# Cheat sheet

The DSL on one page, with a link to the article for each part.

## A complete score

```swift
Title("Cheat Sheet"); Composer("Trad."); Key(.gMajor); TimeSignature(4, 4); Tempo(100)
Voice("Tune") {
    Measure { Note(.g); Note(.a).eighth; Note(.b).eighth; Note(.d, octave: 5).half }
    Measure { Chord([.g4, .b4, .d5]).half; Rest(.quarter); Note(.f, accidental: .sharp) }
    Repeat {
        Measure { Notes(.g, .a, .b, .c).eighth; Note(.d, octave: 5).half.staccato() }
    }
    Measure { Note(.g).whole.fermata() }.barline(.final)
}
```

![The cheat sheet's score.](doc-cheatSheet)

Wrap those lines in `Score { … }` to keep the score, or in `ScoreView { … }` to show it.

## How a score nests

| Level | Holds | Examples |
|---|---|---|
| ``Score`` | header fields, settings, voices and staves | ``Title``, ``Key``, ``TimeSignature``, ``Tempo``, ``Setting``, ``Voice``, ``GrandStaff`` |
| ``Voice`` | measures and voice-level items | ``Measure``, ``Repeat``, ``Ending``, ``Lyrics``, ``SystemBreak`` |
| ``Measure`` | notes and what sits between them | ``Note``, ``Rest``, ``Chord``, ``Tuplet``, ``Slur``, ``Segno`` |
| ``Chord`` | notes | ``Note`` |

Putting something at the wrong level is a compile error that says where it belongs.

## Notes

| Write | For |
|---|---|
| `Note(.c)` | C in the voice's octave (4 unless the voice or measure says otherwise) |
| `Note(.c, octave: 5)`, `Note(.c5)` | C one octave up |
| `Note(.f, accidental: .sharp)`, `Note(.eb4)`, `.altered(sign)` | accidentals |
| `Measure { .c4; .e4.half; .fs4; .rest(.quarter); .chord(.c4, .e4, .g4) }` | the short form: a pitch name is the note |
| `.whole` `.half` `.quarter` `.eighth` `.sixteenth` | lengths; a note with none takes the one before it |
| `.dottedHalf`, `.dotted`, `.dots(2)`, `.length(.custom(3, 4))` | dotted and other lengths |
| `Rest()`, `Rest(.half)`, `Rest(measures: 2)` | rests |
| `Chord([.c4, .e4, .g4])`, `Chord { … }` | chords |
| `Tuplet(3, inTimeOf: 2) { … }` | tuplets |
| `Note(.d5).grace(.c5)`, `Grace(main: …) { … }` | grace notes |
| `.tied()` | a tie to the next note |
| `Lyrics("Hap-py birth-day")`, `.lyric("la")` | words under a voice's notes, or under one note |

See <doc:WritingNotes>.

## Marks

| Write | For |
|---|---|
| `.staccato()` `.accent()` `.tenuto()` `.marcato()` | articulations |
| `.trill()` `.mordent()` `.turn()` `.roll()` `.fermata()` | ornaments |
| `.marked(mark)`, `.marked(mark, isOn)` | a mark held in a variable |
| `.p` `.mf` `.ff` `.dynamic(.sfz)` | dynamics |
| `Slur { … }`, `Crescendo { … }`, `Decrescendo { … }` | slurs and hairpins |
| `.chordSymbol("G7")`, `.words("dolce")` | text over the note |

See <doc:MarksAndDynamics>.

## Structure and layout

| Write | For |
|---|---|
| `Repeat { … }`, `Ending(1) { … }` | repeats and endings |
| `Segno()`, `Coda()`, `Fine()`, `DaCapo(al: .fine)`, `DalSegno(al: .coda)` | navigation |
| `GrandStaff { … }`, `StaffGroup(.bracket) { … }`, `Staff { … }` | several staves |
| `.clef(.bass)`, `.instrument(.violin)` | a voice's clef and sound |
| `SystemBreak()`, `Setting(.barsPerLine(2))`, `Setting(.staffWidth(500))` | line breaks and layout |
| `.font("Georgia")`, `.font("Georgia", for: .title)` | the font of all the score's text, or of one kind |
| `TextBlock("Play gently.")`, `Verses("…")` | text above or between lines, and verses after the music |

See <doc:StavesAndLayout> and <doc:RepeatsAndNavigation>.

## Helpers

| Write | For |
|---|---|
| `Notes(.c, .d, .e).eighth` | a run of notes |
| `Measure(.g4, .b4, .d5, .b4).quarter` | a bar that is one run of notes |
| `Scale(.d4, .major)` | a scale |
| `Chord(.g3, 7)` | a chord by quality |
| `.inv1`, `.inv(n)`, `.over(.e3)` | an inversion, a slash chord |
| `.c4 + .majorThird` | a pitch an interval away |
| `PitchSet(.c4, .e4, .g4)` | a set of pitches to combine and move |
| `Progression(romanNumerals: "I vi IV V7", in: .cMajor)` | chords from Roman numerals |
| `set.parallel`, `.relative`, `.leadingToneExchange` | the chord moves: C to Cm, Am, Em |
| `score.range(of: "Violin")` | a voice's lowest and highest note |
| `Voice("S") { … }.playableRange(.c4 ... .a5)` | warn about notes outside your own range |
| `.arpeggiate()`, `.arpeggio(.up, .eighth)` | rolled and broken chords |
| `motif.transposed(steps: 2, in: .cMajor)`, `.retrograde`, `.inverted(around:in:)` | motif transforms |
| `RhythmPattern("q. q. q").notes(.c4, .e4, .g4)` | a rhythm given pitches |
| `Measure { … }.copies(2)`, `Phrase { … }.copies(2)` | written-out repeats |

See <doc:WritingHelpers>.

## Show, play and export

| Write | For |
|---|---|
| `ScoreView(score: tune)` | draw it |
| `ScoreView(score: tune).highlighting(player)` | light the notes as they play |
| `try await player.play(tune, transpose: 2, loop: true)` | play it |
| `Accompaniment(.waltz)`, `BeatAccents(downbeat: 110)` | a band from the chord symbols, and louder strong beats |
| `tune.toSVG()`, `tune.toMIDI()`, `tune.toPDF()` | export it |
| `Image(music: .trebleClef)` | a music sign in your app's own text |

See <doc:PlayingAndExporting> and <doc:MusicSignsInText>.
