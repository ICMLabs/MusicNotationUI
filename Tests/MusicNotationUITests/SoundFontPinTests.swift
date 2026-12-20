// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import CryptoKit
import Foundation
import Testing
@testable import MusicNotationUI

/// The built-in SoundFont is the GeneralUser GS 2.0.3 file with the acoustic pianos' release capped at 1.5 s, so dense
/// piano chords keep sounding (see `ScorePlayer.soundBank`). Pinning its digest stops the unpatched file coming back.
@Suite struct SoundFontPinTests {
  /// SHA-256 of the patched `GeneralUser-GS.sf2`.
  static let patchedDigest = "0a77ce6ecea37a851ecd58a8d8ec21059a71b8fb7c050e6176d6d54c5b0ac862"

  @Test func builtInSoundFontIsThePatchedFile() throws {
    // shortcut: pins the whole file rather than reading each piano zone's release; replace with a zone check if the file is ever re-patched.
    let url = try #require(ScorePlayer.soundBank)
    let digest = SHA256.hash(data: try Data(contentsOf: url)).map { String(format: "%02x", $0) }.joined()
    #expect(digest == Self.patchedDigest)
  }
}
