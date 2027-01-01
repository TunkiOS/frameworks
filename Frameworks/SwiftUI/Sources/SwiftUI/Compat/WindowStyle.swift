//
//  WindowStyle.swift
//  SwiftUI
//
//  Status: Partial
//
//  windowStyle on macOS. The hidden title bar style hides the title and lets
//  content reach the top edge; other styles change nothing.

#if os(macOS)
public import SwiftUICore

/// A type that describes the appearance of a window's frame and title bar.
@available(SwiftUI_v2_0, *)
public protocol WindowStyle {
    /// The view type a style stands for; the styles here use `Never`.
    associatedtype _Body: View
}

/// A window style that hides the title bar so content reaches the top of
/// the window.
public struct HiddenTitleBarWindowStyle: WindowStyle {
    /// This style has no view of its own.
    public typealias _Body = Never

    /// Creates a hidden title bar window style.
    public init() {}
}

@available(SwiftUI_v4_0, *)
extension Scene {
    /// Sets the style of the scene's windows.
    nonisolated public func windowStyle<S: WindowStyle>(_ style: S) -> some Scene {
        let hidden = style is HiddenTitleBarWindowStyle
        return transformPreference(SceneList.Key.self) { list in
            guard hidden else { return }
            for index in list.items.indices {
                list.items[index].hidesTitleBar = true
            }
        }
    }
}
#endif
