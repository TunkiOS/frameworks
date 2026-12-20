import Foundation
import SwiftUI
@_exported import SpriteKit

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
private typealias HostRepresentable = NSViewRepresentable
#else
import UIKit
private typealias HostRepresentable = UIViewRepresentable
#endif

/// A SwiftUI view that shows an `SKScene` in an `SKView` it creates and keeps in step with its inputs.
@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, *)
@MainActor @preconcurrency public struct SpriteView: View {
    /// Switches for how the view draws its scene.
    @available(watchOS, unavailable)
    public struct Options: OptionSet, Sendable {
        /// The bit set that identifies the options.
        public let rawValue: Int
        /// Creates options from a raw bit set.
        public init(rawValue: Int) { self.rawValue = rawValue }
        /// The view composites over what is behind it instead of drawing an opaque background.
        public static let allowsTransparency = Options(rawValue: 1 << 0)
        /// Nodes with the same depth are drawn in an unspecified order, which lets the renderer batch them.
        public static let ignoresSiblingOrder = Options(rawValue: 1 << 1)
        /// Nodes outside the visible area are not drawn.
        public static let shouldCullNonVisibleNodes = Options(rawValue: 1 << 2)
        /// The type of an element when written as an array literal.
        public typealias ArrayLiteralElement = Options
        /// The type of an element of the option set.
        public typealias Element = Options
        /// The type of the raw value.
        public typealias RawValue = Int
    }

    /// Switches for the statistics and overlays the view draws on top of its scene.
    public struct DebugOptions: OptionSet, Sendable {
        /// The bit set that identifies the options.
        public let rawValue: Int
        /// Creates options from a raw bit set.
        public init(rawValue: Int) { self.rawValue = rawValue }
        /// Shows the frame rate.
        public static let showsFPS = DebugOptions(rawValue: 1 << 0)
        /// Shows the number of draw passes per frame.
        public static let showsDrawCount = DebugOptions(rawValue: 1 << 1)
        /// Shows the number of nodes in the scene.
        public static let showsNodeCount = DebugOptions(rawValue: 1 << 2)
        /// Shows the number of quads drawn per frame.
        public static let showsQuadCount = DebugOptions(rawValue: 1 << 3)
        /// Outlines physics bodies.
        public static let showsPhysics = DebugOptions(rawValue: 1 << 4)
        /// Shows the areas physics fields affect.
        public static let showsFields = DebugOptions(rawValue: 1 << 5)
        /// The type of an element when written as an array literal.
        public typealias ArrayLiteralElement = DebugOptions
        /// The type of an element of the option set.
        public typealias Element = DebugOptions
        /// The type of the raw value.
        public typealias RawValue = Int
    }

    nonisolated(unsafe) private let scene: SKScene
    nonisolated(unsafe) private let transition: SKTransition?
    private let isPaused: Bool
    private let preferredFramesPerSecond: Int
    private let options: Options
    private let debugOptions: DebugOptions
    nonisolated(unsafe) private let shouldRender: @MainActor (TimeInterval) -> Bool

    /// Creates a view for a scene, with the default options.
    nonisolated public init(scene: SKScene, transition: SKTransition? = nil, isPaused: Bool = false, preferredFramesPerSecond: Int = 60) {
        self.init(scene: scene, transition: transition, isPaused: isPaused, preferredFramesPerSecond: preferredFramesPerSecond,
                  options: [.shouldCullNonVisibleNodes], debugOptions: [], shouldRender: { _ in true })
    }

    /// Creates a view for a scene with drawing options and a render gate.
    @available(watchOS, unavailable)
    @preconcurrency nonisolated public init(scene: SKScene, transition: SKTransition? = nil, isPaused: Bool = false, preferredFramesPerSecond: Int = 60, options: Options = [.shouldCullNonVisibleNodes], shouldRender: @escaping @MainActor (TimeInterval) -> Bool = { _ in true }) {
        self.init(scene: scene, transition: transition, isPaused: isPaused, preferredFramesPerSecond: preferredFramesPerSecond,
                  options: options, debugOptions: [], shouldRender: shouldRender)
    }

    /// Creates a view for a scene with drawing options, debug overlays and a render gate.
    @available(iOS 15.0, macOS 12.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @preconcurrency nonisolated public init(scene: SKScene, transition: SKTransition? = nil, isPaused: Bool = false, preferredFramesPerSecond: Int = 60, options: Options = [.shouldCullNonVisibleNodes], debugOptions: DebugOptions, shouldRender: @escaping @MainActor (TimeInterval) -> Bool = { _ in true }) {
        self.scene = scene
        self.transition = transition
        self.isPaused = isPaused
        self.preferredFramesPerSecond = preferredFramesPerSecond
        self.options = options
        self.debugOptions = debugOptions
        self.shouldRender = shouldRender
    }

    /// The view's content: the scene's host.
    @MainActor @preconcurrency public var body: some View {
        Host(scene: scene, transition: transition, isPaused: isPaused, preferredFramesPerSecond: preferredFramesPerSecond,
             options: options, debugOptions: debugOptions, shouldRender: shouldRender)
    }

    /// Bridges an `SKView` into SwiftUI.
    private struct Host: HostRepresentable {
        let scene: SKScene
        let transition: SKTransition?
        let isPaused: Bool
        let preferredFramesPerSecond: Int
        let options: Options
        let debugOptions: DebugOptions
        let shouldRender: @MainActor (TimeInterval) -> Bool

        /// Answers the view's render gate with the closure given to `SpriteView`.
        final class Coordinator: NSObject, SKViewDelegate {
            var shouldRender: @MainActor (TimeInterval) -> Bool = { _ in true }
            func view(_ view: SKView, shouldRenderAtTime time: TimeInterval) -> Bool {
                MainActor.assumeIsolated { shouldRender(time) }
            }
        }

        func makeCoordinator() -> Coordinator { Coordinator() }

        private func make(_ context: Context) -> SKView {
            let view = SKView()
            view.delegate = context.coordinator
            update(view, context)
            view.presentScene(scene)
            return view
        }

        private func update(_ view: SKView, _ context: Context) {
            context.coordinator.shouldRender = shouldRender
            view.isPaused = isPaused
            view.preferredFramesPerSecond = preferredFramesPerSecond
            view.allowsTransparency = options.contains(.allowsTransparency)
            view.ignoresSiblingOrder = options.contains(.ignoresSiblingOrder)
            view.shouldCullNonVisibleNodes = options.contains(.shouldCullNonVisibleNodes)
            view.showsFPS = debugOptions.contains(.showsFPS)
            view.showsDrawCount = debugOptions.contains(.showsDrawCount)
            view.showsNodeCount = debugOptions.contains(.showsNodeCount)
            view.showsQuadCount = debugOptions.contains(.showsQuadCount)
            view.showsPhysics = debugOptions.contains(.showsPhysics)
            view.showsFields = debugOptions.contains(.showsFields)
            if view.scene !== scene {
                if let transition { view.presentScene(scene, transition: transition) } else { view.presentScene(scene) }
            }
        }

        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        func makeNSView(context: Context) -> SKView { make(context) }
        func updateNSView(_ view: SKView, context: Context) { update(view, context) }
        #else
        func makeUIView(context: Context) -> SKView { make(context) }
        func updateUIView(_ view: SKView, context: Context) { update(view, context) }
        #endif
    }
}
