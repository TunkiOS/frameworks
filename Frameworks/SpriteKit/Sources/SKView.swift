import Foundation
import QuartzCore
import SpriteCore
import SpriteGraph
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKView {
    @nonobjc final fileprivate var renderer: SoftwareRenderer?
    @nonobjc final fileprivate var presenter: ScenePresenter?
    @nonobjc final fileprivate var timer: Timer?
    @nonobjc final fileprivate var presentedScene: SKScene?
    @nonobjc final fileprivate var pausedValue: Bool = false
    @nonobjc final fileprivate var framesPerSecond: Int = 0
    /// The last frame with the debug overlays on it, if any were drawn.
    @nonobjc final fileprivate var overlaidImage: PixelBuffer?
    @nonobjc final fileprivate var lastRenderTime: TimeInterval?
    @nonobjc final fileprivate var measuredFramesPerSecond: Double = 0
    @objc(paused) var isPaused: Bool {
        @objc(isPaused) get { pausedValue }
        @objc(setPaused:) set {
            pausedValue = newValue
            MainActor.assumeIsolated { presenter?.isPaused = newValue }
        }
    }
    /// Whether to write the frame rate over the picture, at the bottom-right.
    var showsFPS: Bool = false
    /// Whether to write the draw count over the picture, at the bottom-right.
    var showsDrawCount: Bool = false
    /// Whether to write the node count over the picture, at the bottom-right.
    var showsNodeCount: Bool = false
    /// Whether to write the quad count over the picture, at the bottom-right.
    var showsQuadCount: Bool = false
    /// Whether to outline physics bodies over the picture.
    var showsPhysics: Bool = false
    /// Whether to draw the regions of physics fields over the picture.
    var showsFields: Bool = false
    @nonobjc private var _isAsynchronous: Bool = true
    @objc(asynchronous) var isAsynchronous: Bool { @objc(isAsynchronous) get { _isAsynchronous } @objc(setAsynchronous:) set { _isAsynchronous = newValue } }
    var allowsTransparency: Bool = false
    @nonobjc final fileprivate var siblingOrderIgnored: Bool = false
    var ignoresSiblingOrder: Bool {
        get { siblingOrderIgnored }
        set {
            siblingOrderIgnored = newValue
            (presentedScene?.engineNode as? SpriteGraph.Scene)?.ignoresSiblingOrder = newValue
        }
    }
    var shouldCullNonVisibleNodes: Bool = true
    var preferredFramesPerSecond: Int {
        get { framesPerSecond }
        set {
            framesPerSecond = newValue
            MainActor.assumeIsolated { presenter?.preferredFramesPerSecond = newValue > 0 ? newValue : 60 }
            restartTimer()
        }
    }
    var disableDepthStencilBuffer: Bool = false
    weak var delegate: (any SKViewDelegate)?
    var frameInterval: Int = 0
    var preferredFrameRate: Float = 0
    @objc(presentScene:) func presentScene(_ scene: SKScene?) { present(scene, transition: nil) }
    @objc(presentScene:transition:) func presentScene(_ scene: SKScene, transition: SKTransition) { present(scene, transition: transition) }
    var scene: SKScene? { presentedScene }
    @objc(textureFromNode:) func texture(from node: SKNode) -> SKTexture? { texture(from: node, crop: node.calculateAccumulatedFrame()) }
    @objc(textureFromNode:crop:) func texture(from node: SKNode, crop: CGRect) -> SKTexture? {
        let width = max(Int(crop.width.rounded(.up)), 1), height = max(Int(crop.height.rounded(.up)), 1)
        let size = Vector2(Float(width), Float(height))
        let scene = SpriteGraph.Scene(size: size)
        scene.backgroundColor = .clear
        let stand = SpriteGraph.Node()
        stand.position = Vector2(-Float(crop.minX), -Float(crop.minY))
        scene.addChild(stand)
        // The node is drawn alone, at its own origin, then put back where it was.
        let engine = node.engineNode
        let parent = engine.parent
        let index = parent?.children.firstIndex { $0 === engine }
        let position = engine.position
        engine.removeFromParent()
        engine.position = .zero
        stand.addChild(engine)
        defer {
            engine.removeFromParent()
            engine.position = position
            if let parent, let index { parent.insertChild(engine, at: min(index, parent.children.count)) }
        }
        let frame = MainActor.assumeIsolated { scene.makeFrame(viewportSize: size) }
        guard let texture = try? SoftwareRenderer(width: width, height: height).makeTexture(rendering: frame, size: size, clearColor: .clear) else { return nil }
        let result = SKTexture()
        result.engineTexture = texture
        return result
    }
    @objc(convertPoint:toScene:) func convert(_ point: CGPoint, to scene: SKScene) -> CGPoint {
        let flipped = Vector2(Float(point.x), Float(bounds.height - point.y))
        return CGPoint((scene.engineNode as! SpriteGraph.Scene).convertPoint(fromView: flipped))
    }
    @objc(convertPoint:fromScene:) func convert(_ point: CGPoint, from scene: SKScene) -> CGPoint {
        let viewPoint = (scene.engineNode as! SpriteGraph.Scene).convertPoint(toView: point.vector)
        return CGPoint(x: CGFloat(viewPoint.x), y: bounds.height - CGFloat(viewPoint.y))
    }
#if os(macOS) && !targetEnvironment(macCatalyst)
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
#endif
}

extension SKView {
    /// Makes the scene the one the view draws, with an optional transition.
    @nonobjc final fileprivate func present(_ scene: SKScene?, transition: SKTransition?) {
        presentedScene?.setValue(nil, forKey: "view")
        scene?.setValue(self, forKey: "view")
        presentedScene = scene
        MainActor.assumeIsolated {
            let presenter = ensurePresenter()
            if let scene {
                (scene.engineNode as? SpriteGraph.Scene)?.ignoresSiblingOrder = siblingOrderIgnored
                presenter.presentScene(scene.engineNode as? SpriteGraph.Scene, transition: transition?.engineTransition)
            } else {
                presenter.presentScene(nil)
            }
        }
        restartTimer()
    }

    @MainActor @nonobjc final fileprivate func ensurePresenter() -> ScenePresenter {
        if let presenter { return presenter }
        let renderer = SoftwareRenderer(width: max(Int(bounds.width.rounded()), 1), height: max(Int(bounds.height.rounded()), 1))
        let made = ScenePresenter(backend: renderer)
        made.isPaused = pausedValue
        made.preferredFramesPerSecond = framesPerSecond > 0 ? framesPerSecond : 60
        self.renderer = renderer
        presenter = made
        return made
    }

    @nonobjc final fileprivate func restartTimer() {
        timer?.invalidate()
        timer = nil
        guard presentedScene != nil, window != nil || true else { return }
        let rate = Double(framesPerSecond > 0 ? framesPerSecond : 60)
        let made = Timer(timeInterval: 1 / rate, repeats: true) { [weak self] _ in
            self?.renderFrame(atTime: ProcessInfo.processInfo.systemUptime)
        }
        RunLoop.main.add(made, forMode: .common)
        timer = made
    }

    /// Draws one frame at the given time in seconds, as the view's timer does.
    @objc(sk_renderFrameAtTime:) final func renderFrame(atTime time: TimeInterval) {
        MainActor.assumeIsolated {
            guard let presenter, let renderer else { return }
            let width = max(Int(bounds.width.rounded()), 1), height = max(Int(bounds.height.rounded()), 1)
            if Int(renderer.drawableSize.x) != width || Int(renderer.drawableSize.y) != height { renderer.resize(width: width, height: height) }
            if let delegate, delegate.responds(to: #selector(SKViewDelegate.view(_:shouldRenderAtTime:))), !(delegate.view?(self, shouldRenderAtTime: time) ?? true) { return }
            guard (try? presenter.renderFrame(atTime: time)) == true else { return }
            if let last = lastRenderTime, time > last {
                let rate = 1 / (time - last)
                measuredFramesPerSecond = measuredFramesPerSecond == 0 ? rate : measuredFramesPerSecond * 0.9 + rate * 0.1
            }
            lastRenderTime = time
            var overlays: DebugOverlayOptions = []
            if showsFPS { overlays.insert(.framesPerSecond) }
            if showsNodeCount { overlays.insert(.nodeCount) }
            if showsDrawCount { overlays.insert(.drawCount) }
            if showsQuadCount { overlays.insert(.quadCount) }
            if showsPhysics { overlays.insert(.physics) }
            if showsFields { overlays.insert(.fields) }
            overlaidImage = nil
            if !overlays.isEmpty, let scene = presenter.scene, let frame = renderer.lastFrame {
                var image = renderer.image
                DebugOverlay.draw(overlays, scene: scene, frame: frame, framesPerSecond: measuredFramesPerSecond > 0 ? Int(measuredFramesPerSecond.rounded()) : nil, onto: &image)
                overlaidImage = image
            }
            show(overlaidImage ?? renderer.image)
        }
    }

    /// The pixels of the last frame as an image.
    @nonobjc final func snapshot() -> CGImage? {
        guard let image = overlaidImage ?? renderer?.image else { return nil }
        guard let provider = CGDataProvider(data: Data(image.pixels) as CFData) else { return nil }
        return CGImage(width: image.width, height: image.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: image.pitch,
                       space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }

    @nonobjc final fileprivate func show(_ image: PixelBuffer) {
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        wantsLayer = true
        #endif
        let contents = snapshot()
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        layer?.contents = contents
        #else
        layer.contents = contents
        #endif
    }
}
