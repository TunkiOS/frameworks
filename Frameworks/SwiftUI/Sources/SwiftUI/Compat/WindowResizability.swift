//
//  WindowResizability.swift
//  SwiftUI
//
//  Status: Partial
//
//  windowResizability on macOS: the content's smallest size, and for
//  contentSize its largest, become the window's limits when it is made.

#if os(macOS)
import AppKit
import Foundation

/// How a window's content constrains its initial resize limits.
public struct WindowResizability: Sendable {
    private enum Role: Hashable, Sendable { case automatic, contentMinSize, contentSize }
    private let role: Role

    // The public members are settable, so each one reads and writes a value
    // kept here.
    nonisolated(unsafe) private static var automaticValue = WindowResizability(role: .automatic)
    nonisolated(unsafe) private static var contentMinSizeValue = WindowResizability(role: .contentMinSize)
    nonisolated(unsafe) private static var contentSizeValue = WindowResizability(role: .contentSize)

    /// Uses the default resize limits for the kind of scene.
    public static var automatic: WindowResizability {
        get { automaticValue }
        set { automaticValue = newValue }
    }

    /// Uses the content's minimum size as the window's smallest size, with
    /// no upper limit from the content.
    public static var contentMinSize: WindowResizability {
        get { contentMinSizeValue }
        set { contentMinSizeValue = newValue }
    }

    /// Limits the window to the range between the content's minimum and
    /// maximum sizes.
    public static var contentSize: WindowResizability {
        get { contentSizeValue }
        set { contentSizeValue = newValue }
    }

    @MainActor
    func apply(to window: NSWindow, measure: (CGSize) -> CGSize) {
        guard role != .automatic else { return }
        let minimum = measure(.zero)
        window.contentMinSize = minimum
        guard role == .contentSize else { return }
        let maximum = measure(CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
        // AppKit represents an unconstrained dimension with a finite limit.
        let limit = window.contentMaxSize
        window.contentMaxSize = CGSize(
            width: max(minimum.width, maximum.width.isFinite ? maximum.width : limit.width),
            height: max(minimum.height, maximum.height.isFinite ? maximum.height : limit.height)
        )
    }
}

@available(SwiftUI_v4_0, *)
extension Scene {
    /// Sets how the content's size limits the resizing of the scene's windows.
    nonisolated public func windowResizability(_ resizability: WindowResizability) -> some Scene {
        transformPreference(SceneList.Key.self) { list in
            for index in list.items.indices {
                list.items[index].resizability = resizability
            }
        }
    }
}
#endif
