# Changelog

All notable changes to MusicNotationUI are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the package uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html); before 1.0, a minor version may break the API.

## [Unreleased]

### Fixed

Playback and MIDI files only; no drawing in the reference tunes changed.

- A chord name plays every note it names. `add9`, `m9`, `aug`, `7#9`, `7#11`, `13#11`, `maj11`, `maj13`, `m13` and other extended
  or altered names played a plain or wrong chord.
- A repeat starts again in the opening key when the key changes before the repeat sign.
- A chord tied through a chain of chords holds its common notes for the full length, and a tie at the end of a first ending
  no longer lengthens a note that starts the second one.

### Changed

- A whole-bar rest (`Rest(1)`) after a time signature change now lasts as long as the piece's first bar, as in abcjs. Write the
  rest's length instead where the bars differ: see `Docs/KNOWN-ABCJS-ISSUES.md`.

## [0.12.0] - 2026-12-29

### Breaking

One spelling for each thing. The old one is gone; the music is the same.

| Before | Now |
|---|---|
| `Grace(main: Note(.d)) { Note(.c) }` | `Note(.d).grace { Note(.c) }` |
| `Grace(main: Note(.d), slashed: true) { Note(.c) }` | `Note(.d).grace(.slashed) { Note(.c) }` |
| `Chord(.c4, .major).arpeggiate()` | `Chord(.c4, .major).arpeggio()` |
| `Rest(measures: 2)` | `Rest(2)` |
| `Origin("Ireland")` | `Credit(.origin, "Ireland")` |

`Rest(2)` is two whole bars, not two beats.

### Fixed

- `false` takes a mark away: `.staccato().staccato(false)` has no staccato, and `Note(.c).staccato(false)` stays without one in a
  `MusicGroup { … }.staccato()` or `Phrase { … }.staccato()`. Before, `false` only added nothing. The same holds for every
  mark that takes a `Bool`, for `.tied(false)` and for `.marked(mark, false)`.

## [0.11.1] - 2026-12-28

### Fixed

- Words and jump marks before, or at the end of, an `Overlay`'s layers stay where they are written. Layers of different lengths
  are reported.
- `Notes(…).lyrics(…)` keeps its syllables when transposed by steps or inverted.
- `augmented(by:)` and `diminished(by:)` on a list of measure parts also scale the notes, chords and rests that take the length
  before them.
- Values music can't have are reported in `Score.diagnostics` as `invalid-value`: a tempo or length of 0, a 4/0 meter, an empty
  chord (now written as a rest), and two voices with one name. A `RhythmPattern` inside a `Phrase` reports what it can't read.
- VoiceOver's "Sheet music" follows the reader's language (French and German so far).
- `Interval.octave.inverted()` is a unison.
- The engine's notices ship beside it.

## [0.11.0] - 2026-12-27

### Breaking

This package shows and plays music; exchanging files with other apps and analyzing chords are in MusicNotationUI Pro. These
moved there, with the same names:

- `Score.toMIDI()`. `toSVG()` and `toPDF()` stay, and `ScorePlayer` plays as before.
- `PitchSet`, with its `union`, `intersection`, `subtracting`, `parallel`, `relative` and `leadingToneExchange`, and
  `Chord(_: PitchSet)`, `Notes(_: PitchSet)` and `Chord.pitchSet`. Write the pitches themselves: `Chord([.c4, .e4, .g4])`.
  Intervals, inversions, slash chords and `Progression` stay.

## [0.10.0] - 2026-12-27

### Added

- `.inv1`, `.inv2` and `.inv3`, short for `.inversion1`, `.inversion2` and `.inversion3`, which stay.
- `Chord.inv(_:)` takes the inversion as a number, 0 for none, so a picker or a loop can choose it.
- Every choice can be made with a value, so a picker, a switch or a loop can make it:
  - `NoteMark` has its marks as values (`.staccato`, `.trill`), for `.marked(mark)`, `.marked(mark, isOn)` and
    `.marked([.accent, .trill])`.
  - `Notes`, `Measure`, `grace`, `lyrics`, `Ending` and `font(_:for:)` take an array as well as a list with commas.
  - `.dots(n)` on a length, note, chord, rest or run, for 0 to 3 dots, and `.altered(sign)` on a note, pitch or letter.
  - `Note(_:)` takes a `NoteLetter`.
  - `allCases` on `NoteMark`, `NoteLength`, `Dynamic`, `Accidental` and `ChordQuality`.
- `Score.diagnostics` warns with `voicing-skipped` when a chord has too few notes for its inversion, such as
  `.inversion3` on a triad. The chord is still written in its last inversion, as before.

## [0.9.0] - 2026-12-26

### Breaking

- A kind of chord has one short name, as a chart writes it. A number is a kind by itself: `5`, `6`, `7`, `9`, `11`, `13`
  and `69`.

| Before | Now |
|---|---|
| `.dom7`, `.dom9`, `.six`, `.power` | `7`, `9`, `6`, `5` |
| `.minor`, `.min7`, `.min9`, `.minor6`, `.minMaj7` (chords) | `.m`, `.m7`, `.m9`, `.m6`, `.mMaj7` |
| `.halfDim7`, `.dimHalf`, `.sus` | `.m7flat5`, `.sus4` |

- A chord or a scale names its root first, as a chord symbol is read, and a chord's length needs no label. The old forms are
  gone, so rewrite them:

| Before | Now |
|---|---|
| `Chord(.dom7, root: .g3)` | `Chord(.g3, 7)` |
| `Chord(.maj7, root: .b, accidental: .flat)` | `Chord(.bb, .maj7)` |
| `Chord(.major, root: .c, length: .half)`, `Chord(length: .half) { … }` | `Chord(.c, .major, .half)`, `Chord(.half) { … }` |
| `Scale(.dorian, tonic: .d)` | `Scale(.d, .dorian)` |
| `Scale(.major, tonic: .b, accidental: .flat)` | `Scale(.bb, .major)` |

### Fixed

- Transposed music, scales, chords by quality and Roman-numeral progressions play the notes they should when a letter comes
  twice in a bar: `Scale(.chromatic, tonic: .c4)` played C♯ twice instead of C♯ and D. A natural is now written wherever an
  accidental before it in the bar, or the key signature, would change the note. An accidental you write yourself still
  lasts to the end of its bar.
- `transposed(by:)` moves every note from what it sounds in its key and bar. In D major `Note(.f)` is F♯, so up a tone it is
  G♯; it was G. If you put music written for C under another key and transposed it to fit, write its naturals
  (`.f4.natural`), or leave the key out.
- A double quote in a title no longer gives a blank score, an empty PDF and an SVG that isn't XML; nor does a control
  character in any text. This is the one place `toSVG()` differs from abcjs, see `Docs/KNOWN-ABCJS-ISSUES.md`.
- `toPDF()` returns `nil`, and `ScoreView` says the tune could not be drawn, when a drawing can't be read to its end.
- `%` in a title, words, a chord symbol, lyrics or a voice's name no longer removes the text or music after it, and a line
  break in them no longer adds notes or ends the header: it is written as a space.
- Stop, or leaving the page, during a score's loading keeps it from starting; pause holds it at its start until
  `resume()`; and a second `play` replaces the first. The `play` that was called off throws `CancellationError`.
- `mutedVoices` and `soloedVoices` work for a voice whose name has a space, for a score with one voice, and when they are
  set while the score loads.
- `Fine()`, `Segno()`, `Coda()`, `DaCapo()`, `DalSegno()` and `Words(_:)` at the end of a repeated bar, or of an ending, are drawn.
  They were left out.
- Endings written inside a `Repeat` play once each: `Repeat { C; Ending(1) { D }; Ending(2) { E } }; F` plays C D C E F. It
  played C again before F. The last ending no longer has a repeat sign.
- `MusicGroup` and `Phrase`: `.length(_:)` reaches chords and rests, and `.staccato()`, `.accent()`, `.tenuto()` and `.marcato()` reach
  chords. They were skipped, so a chord or rest without a length took another one and moved what came after it.
  `augmented(by:)` and `diminished(by:)` on a list of components change chords and rests too.
- `.lyric("Hello there")` stays under one note, and `.lyric("")` leaves its note without a syllable. Both moved the syllables after them.
- `ScoreView` always ends up with its latest score: a long one still being drawn no longer replaces the one after it, and
  a tune that can't be drawn no longer leaves the one before it on screen.
- `ScoreView` lights the notes of a score drawn with a `visualTranspose`.
- The page stays responsive while a long score's sound is written, at the start and when voices are muted or soloed.
- A phone call on iPhone and iPad, and a change of output that stops the sound, pause the player. When `resume()` can't
  start the sound, the player stays paused and `lastError` says why; `lastError` also tells of a failed mute or solo.

### Added

- Short names for sharps and flats: `.fs5` for `.f5.sharp`, `.bb4` for `.b4.flat`, and `.fs`, `.bb` with no octave. They work
  wherever a pitch, a letter or a note's name does. `.sharp` and `.flat` stay.
- Shorter forms beside the long ones: `Measure(.g4, .b4, .d5, .b4).quarter` for a bar that is one run of notes, and
  `Note(.d5).grace(.c5)` for grace notes that are only pitches. Both take letters too, `Measure(.d, .fs, .a).half`.
- `.length(_:)`, `.quarter` and the rest on a `Measure` set the length of what states none in it.
- A `tuplet-timing` warning in `Score.diagnostics` for a tuplet of mixed lengths, which abcjs plays out of time with the other
  voices. The MIDI stays abcjs's; `Docs/KNOWN-ABCJS-ISSUES.md` has a workaround.
- A `dotted-barline` warning for `.barline(.dotted)`, which is drawn as a plain bar line.

### Documentation

- `RenderOptions.visualTranspose` moves the drawing only, not the sound, and the `Tuplet` and `MusicGroup` examples are right.
- Known abcjs issues lists only what the DSL can write, with Swift examples. The guides say that this package doesn't read ABC
  text, and the README's pictures and the migration guides are up to date.
- On iPhone and iPad your app owns the audio session: set `.playback` to play through the silent switch.

## [0.8.0] - 2026-12-25

### Breaking

- Shorter names for text. The old ones are gone, so rename them:

| Before | Now |
|---|---|
| `TextAnnotation("rit.")` | `Words("rit.")` |
| `.textDecoration("dolce")` | `.words("dolce")` |
| `TextBlock("Verse 2", alignment: .center)` | `TextBlock("Verse 2", .center)` |

### Added

- Every General MIDI instrument by name: `.instrument(.oboe)`, `.instrument(.frenchHorn)`. `InstrumentSound` had 20 of the
  128, whose names stay as they were, and `InstrumentSound.allCases` now lists them for a picker. If you `switch` over
  `InstrumentSound` case by case, add a `default`.
- Fonts by name: `.font("Georgia")` on a score, or `.font("Georgia", size: 20, for: .title)` for one kind of text, and
  `FontSpec(family:)` without a size. Each text keeps its own size unless you give one. `FontSpec.installedFamilies` lists
  the names, `ScoreFontPicker` is a picker of them, and `Score.diagnostics` warns (`missing-font`) of one that isn't installed.
- Music signs for your app's own text: `Image(music: .trebleClef)`, `Label("Loud", music: .forte)` and
  `Text("Count the \(music: .quarterNote)")`. There are 47, named by `MusicSign`. They take the size and color of the text around
  them, and VoiceOver reads their names in English, German and French.

### Fixed

- A score's text is drawn in the font you set. `ScoreView` and `toPDF()` drew every font as Times New Roman or Helvetica;
  now lyrics and chord symbols are also spaced by the font's own widths. A score that sets no font, or one of abcjs's own,
  is drawn exactly as before.
- A font name of several words reaches the exported SVG as it is written: `Gill Sans`, not `Gill-Sans`.
- `ScorePlayer` and `PlayButton` play every voice on the instrument it names. In a score with several instruments, the
  first voice took the last one's instrument and the others played as piano; an accompaniment's bass and chords now
  keep their own as well, and an instrument change partway through a voice happens where it is written. The exported
  MIDI file is unchanged: it stays abcjs's.
- On the Mac, playing a long note no longer risks a crash or a burst of noise. Apple's sampler streams long samples from disk
  and could read outside its own memory; they are now held in memory. iOS doesn't offer that setting, so it still streams.
- Playing a score that holds only rests no longer stops the app.
- Playback no longer goes over full volume, which could make notes crackle. Everything plays quieter than before.

## [0.7.1] - 2026-12-19

### Fixed

- Dense piano chords no longer fall silent after a few bars: the built-in GeneralUser GS pianos now fade out
  within 1.5 s, so they no longer use up the player's 64 voices.

## [0.7.0] - 2026-12-18

### Changed

- Real instruments and drums on iPad as well as the Mac: `ScorePlayer` and `PlayButton` play with GeneralUser GS
  (S. Christian Collins), a General MIDI SoundFont now built into the package, instead of the Mac's system sounds
  and a plain tone on iPad. The sounds are fixed. The SoundFont adds about 32 MB to an app.

## [0.6.2] - 2026-12-18

### Added

- Documentation: Using MusicNotationUI in UIKit and AppKit. Host `ScoreView` in a `UIHostingController` or
  `NSHostingView`; the DSL, `ScorePlayer` and export are plain Swift. Checked on iPad and Mac: the hosted view
  sizes itself to its music.

## [0.6.1] - 2026-12-18

### Changed

- Documentation only, no API changes: the README, the documentation landing page and Getting Started use the
  0.6.0 pitch shorthand; Open and Pro says what this package plays with (Apple's General MIDI set on the Mac, one
  plain tone on iPad, no SoundFonts); the `ForEach` line in 0.6.0's notes is clearer.

## [0.6.0] - 2026-12-17

### Added

- Note shorthand: inside a measure or a chord a pitch name is the note, as in `Measure { .c4; .e4.half; .f4.sharp }`
  and `Chord { .c4; .e4; .g4 }`. `.rest(_:)` and `.chord(_:)` work the same way, `Note.c4` names a note anywhere, and
  `Note` gains `.sharp`, `.flat`, `.natural`, `.doubleSharp` and `.doubleFlat`.
- Using SwiftUI's `ForEach` inside a music builder now explains itself ("ForEach is for views: … write a `for`
  loop") instead of failing with "no exact matches in call to buildExpression".
- `View.highlighting(_:)`: lights the notes a player sounds in every score inside, so it works after `.padding()` or
  any other modifier. A score's own `highlighting(_:)` still wins.
- `PlayButton`: plays a score and reads Stop while it plays, with the same initializers as MusicNotationUI Pro's.
- `View.scorePlayer(_:)`: one player for every `PlayButton` and `ScoreView` inside, stopped when the view goes.
- `ScorePlayer.lastError`: why the last `PlayButton` press failed to start.
- `PlayButton(_:image:score:)`: a play button with an image from your asset catalog, as `Button(_:image:)` has.
- Xcode previews for `ScoreView` and `PlayButton`.

### Changed

- A score's text (title, lyrics, chord symbols) follows Dynamic Type, up to the xxxLarge size.
- Under Differentiate Without Color the notes a player lights are outlined as well as tinted; under Increase
  Contrast the tint is stronger.
- While a score lays out, `ScoreView` shows a progress indicator, which VoiceOver reads as in progress rather than
  as an empty picture. Its "This tune could not be drawn." message is a localizable key.

## [0.5.0] - 2026-12-16

The DSL becomes as programmable as SwiftUI in two more ways, and more of its API is spelled the same as in
MusicNotationUI Pro. The old spellings are removed, not deprecated. The
[Migrating to 0.5](Sources/MusicNotationUI/MusicNotationUI.docc/MigratingTo0.5.md) article lists every change with
its replacement.

### Added

- `ComposedComponent`: your own component, a type with a `body` written with its level's builder. Arrays of
  components are components. The new article "Programming Music the SwiftUI Way" teaches it.
- Optional components in every builder; control flow in `Staff`, `StaffGroup`, `GrandStaff` and `Overlay`.
- `Voice { … }` without a name, numbered by the score.
- `Score.font(_:for:)` and `ScoreText`, the kinds of text a font is set for.
- Grace notes before a chord (`Grace(main: Chord(…))`) and slashed grace notes (`slashed: true`).
- Note modifiers on `RhythmicNotes`.
- `Origin` from any string or a `LocalizedStringResource`; `Note(_:_:)` takes an optional length.

### Changed (behavior)

- `ScorePlayer.mutedVoices` and `soloedVoices` apply at once while playing (they applied at the next `play`).

### Changed (breaking)

- The nine `Setting.Kind` font cases are one: `.font(_:for:)`.
- `Setting(.scale(_:))` is `Setting(.scaleEffect(_:))`; `FontSpec.box` is `isBoxed`.
- `Score.play(rate:transpose:)` is `Score.play(transpose:)`; set `rate` on the returned player.
- `Scale`'s `.ascending`, `.descending` and `.roundTrip` are one modifier, `.direction(_:)`, and its settings are
  read-only.
- `Notes.rhythm(_:)` is removed: write `pattern.notes(…)`.
- `Phrase.count` is `copyCount`; `Grace.main` is any measure component (a `Note` or a `Chord`).
- `DSLDiagnostic.Code.measureDuration` is `measureLength`.

## [0.4.0] - 2026-12-16

A release of breaking changes, so that each idea has one spelling and the same code means the same thing in this
package and in MusicNotationUI Pro. The old spellings are removed, not deprecated. The
[Migrating to 0.4](Sources/MusicNotationUI/MusicNotationUI.docc/MigratingTo0.4.md) article lists every change
with its replacement.

### Changed (behavior)

- `.length(_:)` and `.octave(_:)` on a `MusicGroup` or a `Phrase` set only the notes that state no length or octave;
  a note with its own keeps it. They used to overwrite every note. This compiles unchanged but can draw and play
  different notes.
- `Notes.octave(_:)` moves the run as one, so its first note lands in the octave: `Notes(.b4, .c5, .d5).octave(5)`
  is B5 C6 D6 (it was B5 C5 D5).

### Changed (breaking)

- Octaves on containers are modifiers: `Voice("1") { … }.octave(3)`, `Measure { … }.octave(5)`,
  `Phrase { … }.octave(5)`. The `octave:` parameter of their initializers is removed.
- `Chord.arpeggio(_:_:)` returns `Notes`. `arpeggiateUp(_:)`, `arpeggiateDown(_:)` and `ArpeggioFlattened` are
  removed: use `arpeggio(.up, _:)` and `arpeggio(.down, _:)`.
- One `Direction` enum (`.up`, `.down`, `.upAndDown`) replaces `ScaleDirection` and `ArpeggioDirection`.
- `MusicGroup(measures:)` is removed: use `Phrase { … }`, which gains `transposed(by:)` and `dynamic(_:)`.
  `MusicGroup` goes in a `Measure` only.
- `Note(_:length:)` is removed for pitch constants, and the `length:` parameter of the letter-name initializer is
  removed: use `Note(.c4, .half)` or `Note(.c, .half)`.
- `ScorePlayer.play(_:transpose:loop:countIn:)` loses its `rate:`, `muting:` and `soloing:` arguments: set
  `rate`, `mutedVoices` and `soloedVoices` on the player.
- Renamed: `Progression(_:in:)` to `Progression(romanNumerals:in:)`; `RhythmPattern.with(_:)` to `notes(_:)`;
  `UnitNoteLength` to `DefaultNoteLength`; `GMInstrument` to `InstrumentSound`; `Words` to `Verses`.
- `DSLDiagnostic.code` is a typed `DSLDiagnostic.Code`, so `$0.code == .measureDuration` works.
- Read-only: `Voice.clef`, `Voice.octave`, `Voice.components`. No longer public: `Notes.duration`,
  `Notes.lyricSyllables`, `Scale.duration` (read `writtenLength`).

### Removed

- `ClefKind.perc`: use `.percussion`.
- `NoteMarkable.marked(_:)` is hidden from the documentation and autocomplete.

## [0.3.0] - 2026-12-16

### Added

- `PitchSet`: a set of sounding pitches, with union, intersection, subtraction and interval moves; written as
  `Chord(set)` or `Notes(set)`.
- Inversions (`Chord.inversion1`, `.inversion2`, `.inversion3`) and slash chords (`Chord.over(_:)`).
- `Progression`: chords and chord symbols from Roman numerals in a major or minor key.
- Chord moves: `PitchSet.parallel`, `.relative` and `.leadingToneExchange`.
- Instrument ranges: `Score.range(of:)`, an `out-of-range` warning for notes outside a voice's instrument, and
  `Voice.playableRange(_:)` to set a range of your own.
- A Harmony article.

## [0.2.3] - 2026-12-15

### Changed

- Documentation: what MusicNotationUI Pro adds for sound.

## [0.2.2] - 2026-12-15

### Fixed

- An over-full first or last measure now gets a `measure-duration` warning; only a short one is taken as a pickup.

## [0.2.1] - 2026-12-15

### Added

- A cheat sheet and guides to the DSL in the documentation.

## [0.2.0] - 2026-12-15

### Added

- `ScoreView.highlighting(_:)`: lights the notes a `ScorePlayer` is sounding.

### Fixed

- The demo app's pages were blank.

## [0.1.1] - 2026-12-15

### Fixed

- The demo app compiles with Swift 6.2.

## [0.1.0] - 2026-12-15

First release: the `Score { }` DSL, `ScoreView`, `ScorePlayer`, and export to SVG, MIDI and PDF.
