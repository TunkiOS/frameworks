// The protocol that ties a SwiftUI environment key to a trait. SwiftUI declared it first, so its
// symbols keep that module's name, and its base protocol is in SwiftUICore, the framework under both.
// macOS has no such protocol, and a build for it no need of SwiftUICore.
#if !os(macOS)
public import SwiftUICore

/// An environment key whose value is also a trait: the two are one value under two names. What a trait
/// collection holds is what a view reads from the environment, and what a view writes to the environment
/// reaches the trait collections of the UIKit views it hosts.
///
/// A key conforms by converting the value each way, with nothing lost:
///
///     extension ThemeKey: UITraitBridgedEnvironmentKey {
///       static func read(from traitCollection: UITraitCollection) -> Theme { traitCollection[ThemeTrait.self] }
///       static func write(to mutableTraits: inout any UIMutableTraits, value: Theme) { mutableTraits[ThemeTrait.self] = value }
///     }
///
/// See <https://developer.apple.com/documentation/swiftui/uitraitbridgedenvironmentkey>.
@available(iOS 17.0, tvOS 17.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 26.0)
@_originallyDefinedIn(module: "SwiftUI", tvOS 26.0)
@available(macOS, unavailable)
@available(watchOS, unavailable)
public protocol UITraitBridgedEnvironmentKey : SwiftUICore.EnvironmentKey {
  /// The key's value as a trait collection has it.
  static func read(from traitCollection: UITraitCollection) -> Self.Value
  /// Sets the traits that stand for the key's value.
  static func write(to mutableTraits: inout any UIKit.UIMutableTraits, value: Self.Value)
}
#endif
