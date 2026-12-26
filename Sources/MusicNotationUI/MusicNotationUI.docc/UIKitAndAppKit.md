# Using MusicNotationUI in UIKit and AppKit

Put a score in a UIKit or AppKit app: host the view, and use everything else as plain Swift.

## Overview

Only the views are SwiftUI: ``ScoreView``, which draws a score, ``PlayButton`` and ``ScoreFontPicker``. Everything else is plain
Swift that any app can call from a view controller or a document class:

- ``Score`` and the `Score { … }` DSL: building and changing music.
- ``ScorePlayer``: playback, tempo, transposition, muting and looping.
- Export: `toPDF()`, `toSVG()` and `toMIDI()`.

To show a score, host a ``ScoreView`` the way you host any SwiftUI view.

### UIKit

Wrap the view in a `UIHostingController` and add it as a child view controller:

```swift
import MusicNotationUI
import SwiftUI
import UIKit

final class TuneViewController: UIViewController {
  let player = ScorePlayer()
  let score = Score {
    Title("Reel"); Key(.dMajor); TimeSignature(4, 4)
    Voice("1") { Measure { .d4; .fs4; .a4; .d5 } }
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    let host = UIHostingController(rootView: ScoreView(score: score).highlighting(player))
    host.sizingOptions = .intrinsicContentSize  // Auto Layout gets the score's height
    addChild(host)
    view.addSubview(host.view)
    host.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      host.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    ])
    host.didMove(toParent: self)
  }

  @objc func play() {
    Task { try await player.play(score) }
  }
}
```

### AppKit

Use `NSHostingView` as a view, or `NSHostingController` as a view controller:

```swift
let host = NSHostingView(rootView: ScoreView(score: score).highlighting(player))
window.contentView = host
```

### Sizing

The hosted view asks for the height its music needs, so Auto Layout, a stack view or a scroll view can size it
like any other view. The score is drawn off the main thread, so that height arrives a moment after the view first
appears, and the host updates its layout when it does.

### Following playback

``ScorePlayer`` is `@Observable`. From iOS 26, UIKit tracks what a view controller reads in `updateProperties()`
and `viewWillLayoutSubviews()`, and what a view reads in `layoutSubviews()`, and calls the method again when that
changes (Apple's "Automatic observation tracking"), so a play button can read the player directly:

```swift
override func updateProperties() {
  super.updateProperties()
  playButton.configuration?.title = player.isPlaying ? "Stop" : "Play"
}
```

In AppKit, on earlier systems, and anywhere else, use `withObservationTracking(_:onChange:)`. Notes light up
inside the hosted ``ScoreView`` on their own once it is given the player with `.highlighting(player)`.

### Sharing

Write the score to a file with the export methods above (a PDF from `toPDF()`, a MIDI file from `toMIDI()`) and
hand the file to `UIActivityViewController` or `NSSharingServicePicker`.
