// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import SwiftUI

/// A music sign for the text of an app: a clef, a note, a dynamic.
///
/// It is drawn with the size and color of the text around it, as an SF Symbol is.
///
/// ```swift
/// Image(music: .trebleClef).font(.largeTitle)
/// Label("Loud", music: .forte)
/// Text("Count the \(music: .quarterNote)")
/// ```
public enum MusicSign: String, Sendable, Hashable, CaseIterable, Identifiable {
  // Clefs.
  case trebleClef, bassClef, altoClef, percussionClef
  // Notes.
  case wholeNote, halfNote, quarterNote, eighthNote, sixteenthNote, dottedHalfNote, dottedQuarterNote, dottedEighthNote
  // Rests.
  case wholeRest, halfRest, quarterRest, eighthRest, sixteenthRest
  // Accidentals.
  case sharp, flat, natural, doubleSharp, doubleFlat
  // Time signatures.
  case commonTime, cutTime
  // Dynamics.
  case pianississimo, pianissimo, piano, mezzoPiano, mezzoForte, forte, fortissimo, fortississimo, sforzando
  // Marks.
  case fermata, accent, marcato, breathMark, trill, turn, mordent, upBow, downBow, pedal
  // Repeats.
  case repeatStart, repeatEnd, segno, coda

  public var id: Self { self }

  /// Its name in the reader's language: what VoiceOver says.
  public var localizedName: String {
    switch self {
    case .trebleClef: String(localized: "Treble clef", bundle: .module)
    case .bassClef: String(localized: "Bass clef", bundle: .module)
    case .altoClef: String(localized: "Alto clef", bundle: .module)
    case .percussionClef: String(localized: "Percussion clef", bundle: .module)
    case .wholeNote: String(localized: "Whole note", bundle: .module)
    case .halfNote: String(localized: "Half note", bundle: .module)
    case .quarterNote: String(localized: "Quarter note", bundle: .module)
    case .eighthNote: String(localized: "Eighth note", bundle: .module)
    case .sixteenthNote: String(localized: "Sixteenth note", bundle: .module)
    case .dottedHalfNote: String(localized: "Dotted half note", bundle: .module)
    case .dottedQuarterNote: String(localized: "Dotted quarter note", bundle: .module)
    case .dottedEighthNote: String(localized: "Dotted eighth note", bundle: .module)
    case .wholeRest: String(localized: "Whole rest", bundle: .module)
    case .halfRest: String(localized: "Half rest", bundle: .module)
    case .quarterRest: String(localized: "Quarter rest", bundle: .module)
    case .eighthRest: String(localized: "Eighth rest", bundle: .module)
    case .sixteenthRest: String(localized: "Sixteenth rest", bundle: .module)
    case .sharp: String(localized: "Sharp", bundle: .module)
    case .flat: String(localized: "Flat", bundle: .module)
    case .natural: String(localized: "Natural", bundle: .module)
    case .doubleSharp: String(localized: "Double sharp", bundle: .module)
    case .doubleFlat: String(localized: "Double flat", bundle: .module)
    case .commonTime: String(localized: "Common time", bundle: .module)
    case .cutTime: String(localized: "Cut time", bundle: .module)
    case .pianississimo: String(localized: "Pianississimo", bundle: .module)
    case .pianissimo: String(localized: "Pianissimo", bundle: .module)
    case .piano: String(localized: "Piano (soft)", bundle: .module)
    case .mezzoPiano: String(localized: "Mezzo piano", bundle: .module)
    case .mezzoForte: String(localized: "Mezzo forte", bundle: .module)
    case .forte: String(localized: "Forte", bundle: .module)
    case .fortissimo: String(localized: "Fortissimo", bundle: .module)
    case .fortississimo: String(localized: "Fortississimo", bundle: .module)
    case .sforzando: String(localized: "Sforzando", bundle: .module)
    case .fermata: String(localized: "Fermata", bundle: .module)
    case .accent: String(localized: "Accent", bundle: .module)
    case .marcato: String(localized: "Marcato", bundle: .module)
    case .breathMark: String(localized: "Breath mark", bundle: .module)
    case .trill: String(localized: "Trill", bundle: .module)
    case .turn: String(localized: "Turn", bundle: .module)
    case .mordent: String(localized: "Mordent", bundle: .module)
    case .upBow: String(localized: "Up bow", bundle: .module)
    case .downBow: String(localized: "Down bow", bundle: .module)
    case .pedal: String(localized: "Pedal", bundle: .module)
    case .repeatStart: String(localized: "Repeat start", bundle: .module)
    case .repeatEnd: String(localized: "Repeat end", bundle: .module)
    case .segno: String(localized: "Segno", bundle: .module)
    case .coda: String(localized: "Coda", bundle: .module)
    }
  }
}

public extension Image {
  /// A music sign. VoiceOver says its name.
  init(music sign: MusicSign) { self.init(sign.rawValue, bundle: .module, label: Text(sign.localizedName)) }
}

public extension Label where Title == Text, Icon == Image {
  /// A label with a music sign for its icon: `Label("Loud", music: .forte)`.
  init(_ titleKey: LocalizedStringKey, music sign: MusicSign) {
    self.init { Text(titleKey) } icon: { Image(decorative: sign.rawValue, bundle: .module) }
  }

  /// A label whose title is a string of the app's data.
  @_disfavoredOverload init(_ title: some StringProtocol, music sign: MusicSign) {
    self.init { Text(title) } icon: { Image(decorative: sign.rawValue, bundle: .module) }
  }
}

public extension LocalizedStringKey.StringInterpolation {
  /// A music sign in a line of text: `Text("Count the \(music: .quarterNote)")`.
  mutating func appendInterpolation(music sign: MusicSign) { appendInterpolation(Image(music: sign)) }
}

extension Bundle {
  /// The package's own resources, for its tests.
  static var musicNotationUI: Bundle { .module }
}
