// SwiftUI's SpriteKit view: an SKView presenting the app's scene, with the
// view's options, debug options, pause and frame rate set from the view's
// arguments at each update.

public import Foundation
public import SwiftUI
@_exported public import SpriteKit
import UIKit

/// A view that renders a SpriteKit scene.
@available(iOS 14.0, *)
@MainActor @preconcurrency
public struct SpriteView: View {
    /// Options for how the view renders its scene.
    public struct Options: OptionSet, Sendable {
        /// The raw bit mask.
        public let rawValue: Int
        /// Creates a set from a raw bit mask.
        public init(rawValue: Int) { self.rawValue = rawValue }
        /// Lets content behind the view show through the scene.
        public static let allowsTransparency = Options(rawValue: 1 << 1)
        /// Draws nodes in an order chosen for speed rather than sibling order.
        public static let ignoresSiblingOrder = Options(rawValue: 1 << 2)
        /// Skips drawing nodes that fall outside the visible area.
        public static let shouldCullNonVisibleNodes = Options(rawValue: 1 << 3)
    }

    /// The statistics and outlines the view shows over its scene.
    public struct DebugOptions: OptionSet, Sendable {
        /// The raw bit mask.
        public let rawValue: Int
        /// Creates a set from a raw bit mask.
        public init(rawValue: Int) { self.rawValue = rawValue }
        /// Shows the current frame rate.
        public static let showsFPS = DebugOptions(rawValue: 1 << 0)
        /// Shows how many draw passes each frame takes.
        public static let showsDrawCount = DebugOptions(rawValue: 1 << 1)
        /// Shows how many nodes the scene holds.
        public static let showsNodeCount = DebugOptions(rawValue: 1 << 2)
        /// Shows how many quads each frame draws.
        public static let showsQuadCount = DebugOptions(rawValue: 1 << 3)
        /// Outlines physics bodies.
        public static let showsPhysics = DebugOptions(rawValue: 1 << 4)
        /// Shows the areas physics fields act on.
        public static let showsFields = DebugOptions(rawValue: 1 << 5)
    }

    var scene: SKScene
    var transition: SKTransition?
    var isPaused: Bool
    var preferredFramesPerSecond: Int
    var options: Options
    var debugOptions: DebugOptions
    var shouldRender: @MainActor (TimeInterval) -> Bool

    /// Creates a view that presents `scene`, with default options.
    ///
    /// - Parameters:
    ///   - scene: The scene to present.
    ///   - transition: How to move from a previously shown scene, if any.
    ///   - isPaused: Whether the scene starts paused.
    ///   - preferredFramesPerSecond: The frame rate to ask for.
    nonisolated public init(scene: SKScene, transition: SKTransition? = nil, isPaused: Bool = false,
                            preferredFramesPerSecond: Int = 60) {
        self.init(scene: scene, transition: transition, isPaused: isPaused,
                  preferredFramesPerSecond: preferredFramesPerSecond, options: [.shouldCullNonVisibleNodes],
                  debugOptions: [], shouldRender: { _ in true })
    }

    /// Creates a view that presents `scene` with the given rendering options.
    ///
    /// `shouldRender` is asked before each frame and may return `false` to skip it.
    @preconcurrency
    nonisolated public init(scene: SKScene, transition: SKTransition? = nil, isPaused: Bool = false,
                            preferredFramesPerSecond: Int = 60, options: Options = [.shouldCullNonVisibleNodes],
                            shouldRender: @escaping @MainActor (TimeInterval) -> Bool = { _ in true }) {
        self.init(scene: scene, transition: transition, isPaused: isPaused,
                  preferredFramesPerSecond: preferredFramesPerSecond, options: options, debugOptions: [],
                  shouldRender: shouldRender)
    }

    /// Creates a view that presents `scene` with rendering and debug options.
    @available(iOS 15.0, *)
    @preconcurrency
    nonisolated public init(scene: SKScene, transition: SKTransition? = nil, isPaused: Bool = false,
                            preferredFramesPerSecond: Int = 60, options: Options = [.shouldCullNonVisibleNodes],
                            debugOptions: DebugOptions,
                            shouldRender: @escaping @MainActor (TimeInterval) -> Bool = { _ in true }) {
        self.scene = scene
        self.transition = transition
        self.isPaused = isPaused
        self.preferredFramesPerSecond = preferredFramesPerSecond
        self.options = options
        self.debugOptions = debugOptions
        self.shouldRender = shouldRender
    }

    /// The view's content: a SpriteKit view showing the scene.
    @MainActor @preconcurrency
    public var body: some View {
        SpriteKitView(view: self)
    }
}

@available(iOS 14.0, *)
extension SpriteView: Sendable {}

/// The SKView behind a SpriteView.
@available(iOS 14.0, *)
struct SpriteKitView: UIViewRepresentable {
    var view: SpriteView

    final class Coordinator: NSObject, SKViewDelegate {
        var shouldRender: @MainActor (TimeInterval) -> Bool = { _ in true }

        func view(_ view: SKView, shouldRenderAtTime time: TimeInterval) -> Bool {
            MainActor.assumeIsolated { shouldRender(time) }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> SKView {
        let skView = SKView(frame: .zero)
        skView.delegate = context.coordinator
        update(skView, context: context)
        return skView
    }

    func updateUIView(_ skView: SKView, context: Context) {
        update(skView, context: context)
    }

    private func update(_ skView: SKView, context: Context) {
        context.coordinator.shouldRender = view.shouldRender
        let options = view.options
        skView.allowsTransparency = options.contains(.allowsTransparency)
        skView.ignoresSiblingOrder = options.contains(.ignoresSiblingOrder)
        skView.shouldCullNonVisibleNodes = options.contains(.shouldCullNonVisibleNodes)
        let debug = view.debugOptions
        skView.showsFPS = debug.contains(.showsFPS)
        skView.showsDrawCount = debug.contains(.showsDrawCount)
        skView.showsNodeCount = debug.contains(.showsNodeCount)
        // Not every SKView implementation counts quads.
        if skView.responds(to: #selector(setter: SKView.showsQuadCount)) {
            skView.showsQuadCount = debug.contains(.showsQuadCount)
        }
        skView.showsPhysics = debug.contains(.showsPhysics)
        skView.showsFields = debug.contains(.showsFields)
        if skView.preferredFramesPerSecond != view.preferredFramesPerSecond {
            skView.preferredFramesPerSecond = view.preferredFramesPerSecond
        }
        if skView.scene !== view.scene {
            if let transition = view.transition, skView.scene != nil {
                skView.presentScene(view.scene, transition: transition)
            } else {
                skView.presentScene(view.scene)
            }
        }
        skView.isPaused = view.isPaused
    }
}
