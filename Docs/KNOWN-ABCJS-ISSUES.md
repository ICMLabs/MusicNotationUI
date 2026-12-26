# Known abcjs behavior in the open edition

The open edition draws and plays exactly what abcjs 6.7.3 produces for the ABC it is given.
The engine is abcts in `abcjs-strict` mode, and its SVG and MIDI files are byte-identical to abcjs's for every
fixture in this package. The items below are therefore abcjs's behavior. Some of them may surprise a
developer, so each one is written down here.

Each entry gives what you see, a minimal repro, and a workaround where one exists. It also links an upstream
abcjs issue where a search found one (searched 2026-12-14; nothing was filed or commented on). Repros are ABC,
because that is what reaches abcjs; the DSL writes the same ABC.

## Output post-processing removed (2026-12-14)

Earlier builds of the open edition changed abcjs's MIDI file after it was written. That is gone. The MIDI is
now abcjs's file, byte for byte.

| Removed | What it did | Now |
|---|---|---|
| `MIDIFix` channel rewrite | Moved each track's program change from channel 0 to the track's own channel | abcjs's channel 0, see [Program changes on channel 0](#program-changes-are-written-on-channel-0) |
| `MIDIFix` drum shift-back | Undid `soundTranspose` on channel 9 and on the count-in | Not needed. abcjs already leaves a `clef=perc` voice and the count-in alone. The shift-back hid an abcts bug (abcts transposed `clef=perc` voices), which is now fixed in abcts. A drum-channel voice without the percussion clef now moves, as in abcjs: see [below](#a-drum-channel-voice-without-the-percussion-clef-is-transposed) |

`MIDIFix.swift` was deleted. Its tests now pin abcjs's behavior instead (`SoundOptionTests` in
`Tests/MusicNotationUITests/DSLTests.swift`).

## Sound

### Program changes are written on channel 0
- **What you see:** in a score with two instruments, both program changes are on MIDI channel 0. A General MIDI
  player gives the instrument to channel 0 and leaves the other voice's channel on its default (piano).
- **What you hear in `ScorePlayer`:** each voice on its own instrument. The player takes every note's instrument
  from the engine, not from the file's program changes, so only an exported MIDI file is affected.
- **Repro:**
  ```
  X:1
  L:1/4
  K:C
  V:1
  %%MIDI program 73
  c d e f|
  V:2
  %%MIDI program 42
  C D E F|
  ```
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** none in the DSL for the file. In a score with one instrument (or one voice) the file is right too:
  its program is on channel 0, its own channel.
- **Upstream:** no issue found that names the channel. [paulrosen/abcjs#919](https://github.com/paulrosen/abcjs/issues/919)
  ("Play Multiple Instruments Simultaneously") reports a symptom that may be related.

### A mid-tune program change takes effect at the start of the track
- **What you see:** in the MIDI file, a `%%MIDI program` partway through a voice does not switch the instrument at
  that point. The track's last program change is written at tick 0, so it applies to the whole voice. `ScorePlayer`
  does switch there.
- **Repro:** `X:1\nL:1/4\nK:C\nc d e f|\n%%MIDI program 40\ng a b c'|`. The whole file plays as program 40.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** give each instrument its own voice.
- **Upstream:** none found.

### The accompaniment has one instrument in the file
- **What you see:** `Accompaniment(_:bass:chords:)` with two instruments writes its bass and chords on one track, with
  the chords' program for both. `ScorePlayer` plays each on its own instrument.
- This is abcjs 6.7.3 behavior; the MIDI file is abcjs's, unchanged.

### A drum-channel voice without the percussion clef is transposed
- **What you see:** with `soundTranspose`, a voice moved to the drum channel by `%%MIDI channel 10` moves with
  everything else, so it plays different drums. A voice with `clef=perc` and the count-in clicks do not move.
- **Repro:** `V:2` + `%%MIDI channel 10` + `C D E F|`, played with `soundTranspose: 2`.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** declare drum voices with the percussion clef (`clef=perc`).
- **Upstream:** none found.

### `%%MIDI gchordoff` in the header is ignored, and `gchordoff` can leave stray notes
- **What you see:** a header `%%MIDI gchordoff` does not silence the chord backing. After a `%%MIDI gchord`
  pattern that uses `ghij`, turning the backing off can leave notes at MIDI pitch 0, 1 or 15.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** the DSL writer silences the backing with `%%MIDI gchord z`, not `gchordoff`. Hand-written ABC
  should do the same.
- **Upstream:** [abcjs-music/obsidian-plugin-abcjs#51](https://github.com/abcjs-music/obsidian-plugin-abcjs/issues/51)
  reports `gchordoff` not working in a plugin built on abcjs. No issue found on abcjs itself.

### A tuplet of mixed lengths plays too long or too short
- **What you hear:** when a tuplet holds as many notes and rests as its number, but not all of one length, its last note
  fills up the number times the *first* note's length. In `(3:2:3C3/2D/2E` the E lasts two and a half times
  as long as it should, and everything after it in that voice is late: the voices stay apart to the end. The playback cursor agrees with the sound.
- **Repro:** `X:1\nM:4/4\nL:1/8\nK:C\n(3:2:3C3/2D/2E G6|`. G starts a beat and a half into the bar, not one beat.
- **In the DSL:** `Score.diagnostics` has a `tuplet-timing` warning for each one.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** a tuplet with fewer or more notes than its number is timed right, so up to a quadruplet write both numbers
  doubled: `Tuplet(6, inTimeOf: 4)` for `Tuplet(3, inTimeOf: 2)`. It is drawn with a 6. (abcjs reads no number above 9.)
- **Upstream:** not searched.

### D.C., D.S. and Fine are drawn but not played
- **What you see:** `!D.C.!`, `!D.S.!`, `!fine!` and the coda signs are drawn. Playback runs through the tune once,
  without the jump. The playback cursor and the sound agree: both stop at the end of the single pass.
- **Repro:** `X:1\nL:1/4\nK:C\nc d e f|!fine!g a b c'|!D.C.alfine!c4|]`, which plays 9 notes, not 13.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** use repeats (`|: … :|` and endings) where the jump can be written as one; abcjs plays those.
- **Upstream:** none found.

### Rolls, grace notes, arpeggios and chord backing play the abcjs way
- **What you hear:** `!roll!` plays the note three times; a grace note takes half of its main note;
  an `!arpeggio!` chord's notes sound together; chord symbols are voiced as abcjs voices them.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** none.

### Only the first tune of a multi-tune string is drawn or played
- **What you see:** an ABC string holding `X:1 …` and `X:2 …` shows and plays only tune 1.
- This is abcjs 6.7.3 behavior (`renderAbc` into a single target, and `getMidiFile` on a string). MusicNotationUI
  renders abcjs output unchanged.
- **Workaround:** pass one tune per `Score`.

## Drawing

### A double quote in the title: the one place the SVG differs from abcjs's
- **What you see:** nothing wrong. abcjs writes the title's `"` as it is inside the SVG's `aria-label="…"`, and keeps control
  characters, so its SVG isn't valid XML and draws nothing. `toSVG()` writes `&quot;` there and leaves the control
  characters out. It also writes `&#160;` for abcjs's `&nbsp;`. Every other byte is abcjs's.

### A percent sign is drawn full width
- **What you see:** `Title("100% Swing")` is drawn with a wide `％`.
- In ABC a `%` hides the rest of its line, so the DSL writes `\%`, which abcjs turns into the full-width sign. A
  `TextBlock` keeps the plain one.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.

### A dotted bar line `.|` is drawn as a staccato dot; `!staccato!` is not drawn
- **What you see:** `.|` draws a staccato dot and no bar line. The decoration spelling `!staccato!` draws nothing:
  the repro's SVG has one `scripts.staccato` and one bar line.
- **Repro:** `X:1\nL:1/4\nK:C\nc d .| e !staccato!f|`
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** the DSL writer spells staccato as `.` before the note, and writes a plain bar where a dotted one
  was asked for.

### `%%text` and `%%begintext`
- abcjs draws a `%%begintext … %%endtext` block as one `<text>` with a `<tspan>` per line. The open edition now draws
  every line. (Earlier builds drew only the first; that was our drawing code, not abcjs.) The DSL writer emits one
  `%%text` per line, a choice made before that fix. It draws the same and is kept.

### A long title is cut off in a narrow score
- **What you see:** with a small `%%staffwidth` (for example 200), the title runs past the page's right edge and is
  clipped, because abcjs sizes the page by the staff, not by the title.
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** keep the default width or shorten the title. At the default width the title fits. (Earlier
  builds also clipped there; that was our cropped frame, now fixed.)

### Lyrics can sit close together
- **What you see:** abcjs spaces lyric syllables using its own text-width tables. In a tight bar, neighboring
  words can touch ("andthrough").
- This is abcjs 6.7.3 behavior; MusicNotationUI renders abcjs output unchanged.
- **Workaround:** give the bar more room, for example fewer bars per line.
