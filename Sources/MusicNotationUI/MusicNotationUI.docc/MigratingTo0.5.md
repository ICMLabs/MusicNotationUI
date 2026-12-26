# Migrating to 0.5

Update code written for MusicNotationUI 0.4 to the 0.5 API.

## Overview

Version 0.5 makes the DSL more programmable and gives each idea one spelling, shared with MusicNotationUI Pro. The
old spellings are gone, not deprecated: the compiler points at every line to change, and the tables below give the
new spelling. Nothing that compiles unchanged draws or plays differently, with one exception: ``ScorePlayer``'s
``ScorePlayer/mutedVoices`` and ``ScorePlayer/soloedVoices`` now apply at once while playing, instead of at the next
`play`.

Later versions changed some names again: see the
[changelog](https://github.com/ICMLabs/MusicNotationUI/blob/main/CHANGELOG.md).

## New

- Your own components: a type that adopts ``ComposedComponent`` stands for its `body`, written with the builder of
  its level (`@MeasureBuilder var body`). See <doc:ProgrammingMusic>.
- An optional component in any builder adds nothing when it's `nil`. ``StaffBuilder``, ``StaffGroupBuilder`` and
  ``OverlayBuilder`` now take `if`, `switch` and `for`, as the other builders do.
- `Voice { … }` makes a voice without a name; the score numbers it.
- `Score.font(_:for:)` sets the font of several kinds of text at once.
- ``Grace`` takes a ``Chord`` as its main note, and `slashed: true` draws an acciaccatura:
  `Grace(main: Chord(.c4, .major), slashed: true) { Note(.b3) }`.
- A ``RhythmicNotes`` (what `pattern.notes(…)` makes) takes the note modifiers: `.staccato()`, `.f`, `.tied()`.
- ``Origin`` takes any string, or a `LocalizedStringResource` looked up in your app's string catalog.

## Settings

| 0.4 | 0.5 |
|---|---|
| `Setting(.titleFont(spec))` | `Setting(.font(spec, for: .title))` |
| `Setting(.subtitleFont(spec))`, `.composerFont`, `.tempoFont` | `Setting(.font(spec, for: .subtitle))`, `for: .composer`, `for: .tempo` |
| `Setting(.wordsFont(spec))` | `Setting(.font(spec, for: .verses))` |
| `Setting(.lyricsFont(spec))`, `.chordSymbolFont`, `.annotationFont`, `.barNumberFont` | `Setting(.font(spec, for: .lyrics))`, `for: .chordSymbols`, `for: .annotations`, `for: .barNumbers` |
| `Setting(.scale(0.8))` | `Setting(.scaleEffect(0.8))` |
| `FontSpec(…, box: true)`, `spec.box` | `FontSpec(…, isBoxed: true)`, `spec.isBoxed` |

## Writing music

| 0.4 | 0.5 |
|---|---|
| `Notes(.c, .e, .g).rhythm("3(e e e) h")` | `RhythmPattern("3(e e e) h").notes(.c4, .e4, .g4)` |
| `Scale(…).ascending`, `.descending`, `.roundTrip` | `Scale(…).direction(.up)`, `.direction(.down)`, `.direction(.upAndDown)` |
| `scale.direction = .down` (and `limit`, `octaveCount`, `startDegree`) | read-only: use `.direction(_:)`, `.first(_:)`, `.octaves(_:)`, `.from(_:)` |
| `phrase.count` | `phrase.copyCount` |
| `grace.main` is a ``Note`` | `grace.main` is the ``Note`` or ``Chord``: `grace.main as? Note` |

## Playback and diagnostics

| 0.4 | 0.5 |
|---|---|
| `score.play(rate: 0.8)` | `let player = try await score.play()`, then `player.rate = 0.8` |
| `DSLDiagnostic.Code.measureDuration` | `.measureLength` (its `rawValue` is unchanged) |
