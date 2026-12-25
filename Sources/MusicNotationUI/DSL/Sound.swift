// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// How a score sounds: General MIDI instruments, beat accents and the accompaniment abcts plays from chord symbols.
// Each is written as a `%%MIDI` line abcts reads, for the player and the exported MIDI file.

/// The sound a voice or accompaniment part plays: the 128 General MIDI programs by name (`.instrument(.oboe)`), the raw
/// value being the program number, counted from 0. For a number an app keeps, use ``Voice/instrument(program:)``.
public enum InstrumentSound: Int, Sendable, Hashable, CaseIterable {
  // Pianos
  /// Acoustic Grand Piano.
  case acousticGrandPiano = 0
  /// Bright Acoustic Piano.
  case brightAcousticPiano = 1
  /// Electric Grand Piano.
  case electricGrandPiano = 2
  /// Honky-tonk Piano.
  case honkyTonkPiano = 3
  /// Electric Piano 1.
  case electricPiano1 = 4
  /// Electric Piano 2.
  case electricPiano2 = 5
  /// Harpsichord.
  case harpsichord = 6
  /// Clavinet.
  case clavinet = 7

  // Tuned percussion
  /// Celesta.
  case celesta = 8
  /// Glockenspiel.
  case glockenspiel = 9
  /// Music Box.
  case musicBox = 10
  /// Vibraphone.
  case vibraphone = 11
  /// Marimba.
  case marimba = 12
  /// Xylophone.
  case xylophone = 13
  /// Tubular Bells.
  case tubularBells = 14
  /// Dulcimer.
  case dulcimer = 15

  // Organs
  /// Drawbar Organ.
  case drawbarOrgan = 16
  /// Percussive Organ.
  case percussiveOrgan = 17
  /// Rock Organ.
  case rockOrgan = 18
  /// Church Organ.
  case churchOrgan = 19
  /// Reed Organ.
  case reedOrgan = 20
  /// Accordion.
  case accordion = 21
  /// Harmonica.
  case harmonica = 22
  /// Tango Accordion.
  case tangoAccordion = 23

  // Guitars
  /// Acoustic Guitar (nylon).
  case acousticGuitarNylon = 24
  /// Acoustic Guitar (steel).
  case acousticGuitarSteel = 25
  /// Electric Guitar (jazz).
  case electricGuitarJazz = 26
  /// Electric Guitar (clean).
  case electricGuitarClean = 27
  /// Electric Guitar (muted).
  case electricGuitarMuted = 28
  /// Overdriven Guitar.
  case overdrivenGuitar = 29
  /// Distortion Guitar.
  case distortionGuitar = 30
  /// Guitar Harmonics.
  case guitarHarmonics = 31

  // Basses
  /// Acoustic Bass.
  case acousticBass = 32
  /// Electric Bass (finger).
  case electricBassFinger = 33
  /// Electric Bass (pick).
  case electricBassPick = 34
  /// Fretless Bass.
  case fretlessBass = 35
  /// Slap Bass 1.
  case slapBass1 = 36
  /// Slap Bass 2.
  case slapBass2 = 37
  /// Synth Bass 1.
  case synthBass1 = 38
  /// Synth Bass 2.
  case synthBass2 = 39

  // Strings
  /// Violin.
  case violin = 40
  /// Viola.
  case viola = 41
  /// Cello.
  case cello = 42
  /// Contrabass.
  case contrabass = 43
  /// Tremolo Strings.
  case tremoloStrings = 44
  /// Pizzicato Strings.
  case pizzicatoStrings = 45
  /// Orchestral Harp.
  case harp = 46
  /// Timpani.
  case timpani = 47

  // Ensembles
  /// String Ensemble 1.
  case strings = 48
  /// String Ensemble 2.
  case strings2 = 49
  /// Synth Strings 1.
  case synthStrings1 = 50
  /// Synth Strings 2.
  case synthStrings2 = 51
  /// Choir Aahs.
  case choirAahs = 52
  /// Voice Oohs.
  case voiceOohs = 53
  /// Synth Voice.
  case synthVoice = 54
  /// Orchestra Hit.
  case orchestraHit = 55

  // Brass
  /// Trumpet.
  case trumpet = 56
  /// Trombone.
  case trombone = 57
  /// Tuba.
  case tuba = 58
  /// Muted Trumpet.
  case mutedTrumpet = 59
  /// French Horn.
  case frenchHorn = 60
  /// Brass Section.
  case brassSection = 61
  /// Synth Brass 1.
  case synthBrass1 = 62
  /// Synth Brass 2.
  case synthBrass2 = 63

  // Reeds
  /// Soprano Sax.
  case sopranoSax = 64
  /// Alto Sax.
  case altoSax = 65
  /// Tenor Sax.
  case tenorSax = 66
  /// Baritone Sax.
  case baritoneSax = 67
  /// Oboe.
  case oboe = 68
  /// English Horn.
  case englishHorn = 69
  /// Bassoon.
  case bassoon = 70
  /// Clarinet.
  case clarinet = 71

  // Pipes
  /// Piccolo.
  case piccolo = 72
  /// Flute.
  case flute = 73
  /// Recorder.
  case recorder = 74
  /// Pan Flute.
  case panFlute = 75
  /// Blown Bottle.
  case blownBottle = 76
  /// Shakuhachi.
  case shakuhachi = 77
  /// Whistle.
  case whistle = 78
  /// Ocarina.
  case ocarina = 79

  // Synth leads
  /// Lead 1 (square).
  case squareLead = 80
  /// Lead 2 (sawtooth).
  case sawtoothLead = 81
  /// Lead 3 (calliope).
  case calliopeLead = 82
  /// Lead 4 (chiff).
  case chiffLead = 83
  /// Lead 5 (charang).
  case charangLead = 84
  /// Lead 6 (voice).
  case voiceLead = 85
  /// Lead 7 (fifths).
  case fifthsLead = 86
  /// Lead 8 (bass + lead).
  case bassLead = 87

  // Synth pads
  /// Pad 1 (new age).
  case newAgePad = 88
  /// Pad 2 (warm).
  case warmPad = 89
  /// Pad 3 (polysynth).
  case polysynthPad = 90
  /// Pad 4 (choir).
  case choirPad = 91
  /// Pad 5 (bowed).
  case bowedPad = 92
  /// Pad 6 (metallic).
  case metallicPad = 93
  /// Pad 7 (halo).
  case haloPad = 94
  /// Pad 8 (sweep).
  case sweepPad = 95

  // Synth effects
  /// FX 1 (rain).
  case rainEffect = 96
  /// FX 2 (soundtrack).
  case soundtrackEffect = 97
  /// FX 3 (crystal).
  case crystalEffect = 98
  /// FX 4 (atmosphere).
  case atmosphereEffect = 99
  /// FX 5 (brightness).
  case brightnessEffect = 100
  /// FX 6 (goblins).
  case goblinsEffect = 101
  /// FX 7 (echoes).
  case echoesEffect = 102
  /// FX 8 (sci-fi).
  case sciFiEffect = 103

  // Plucked and folk instruments
  /// Sitar.
  case sitar = 104
  /// Banjo.
  case banjo = 105
  /// Shamisen.
  case shamisen = 106
  /// Koto.
  case koto = 107
  /// Kalimba.
  case kalimba = 108
  /// Bagpipe.
  case bagpipe = 109
  /// Fiddle.
  case fiddle = 110
  /// Shanai.
  case shanai = 111

  // Percussion with a pitch
  /// Tinkle Bell.
  case tinkleBell = 112
  /// Agogo.
  case agogo = 113
  /// Steel Drums.
  case steelDrums = 114
  /// Woodblock.
  case woodblock = 115
  /// Taiko Drum.
  case taiko = 116
  /// Melodic Tom.
  case melodicTom = 117
  /// Synth Drum.
  case synthDrum = 118
  /// Reverse Cymbal.
  case reverseCymbal = 119

  // Sound effects
  /// Guitar Fret Noise.
  case guitarFretNoise = 120
  /// Breath Noise.
  case breathNoise = 121
  /// Seashore.
  case seashore = 122
  /// Bird Tweet.
  case birdTweet = 123
  /// Telephone Ring.
  case telephoneRing = 124
  /// Helicopter.
  case helicopter = 125
  /// Applause.
  case applause = 126
  /// Gunshot.
  case gunshot = 127
}

public extension InstrumentSound {
  /// ``acousticGrandPiano``.
  static var piano: InstrumentSound { .acousticGrandPiano }
  /// ``acousticGuitarSteel``.
  static var guitar: InstrumentSound { .acousticGuitarSteel }
  /// ``acousticBass``.
  static var bass: InstrumentSound { .acousticBass }
  /// ``strings``.
  static var stringEnsemble: InstrumentSound { .strings }
}

public extension Voice {
  /// The voice played on a General MIDI instrument (`%%MIDI program`).
  func instrument(_ instrument: InstrumentSound) -> Voice { self.instrument(program: instrument.rawValue) }

  /// The voice played on General MIDI program `program` (0–127, 0 = Acoustic Grand Piano).
  func instrument(program: Int) -> Voice {
    var copy = self
    copy.program = MIDIData.clamped(program)
    return copy
  }

  /// Checks the voice's notes against `range`, at sounding pitch, in place of its instrument's: for a player's
  /// own limits, a singer, or an instrument the built-in table doesn't know. A note outside it gets an
  /// `out-of-range` warning, with or without an instrument.
  ///
  /// ```swift
  /// Voice("Soprano") { … }.playableRange(.c4 ... .a5)
  /// ```
  func playableRange(_ range: ClosedRange<Pitch>) -> Voice {
    var copy = self
    copy.playableRange = range
    return copy
  }
}

/// How loud the notes are by where they fall in the bar: the first beat, the other strong beats, the rest
/// (`%%MIDI beat`). Put it straight in the score.
///
/// ```swift
/// BeatAccents(downbeat: 110, strong: 90, other: 70)
/// BeatAccents.off   // every note at the same velocity
/// ```
public struct BeatAccents: HeaderComponent {
  /// The first beat's velocity when none is given.
  public static let defaultDownbeat = 105
  /// The other strong beats' velocity when none is given.
  public static let defaultStrong = 95
  /// The other notes' velocity when none is given.
  public static let defaultOther = 85

  let values: (downbeat: Int, strong: Int, other: Int, every: Int)?

  /// Creates beat accents. Velocities are 0–127.
  /// - Parameters:
  ///   - downbeat: The first beat of the bar.
  ///   - strong: The other strong beats.
  ///   - other: Every other note.
  ///   - strongEvery: How many beats apart the strong beats are.
  public init(downbeat: Int = defaultDownbeat, strong: Int = defaultStrong, other: Int = defaultOther,
              strongEvery: Int = 1) {
    values = (MIDIData.clamped(downbeat), MIDIData.clamped(strong), MIDIData.clamped(other), max(strongEvery, 1))
  }

  private init(off: Void) { values = nil }

  /// No accents: every note at the strong-beat velocity (`%%MIDI nobeataccents`).
  public static let off = BeatAccents(off: ())

  var line: String {
    guard let values else { return "%%MIDI nobeataccents" }
    return "%%MIDI beat \(values.downbeat) \(values.strong) \(values.other) \(values.every)"
  }
}

/// The bass-and-chord part abcts plays from the chord symbols in the music (ABC's "gchord").
///
/// ```swift
/// Key(.gMajor); TimeSignature(3, 4); Accompaniment(.waltz, bass: .acousticBass, chords: .acousticGuitarNylon)
/// Accompaniment([.bass, .rest, .chord, .rest])
/// Accompaniment(.arpeggio(.up)).velocity(bass: 90, chords: 70)
/// ```
///
/// Placed straight in the score it sets the whole tune; in a ``Voice`` it changes the accompaniment from the next
/// measure on. It plays; it draws nothing. abcts plays every slot as an eighth note, so a slot longer than an
/// eighth sounds as an eighth followed by silence.
public struct Accompaniment: HeaderComponent, VoiceComponent {
  /// A comping pattern by name.
  public enum Style: Sendable, Hashable {
    /// The meter's own pattern: abcts's built-in boom-chick for that meter.
    case boomChick
    /// Oom-pah-pah: the bass on the first third of the bar, the chord on the second and third.
    case waltz
    /// The jig's long-short pulse: bass, rest, chord, twice a bar.
    case jig
    /// The chord broken into single notes, an eighth each.
    case arpeggio(Direction)
    /// The bass on the downbeat, the chord on every off-beat eighth.
    case offbeat
    /// Any pattern, a slot at a time: the slots share the bar evenly.
    case custom([Slot])
  }

  /// One slot of a pattern. A pattern of N slots divides the bar into N equal parts.
  public enum Slot: Sendable, Hashable {
    /// Silence.
    case rest
    /// The chord's bass note (the "boom").
    case bass
    /// The chord (the "chick").
    case chord
    /// The bass note and the chord together.
    case bassAndChord
    /// One note of the chord, in the chord's register or an octave below.
    case tone(Tone, octave: ToneOctave = .chord)
  }

  /// Which note of the chord a ``Slot/tone(_:octave:)`` plays, counted up the chord.
  public enum Tone: Sendable, Hashable, CaseIterable {
    /// The lowest note: the root.
    case root
    /// The second note: a triad's third.
    case third
    /// The third note: a triad's fifth.
    case fifth
    /// The fourth note: a seventh chord's seventh.
    case seventh
    /// The fifth note: a ninth chord's ninth.
    case top
  }

  /// Where a ``Slot/tone(_:octave:)`` sounds.
  public enum ToneOctave: Sendable, Hashable {
    /// In the chord's register.
    case chord
    /// An octave below the chord.
    case below
  }

  /// The pattern, or `nil` for ``off``.
  public let style: Style?
  var bass: InstrumentSound?
  var chords: InstrumentSound?
  var bassVelocity: Int?
  var chordVelocity: Int?

  /// Creates an accompaniment.
  /// - Parameters:
  ///   - style: The pattern.
  ///   - bass: The bass part's instrument; `nil` keeps the one in force.
  ///   - chords: The chord part's instrument; `nil` keeps the one in force.
  public init(_ style: Style, bass: InstrumentSound? = nil, chords: InstrumentSound? = nil) {
    self.style = style
    self.bass = bass
    self.chords = chords
  }

  /// A pattern written slot by slot: `Accompaniment([.bass, .rest, .chord, .rest])`.
  /// - Parameters:
  ///   - pattern: The slots, sharing the bar evenly.
  ///   - bass: The bass part's instrument; `nil` keeps the one in force.
  ///   - chords: The chord part's instrument; `nil` keeps the one in force.
  public init(_ pattern: [Slot], bass: InstrumentSound? = nil, chords: InstrumentSound? = nil) {
    self.init(.custom(pattern), bass: bass, chords: chords)
  }

  private init(off: Void) { style = nil }

  /// No accompaniment from here; an `Accompaniment(…)` later turns it back on.
  public static let off = Accompaniment(off: ())

  /// A copy with the bass and chord velocities (0–127, clamped); `nil` keeps the one in force.
  /// - Parameters:
  ///   - bass: The bass note's velocity (`%%MIDI bassvol`).
  ///   - chords: The chord's velocity (`%%MIDI chordvol`).
  public func velocity(bass: Int? = nil, chords: Int? = nil) -> Accompaniment {
    var copy = self
    if let bass { copy.bassVelocity = MIDIData.clamped(bass) }
    if let chords { copy.chordVelocity = MIDIData.clamped(chords) }
    return copy
  }

  /// The `%%MIDI` lines, for a bar of `eighths` eighth-note slots. `inBody` is false in the header, where abcts
  /// plays its default pattern when there is no `gchord` line.
  func lines(eighths: Int, inBody: Bool) -> [String] {
    var out: [String] = []
    if let bass { out.append("%%MIDI bassprog \(bass.rawValue)") }
    if let chords { out.append("%%MIDI chordprog \(chords.rawValue)") }
    if let bassVelocity { out.append("%%MIDI bassvol \(bassVelocity)") }
    if let chordVelocity { out.append("%%MIDI chordvol \(chordVelocity)") }
    // `%%MIDI gchordoff` is not used: abcts ignores it before the first note, and after an arpeggio pattern
    // it plays stray notes. An all-rest pattern is silent everywhere.
    guard let style else { return out + ["%%MIDI gchord z"] }
    if let pattern = Self.pattern(style, eighths: eighths) {
      out.append("%%MIDI gchord " + pattern)
    } else if inBody {
      out.append("%%MIDI gchord")  // no argument: back to the meter's own pattern
    }
    return out
  }

  /// The gchord letters for `style`, one per eighth of the bar; `nil` for the meter's own pattern.
  static func pattern(_ style: Style, eighths: Int) -> String? {
    let n = max(eighths, 1)
    func fill(_ cycle: String) -> String { String(String(repeating: cycle, count: n / cycle.count + 1).prefix(n)) }
    switch style {
    case .boomChick: return nil
    case .waltz: return spread([.bass, .chord, .chord], eighths: n)
    case .jig: return spread([.bass, .rest, .chord, .bass, .rest, .chord], eighths: n)
    case .offbeat: return String((0..<n).map { $0 == 0 ? "f" : $0 % 2 == 1 ? "c" : "z" })
    case .arpeggio(.up): return fill("ghij")
    case .arpeggio(.down): return fill("jihg")
    case .arpeggio(.upAndDown): return fill("ghijih")
    case .custom(let slots): return spread(slots, eighths: n)
    }
  }

  /// Slots spread evenly over the bar's eighths; one per eighth when they don't divide it.
  private static func spread(_ slots: [Slot], eighths: Int) -> String {
    guard !slots.isEmpty else { return "z" }
    let gap = eighths % slots.count == 0 ? eighths / slots.count : 1
    return slots.map { letter($0) + String(repeating: "z", count: gap - 1) }.joined()
  }

  private static func letter(_ slot: Slot) -> String {
    switch slot {
    case .rest: "z"
    case .bass: "f"
    case .chord: "c"
    case .bassAndChord: "b"
    case .tone(let tone, let octave):
      String(Array(octave == .chord ? "ghijk" : "GHIJK")[Tone.allCases.firstIndex(of: tone)!])
    }
  }
}

/// A MIDI data byte: program, velocity and controller values all fit in seven bits.
enum MIDIData {
  /// The values a data byte holds (MIDI 1.0: the high bit is reserved for status bytes).
  static let range: ClosedRange<Int> = 0...127

  /// `value` moved into ``range``.
  static func clamped(_ value: Int) -> Int { min(max(value, range.lowerBound), range.upperBound) }
}
