# Known abcjs behavior

MusicNotationUI draws and exports what abcjs 6.7.3 does: its engine, abcts, is a port of abcjs, and for every score in this
package's tests the drawing and the notes it plays are abcjs's byte for byte. Some of that behavior may surprise you, so it is listed
here with a workaround where there is one. Where the package differs from abcjs on purpose, the entry says so.

The examples are Swift. You never write ABC with this package, though it is what the engine reads: MusicNotationUI Pro reads
ABC text, this package doesn't.

Links to abcjs issues are from a search on 2026-12-14.

## Sound

### D.C., D.S. and Fine are drawn but not played
- **What you hear:** the music plays straight through once. The highlight does the same.
  ```swift
  Voice {
      Measure { Notes(.c, .d, .e, .f); Fine() }
      Measure { Note(.g).whole; DaCapo(al: .fine) }
  }
  ```
- **Workaround:** write the jump as a `Repeat` with `Ending`s where you can; those are played.

### A tuplet of mixed lengths plays too long or too short
- **What you hear:** when a tuplet holds as many notes and rests as its number, but not all of one length, its last note
  fills up the number times the *first* note's length. Everything after it in that voice is late or early, to the end.
  ```swift
  Tuplet(3, inTimeOf: 2) { Note(.c).dottedEighth; Note(.d).sixteenth; Note(.e).eighth }
  ```
- `Score.diagnostics` has a `tuplet-timing` warning for each one.
- **Workaround:** a tuplet with fewer or more notes than its number is timed right, so up to a quadruplet write both numbers
  doubled: `Tuplet(6, inTimeOf: 4)` for `Tuplet(3, inTimeOf: 2)`. It is drawn with a 6. No number may be above 9.

### A whole-bar rest after a time signature change keeps the first bar's length
- **What you hear:** `Rest(1)` in a 3/4 bar of a piece that began in 4/4 is silent for four beats, not three. Everything after
  it in that voice is late, to the end.
- **Workaround:** write the rest's length: `Rest().dottedHalf` fills a 3/4 bar.

### Rolls, grace notes, arpeggios and chord symbols play the abcjs way
- **What you hear:** `.roll()` plays the note three times; a grace note takes half of its main note; the notes of an
  `.arpeggio()` chord sound together; chord symbols are voiced as abcjs voices them.
- **Workaround:** `.arpeggio(.up, .eighth)` writes a broken chord out as notes, which are played one by one.

## Drawing

### A dotted bar line is drawn as a plain one
- **What you see:** `.barline(.dotted)` and `Barline(.dotted)` draw a plain bar line. abcjs has no dotted one.
- `Score.diagnostics` has a `dotted-barline` warning for each measure with one.

### A double quote in the title: the one place the SVG differs from abcjs's
- **What you see:** nothing wrong. abcjs writes the title's `"` as it is inside the SVG's `aria-label="…"`, and keeps control
  characters, so its SVG isn't valid XML and draws nothing. `toSVG()` writes `&quot;` there and leaves the control
  characters out. It also writes `&#160;` for abcjs's `&nbsp;`. Every other byte is abcjs's.

### A percent sign is drawn full width
- **What you see:** `Title("100% Swing")` is drawn with a wide `％`. A `TextBlock` keeps the plain one.

### A long title is cut off in a narrow score
- **What you see:** with a small width, such as `Setting(.staffWidth(200))`, the title runs past the page's right edge and is
  cut off, because abcjs sizes the page by the staff.
- **Workaround:** keep the default width, shorten the title, or give it a smaller font:
  `Setting(.font(FontSpec(family: "Times", size: 12), for: .title))`.

### Lyrics can sit close together
- **What you see:** in a tight bar neighboring words can touch ("andthrough"): abcjs spaces the notes, not the words.
- **Workaround:** give the bars more room with fewer to a line: `Setting(.barsPerLine(2))`.
