// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// The result builders behind `Score { }`, `Voice { }`, `Measure { }` and `Chord { }`. Each takes `if`, `if/else`,
// `switch`, `for` loops, optional components, `if #available`, arrays or sequences of its component type from helper
// functions, and your own components (`ComposedComponent`), spread out where they stand.

import SwiftUI

/// Builds the top-level components of a ``Score``.
@resultBuilder
public enum ScoreBuilder {
  public static func buildExpression(_ expression: ScoreComponent) -> [any ScoreComponent] {
    flattened(expression, as: (any ScoreComponent).self)
  }
  /// An optional component: nothing when `nil`, as an optional view in SwiftUI.
  public static func buildExpression(_ expression: (any ScoreComponent)?) -> [any ScoreComponent] {
    expression.map { flattened($0, as: (any ScoreComponent).self) } ?? []
  }
  public static func buildExpression(_ expression: [any ScoreComponent]) -> [any ScoreComponent] { expression }
  public static func buildExpression<S: Sequence>(_ expression: S) -> [any ScoreComponent]
    where S.Element: ScoreComponent { Array(expression) }
  public static func buildBlock() -> [any ScoreComponent] { [] }
  public static func buildPartialBlock(first: [any ScoreComponent]) -> [any ScoreComponent] { first }
  public static func buildPartialBlock(accumulated: [any ScoreComponent],
                                       next: [any ScoreComponent]) -> [any ScoreComponent] { accumulated + next }
  public static func buildOptional(_ component: [any ScoreComponent]?) -> [any ScoreComponent] { component ?? [] }
  public static func buildEither(first component: [any ScoreComponent]) -> [any ScoreComponent] { component }
  public static func buildEither(second component: [any ScoreComponent]) -> [any ScoreComponent] { component }
  public static func buildArray(_ components: [[any ScoreComponent]]) -> [any ScoreComponent] { components.flatMap(\.self) }
  /// `if #available` inside the builder.
  public static func buildLimitedAvailability(_ component: [any ScoreComponent]) -> [any ScoreComponent] { component }
}

/// Builds the components of a ``Voice``.
@resultBuilder
public enum VoiceBuilder {
  public static func buildExpression(_ expression: VoiceComponent) -> [any VoiceComponent] {
    flattened(expression, as: (any VoiceComponent).self)
  }
  /// An optional component: nothing when `nil`, as an optional view in SwiftUI.
  public static func buildExpression(_ expression: (any VoiceComponent)?) -> [any VoiceComponent] {
    expression.map { flattened($0, as: (any VoiceComponent).self) } ?? []
  }
  public static func buildExpression(_ expression: [any VoiceComponent]) -> [any VoiceComponent] { expression }
  public static func buildExpression<S: Sequence>(_ expression: S) -> [any VoiceComponent]
    where S.Element: VoiceComponent { Array(expression) }
  public static func buildBlock() -> [any VoiceComponent] { [] }
  public static func buildPartialBlock(first: [any VoiceComponent]) -> [any VoiceComponent] { first }
  public static func buildPartialBlock(accumulated: [any VoiceComponent],
                                       next: [any VoiceComponent]) -> [any VoiceComponent] { accumulated + next }
  public static func buildOptional(_ component: [any VoiceComponent]?) -> [any VoiceComponent] { component ?? [] }
  public static func buildEither(first component: [any VoiceComponent]) -> [any VoiceComponent] { component }
  public static func buildEither(second component: [any VoiceComponent]) -> [any VoiceComponent] { component }
  public static func buildArray(_ components: [[any VoiceComponent]]) -> [any VoiceComponent] { components.flatMap(\.self) }
  /// `if #available` inside the builder.
  public static func buildLimitedAvailability(_ component: [any VoiceComponent]) -> [any VoiceComponent] { component }
}

/// Builds the components of a ``Measure``.
@resultBuilder
public enum MeasureBuilder {
  public static func buildExpression(_ expression: MeasureComponent) -> [any MeasureComponent] {
    flattened(expression, as: (any MeasureComponent).self)
  }
  /// An optional component: nothing when `nil`, as an optional view in SwiftUI.
  public static func buildExpression(_ expression: (any MeasureComponent)?) -> [any MeasureComponent] {
    expression.map { flattened($0, as: (any MeasureComponent).self) } ?? []
  }
  public static func buildExpression(_ expression: [any MeasureComponent]) -> [any MeasureComponent] { expression }
  public static func buildExpression<S: Sequence>(_ expression: S) -> [any MeasureComponent]
    where S.Element: MeasureComponent { Array(expression) }
  public static func buildBlock() -> [any MeasureComponent] { [] }
  public static func buildPartialBlock(first: [any MeasureComponent]) -> [any MeasureComponent] { first }
  public static func buildPartialBlock(accumulated: [any MeasureComponent],
                                       next: [any MeasureComponent]) -> [any MeasureComponent] { accumulated + next }
  public static func buildOptional(_ component: [any MeasureComponent]?) -> [any MeasureComponent] { component ?? [] }
  public static func buildEither(first component: [any MeasureComponent]) -> [any MeasureComponent] { component }
  public static func buildEither(second component: [any MeasureComponent]) -> [any MeasureComponent] { component }
  public static func buildArray(_ components: [[any MeasureComponent]]) -> [any MeasureComponent] { components.flatMap(\.self) }
  /// `if #available` inside the builder.
  public static func buildLimitedAvailability(_ component: [any MeasureComponent]) -> [any MeasureComponent] { component }
}

/// Builds the notes within a ``Chord`` or a ``Grace`` group.
@resultBuilder
public enum ChordBuilder {
  public static func buildExpression(_ expression: ChordComponent) -> [any ChordComponent] {
    flattened(expression, as: (any ChordComponent).self)
  }
  /// An optional component: nothing when `nil`, as an optional view in SwiftUI.
  public static func buildExpression(_ expression: (any ChordComponent)?) -> [any ChordComponent] {
    expression.map { flattened($0, as: (any ChordComponent).self) } ?? []
  }
  public static func buildExpression(_ expression: [any ChordComponent]) -> [any ChordComponent] { expression }
  public static func buildExpression<S: Sequence>(_ expression: S) -> [any ChordComponent]
    where S.Element: ChordComponent { Array(expression) }
  public static func buildBlock() -> [any ChordComponent] { [] }
  public static func buildPartialBlock(first: [any ChordComponent]) -> [any ChordComponent] { first }
  public static func buildPartialBlock(accumulated: [any ChordComponent],
                                       next: [any ChordComponent]) -> [any ChordComponent] { accumulated + next }
  public static func buildOptional(_ component: [any ChordComponent]?) -> [any ChordComponent] { component ?? [] }
  public static func buildEither(first component: [any ChordComponent]) -> [any ChordComponent] { component }
  public static func buildEither(second component: [any ChordComponent]) -> [any ChordComponent] { component }
  public static func buildArray(_ components: [[any ChordComponent]]) -> [any ChordComponent] { components.flatMap(\.self) }
  /// `if #available` inside the builder.
  public static func buildLimitedAvailability(_ component: [any ChordComponent]) -> [any ChordComponent] { component }
}

/// Builds the layers of an ``Overlay``.
@resultBuilder
public enum OverlayBuilder {
  public static func buildExpression(_ layer: Layer) -> [Layer] { [layer] }
  /// An optional layer: nothing when `nil`.
  public static func buildExpression(_ layer: Layer?) -> [Layer] { layer.map { [$0] } ?? [] }
  public static func buildExpression(_ layers: [Layer]) -> [Layer] { layers }
  public static func buildBlock() -> [Layer] { [] }
  public static func buildPartialBlock(first: [Layer]) -> [Layer] { first }
  public static func buildPartialBlock(accumulated: [Layer], next: [Layer]) -> [Layer] { accumulated + next }
  public static func buildOptional(_ component: [Layer]?) -> [Layer] { component ?? [] }
  public static func buildEither(first component: [Layer]) -> [Layer] { component }
  public static func buildEither(second component: [Layer]) -> [Layer] { component }
  public static func buildArray(_ components: [[Layer]]) -> [Layer] { components.flatMap(\.self) }
  public static func buildLimitedAvailability(_ component: [Layer]) -> [Layer] { component }
}

// MARK: - Errors that name the fix

// A note straight in a Voice, or a measure straight in a Score, would otherwise fail with "no exact matches in call
// to static method 'buildExpression'". These overloads never compile; they only say what to write instead.
public extension VoiceBuilder {
  @available(*, unavailable, message: "a Voice holds measures: put notes in a Measure { … }")
  static func buildExpression(_ note: Note) -> [any VoiceComponent] { fatalError("unavailable") }
  @available(*, unavailable, message: "a Voice holds measures: put the chord in a Measure { … }")
  static func buildExpression(_ chord: Chord) -> [any VoiceComponent] { fatalError("unavailable") }
  @available(*, unavailable, message: "a Voice holds measures: put the rest in a Measure { … }")
  static func buildExpression(_ rest: Rest) -> [any VoiceComponent] { fatalError("unavailable") }
}

public extension ScoreBuilder {
  @available(*, unavailable, message: "a Score holds its title, key and the like, and voices: put measures in a Voice(\"1\") { … }")
  static func buildExpression(_ measure: Measure) -> [any ScoreComponent] { fatalError("unavailable") }
  @available(*, unavailable, message: "a Score holds its title, key and the like, and voices: put notes in a Measure inside a Voice")
  static func buildExpression(_ note: Note) -> [any ScoreComponent] { fatalError("unavailable") }
}

// SwiftUI's `ForEach` is a view; Swift's `for` loop does its job in every music builder.
public extension ScoreBuilder {
  @available(*, unavailable, message: "ForEach is for views: in a music builder write a for loop, for item in data { … }")
  static func buildExpression<Data, ID, Content>(_ forEach: ForEach<Data, ID, Content>) -> [any ScoreComponent] {
    fatalError("unavailable")
  }
}
public extension VoiceBuilder {
  @available(*, unavailable, message: "ForEach is for views: in a music builder write a for loop, for item in data { … }")
  static func buildExpression<Data, ID, Content>(_ forEach: ForEach<Data, ID, Content>) -> [any VoiceComponent] {
    fatalError("unavailable")
  }
}
public extension MeasureBuilder {
  @available(*, unavailable, message: "ForEach is for views: in a music builder write a for loop, for item in data { … }")
  static func buildExpression<Data, ID, Content>(_ forEach: ForEach<Data, ID, Content>) -> [any MeasureComponent] {
    fatalError("unavailable")
  }
}
public extension ChordBuilder {
  @available(*, unavailable, message: "ForEach is for views: in a music builder write a for loop, for item in data { … }")
  static func buildExpression<Data, ID, Content>(_ forEach: ForEach<Data, ID, Content>) -> [any ChordComponent] {
    fatalError("unavailable")
  }
}
