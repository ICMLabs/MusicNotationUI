// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// The fonts there are for a score's text: their names, a picker of them, and the finding for one that isn't there.
import AbctsEngine
import CoreText
import SwiftUI

public extension FontSpec {
  /// The names of the font families there are to use, in order: the system's, and those the app brings in its Info.plist.
  static var installedFamilies: [String] {
    // A name with a dot in front is the system's own, not for use by name.
    (CTFontManagerCopyAvailableFontFamilyNames() as? [String] ?? []).filter { !$0.hasPrefix(".") }
      .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
  }
}

extension Setting {
  /// One finding for each family these components name that isn't installed.
  static func missingFonts(in components: [any ScoreComponent]) -> [DSLDiagnostic] {
    var asked: Set<String> = []
    return components.compactMap { component in
      guard let setting = component as? Setting, case let .font(font, _) = setting.kind, asked.insert(font.family).inserted else { return nil }
      return font.missing
    }
  }
}

extension FontSpec {
  /// Says that the family isn't installed, with the name that was likely meant; nil when it is.
  var missing: DSLDiagnostic? {
    guard !TextFont.isStandard(family), TextFont.installed(family) == nil else { return nil }
    // A face's own name ("Georgia-Bold") or another case finds the family that was meant.
    let font = CTFontCreateWithName(family as CFString, 0, nil), found = CTFontCopyFamilyName(font) as String
    let names = [found, CTFontCopyPostScriptName(font) as String, CTFontCopyFullName(font) as String]
    let hint = names.contains { $0.caseInsensitiveCompare(family) == .orderedSame } ? " Its family is \"\(found)\"." : ""
    return DSLDiagnostic(severity: .warning, code: .missingFont,
                         message: "No font family named \"\(family)\" is installed, so the usual font is drawn.\(hint)")
  }
}

/// A picker of the installed font families, for ``Score/font(_:size:for:)-(_,_,ScoreText...)``.
///
/// ```swift
/// @State private var family: String?
///
/// ScoreFontPicker("Font", selection: $family)
/// ScoreView(score: score.font(family))
/// ```
/// The first choice, nil, is the score's usual fonts.
public struct ScoreFontPicker: View {
  private let title: Text
  @Binding private var family: String?
  @State private var families = FontSpec.installedFamilies

  /// A picker labeled `title`.
  /// - Parameters:
  ///   - title: The label, looked up in the app's own translations.
  ///   - selection: The chosen family's name; nil for the usual fonts.
  public init(_ title: LocalizedStringKey, selection: Binding<String?>) {
    (self.title, _family) = (Text(title), selection)
  }

  public var body: some View {
    Picker(selection: $family) {
      Text("Standard Font", bundle: .module).tag(String?.none)
      Divider()
      ForEach(Self.choices(families, with: family), id: \.self) { Text(verbatim: $0).tag(Optional($0)) }
    } label: { title }
  }

  /// `families`, with a chosen one that isn't installed first, so the picker still shows it.
  static func choices(_ families: [String], with chosen: String?) -> [String] {
    guard let chosen, !families.contains(chosen) else { return families }
    return [chosen] + families
  }
}
