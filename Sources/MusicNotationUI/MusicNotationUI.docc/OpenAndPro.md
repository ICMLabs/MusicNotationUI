# Open and Pro

What this package does, and what MusicNotationUI Pro adds.

## Overview

MusicNotationUI comes in two editions with the same `Score { }` DSL. An app written against this package
compiles unchanged against MusicNotationUI Pro.

This package **shows and plays** music:

- Engraving of every voice, staff group and grand staff the DSL writes, matching abcjs 6.7.3.
- ``ScoreView``, built from the `Score { }` DSL. The view is for reading: it fits the music to its width, and VoiceOver
  reads it. Put a long score in a `ScrollView`.
- Playback with a highlight, playback transpose, mute and solo, loop and count-in.
- General MIDI instruments, beat accents and chord accompaniment, played with real instruments and drums on the Mac and
  iPad alike, from GeneralUser GS, the General MIDI SoundFont built into the package. The sounds are fixed: this
  package can't load another SoundFont.
- Export to SVG and PDF.
- Writing helpers that turn into plain notes: scales, chord qualities, arpeggios, motifs and rhythm patterns.
- Your choice of font for each kind of text, with a picker of the installed ones, and music signs in your app's own text.
- MusicTheoryCore: pitches, intervals, keys and chord qualities.

Music is written as Swift. This package doesn't read ABC text, as a file or as strings in the DSL: that is in MusicNotationUI Pro.

## What MusicNotationUI Pro adds

MusicNotationUI Pro uses ICM Labs' native engine and adds the features that **create, edit, connect and
exchange** music:

- Your own instrument sounds: the same built-in SoundFont, or any SoundFont or DLS file you supply in its place,
  bundled with your app or downloaded at runtime (`SoundBank`, `.soundBank(_:)`), and audio files in WAV or M4A from a score that is never drawn (`toAudio(_:)`).
- Interaction: tapping and selecting notes, dragging a note to a new pitch, and context menus.
- MusicInputKit: MIDI in and out, and note entry.
- MusicToolsKit: metronome, drone, practice timers, backing tracks and a speed trainer.
- Import from MusicXML, MIDI files and iReal Pro.
- ABC text: open a tune, share one, or write a measure as a string of ABC.
- Export to MIDI files, MusicXML and EPUB, batch export, and a command-line tool.
- Transforms on a built score: slicing, appending, parts, comparison and analysis (key, harmony, voice leading).
- Notation beyond abcjs: styled noteheads, tremolos and microtones.
- A full music-theory library, with pitch sets, chord moves, key estimation and analysis.
- A commercial license and priority support.
