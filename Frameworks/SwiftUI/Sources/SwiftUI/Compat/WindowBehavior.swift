//
//  WindowBehavior.swift
//  SwiftUI
//
//  Status: Partial
//
//  Scene and window behaviors on macOS: launch, restoration, dragging by the
//  background, minimizing, the unified toolbar style and commandsRemoved. They
//  are applied when a window is made, not when a style changes afterwards.

#if os(macOS)
import AppKit
public import SwiftUICore

/// Whether a scene shows a window when the app starts.
@available(SwiftUI_v6_0, *)
public struct SceneLaunchBehavior: Sendable {
    /// `true` to open at launch, `false` to stay closed, `nil` to let the
    /// scene list decide.
    let presentedAtLaunch: Bool?

    /// Lets the system decide whether the scene opens at launch.
    public static let automatic = SceneLaunchBehavior(presentedAtLaunch: nil)
    /// Opens the scene's window at launch.
    public static let presented = SceneLaunchBehavior(presentedAtLaunch: true)
    /// Keeps the scene closed at launch until something opens it.
    public static let suppressed = SceneLaunchBehavior(presentedAtLaunch: false)
}

/// Whether a scene's windows are brought back when the app is reopened.
@available(SwiftUI_v6_0, *)
public struct SceneRestorationBehavior: Sendable {
    fileprivate let enabledValue: Bool?

    /// Leaves window restoration at the system default for the scene.
    public static let automatic = SceneRestorationBehavior(enabledValue: nil)
    /// Turns window restoration off for the scene.
    public static let disabled = SceneRestorationBehavior(enabledValue: false)
}

/// Whether a window allows one kind of interaction, such as minimizing or
/// dragging by its background.
@available(SwiftUI_v6_0, *)
public struct WindowInteractionBehavior: Sendable {
    fileprivate let enabledValue: Bool?

    /// Keeps whatever the window would allow by default.
    public static let automatic = WindowInteractionBehavior(enabledValue: nil)
    /// Allows the interaction.
    public static let enabled = WindowInteractionBehavior(enabledValue: true)
    /// Prevents the interaction.
    public static let disabled = WindowInteractionBehavior(enabledValue: false)
}

/// A type that describes how a window lays out its toolbar and title.
@available(SwiftUI_v2_0, *)
public protocol WindowToolbarStyle {
    /// The view type a style stands for; the styles here use `Never`.
    associatedtype _Body: View
}

/// A toolbar style that puts the toolbar and the title bar on one row.
public struct UnifiedWindowToolbarStyle: WindowToolbarStyle {
    /// This style has no view of its own.
    public typealias _Body = Never

    fileprivate let showsTitle: Bool

    /// Creates a unified toolbar style that keeps the window title visible.
    public init() { self.init(showsTitle: true) }

    /// Creates a unified toolbar style, choosing whether the window title is shown.
    public init(showsTitle: Bool) { self.showsTitle = showsTitle }
}

struct WindowBehavior {
    var launch: SceneLaunchBehavior = .automatic
    var restoration: SceneRestorationBehavior = .automatic
    var backgroundDrag: WindowInteractionBehavior = .automatic
    /// Whether a unified toolbar shows the window title; `nil` when the
    /// toolbar style is not the unified one.
    var unifiedToolbarShowsTitle: Bool?

    @MainActor
    func apply(to window: NSWindow) {
        if let restore = restoration.enabledValue { window.isRestorable = restore }
        if let drag = backgroundDrag.enabledValue { window.isMovableByWindowBackground = drag }
        if let showsTitle = unifiedToolbarShowsTitle {
            if #available(macOS 11, *) { window.toolbarStyle = .unified }
            if !showsTitle { window.titleVisibility = .hidden }
        }
    }
}

@available(SwiftUI_v4_0, *)
extension Scene {
    nonisolated private func configureWindows(
        _ configure: @escaping @Sendable (inout SceneList.Item) -> Void
    ) -> some Scene {
        transformPreference(SceneList.Key.self) { list in
            for index in list.items.indices { configure(&list.items[index]) }
        }
    }

    /// Stops the scene from adding its own menu commands.
    nonisolated public func commandsRemoved() -> some Scene {
        configureWindows { $0.options.insert(.commandsRemoved) }
    }

    /// Sets whether the scene opens a window when the app starts.
    nonisolated public func defaultLaunchBehavior(_ behavior: SceneLaunchBehavior) -> some Scene {
        configureWindows { $0.windowBehavior.launch = behavior }
    }

    /// Sets whether the scene's windows are restored on the next launch.
    nonisolated public func restorationBehavior(_ behavior: SceneRestorationBehavior) -> some Scene {
        configureWindows { $0.windowBehavior.restoration = behavior }
    }

    /// Sets whether the scene's windows can be moved by dragging their background.
    nonisolated public func windowBackgroundDragBehavior(_ behavior: WindowInteractionBehavior) -> some Scene {
        configureWindows { $0.windowBehavior.backgroundDrag = behavior }
    }

    /// Sets the toolbar style for the scene's windows.
    nonisolated public func windowToolbarStyle<S: WindowToolbarStyle>(_ style: S) -> some Scene {
        let showsTitle: Bool? = (style as? UnifiedWindowToolbarStyle)?.showsTitle
        return configureWindows { $0.windowBehavior.unifiedToolbarShowsTitle = showsTitle }
    }
}

extension View {
    /// Sets whether the window that holds this view can be minimized.
    nonisolated public func windowMinimizeBehavior(_ behavior: WindowInteractionBehavior) -> some View {
        background(MinimizeControl(behavior: behavior))
    }
}

private struct MinimizeControl: NSViewRepresentable {
    let behavior: WindowInteractionBehavior

    func makeNSView(context: Context) -> MinimizeView {
        let view = MinimizeView(frame: .zero)
        view.behavior = behavior
        return view
    }

    func updateNSView(_ view: MinimizeView, context: Context) {
        view.behavior = behavior
    }

    static func dismantleNSView(_ view: MinimizeView, coordinator: ()) {
        view.behavior = .automatic
    }
}

private final class MinimizeView: NSView {
    private var original: Bool?
    var behavior: WindowInteractionBehavior = .automatic {
        didSet { apply(behavior) }
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        apply(.automatic)
        super.viewWillMove(toWindow: newWindow)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        apply(behavior)
    }

    private func apply(_ behavior: WindowInteractionBehavior) {
        guard let window, let enabled = behavior.enabledValue ?? original else { return }
        if original == nil { original = window.styleMask.contains(.miniaturizable) }
        if enabled {
            window.styleMask.insert(.miniaturizable)
        } else {
            window.styleMask.remove(.miniaturizable)
        }
        if behavior.enabledValue == nil { original = nil }
    }
}
#endif
