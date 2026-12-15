// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.

/// Free text between systems, or above the music when placed straight in the score: instructions, a verse, a
/// heading. In a ``Voice`` it ends the line of music there, and the music after it starts a new one.
///
/// ```swift
/// TextBlock("Play each line slowly first.")
/// TextBlock("Verse 2\nThe second verse", alignment: .center)   // one text line per line
/// ```
///
/// Each line is written as its own `%%text` (or `%%center`) line: abcts draws only the first line of a
/// `%%begintext` block.
public struct TextBlock: HeaderComponent, VoiceComponent {
  /// How the lines sit across the page.
  public enum Alignment: Sendable, Hashable {
    /// Each line as written, from the left margin.
    case leading
    /// Each line centered.
    case center
  }

  /// The text; each `\n` starts a new line.
  public let text: String
  /// How the lines sit across the page.
  public let alignment: Alignment

  /// Creates a block of text.
  /// - Parameters:
  ///   - text: The text; each `\n` starts a new line.
  ///   - alignment: How the lines sit across the page; from the left margin by default.
  public init(_ text: String, alignment: Alignment = .leading) {
    self.text = text
    self.alignment = alignment
  }

  /// The `%%` lines, one per text line. Empty lines are kept as a line holding a space.
  var lines: [String] {
    let directive = alignment == .center ? "%%center " : "%%text "
    return text.split(separator: "\n", omittingEmptySubsequences: false).map { line in
      directive + (line.isEmpty ? " " : ABCWriter.oneLine(String(line)))
    }
  }
}

/// Extra space between systems, in points (at scale 1): `%%vskip`. It ends the line of music there.
///
/// ```swift
/// Measure { … }
/// VerticalSpace(24)   // the line ends here, then 24 points of space
/// Measure { … }
/// ```
///
/// abcts draws the space only between systems, so the open edition takes it in a ``Voice``, not in the score's
/// header.
public struct VerticalSpace: VoiceComponent {
  /// The space, in points.
  public let points: Double

  /// Creates vertical space.
  /// - Parameter points: The space, in points.
  public init(_ points: Double) { self.points = points }
}
