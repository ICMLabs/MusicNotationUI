// swift-tools-version: 6.2
// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
import PackageDescription

let package = Package(
  name: "MusicNotationUI",
  defaultLocalization: "en",
  platforms: [.macOS(.v14), .iOS(.v17)],
  products: [
    .library(name: "MusicNotationUI", targets: ["MusicNotationUI"]),
    .library(name: "MusicTheoryCore", targets: ["MusicTheoryCore"]),
  ],
  targets: [
    .target(
      name: "AbctsEngine",
      resources: [.copy("Resources/abcts.min.js"), .copy("Resources/ENGINE-VERSION.txt"), .copy("Resources/NOTICE.txt"),
                  .copy("Resources/THIRD-PARTY-LICENSES.txt")]
    ),
    // Pitch, interval and key: the theory types the DSL is written in.
    .target(name: "MusicTheoryCore"),
    // GeneralUser GS 2.0.3 (S. Christian Collins; its license is beside it): the instrument sounds ScorePlayer plays.
    .target(
      name: "MusicNotationUI",
      dependencies: ["AbctsEngine", "MusicTheoryCore"],
      resources: [
        .copy("Resources/GeneralUser-GS.sf2"), .copy("Resources/GeneralUser-GS-LICENSE.txt"),
        .process("Resources/MusicSigns.xcassets"), .process("Resources/Localizable.xcstrings"),
      ]
    ),
    .executableTarget(name: "MusicNotationDemo", dependencies: ["MusicNotationUI"]),
    .testTarget(
      name: "AbctsEngineTests",
      dependencies: ["AbctsEngine"],
      resources: [.copy("Fixtures")]
    ),
    // Goldens are read through #filePath, so the recorder can write them back into the source tree.
    .testTarget(name: "MusicNotationUITests", dependencies: ["MusicNotationUI", "AbctsEngine"], exclude: ["Goldens"]),
    .testTarget(name: "MusicTheoryCoreTests", dependencies: ["MusicTheoryCore"]),
  ],
  swiftLanguageModes: [.v6]
)
