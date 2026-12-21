import Foundation
import QuartzCorePrivate

/// What a link's display link calls each frame.
private final class FrameTarget: NSObject {
    weak var link: CAMetalDisplayLink?
    @objc func frame(_ sender: CADisplayLink) { link?.tick(sender) }
}

@objc @implementation
extension CAMetalDisplayLink.Update {
    @nonobjc final var drawableValue: CAMetalDrawable?
    @nonobjc final var target: CFTimeInterval = 0
    @nonobjc final var presentation: CFTimeInterval = 0

    /// The drawable to draw the frame into.
    @objc var drawable: CAMetalDrawable { drawableValue! }
    /// When the frame is due.
    @objc var targetTimestamp: CFTimeInterval { target }
    /// When the frame is shown.
    @objc var targetPresentationTimestamp: CFTimeInterval { presentation }
}

@objc @implementation
extension CAMetalDisplayLink {
    @nonobjc private let layer: CAMetalLayer
    @nonobjc private var link: CADisplayLink?
    @nonobjc private let frameTarget = FrameTarget()
    @nonobjc private var held = false
    @nonobjc private var latency: Float = 2
    @nonobjc private var range = CAFrameRateRange(minimum: 0, maximum: 0, __preferred: 0)

    /// Makes a link for a layer.
    @objc(initWithMetalLayer:) init(metalLayer layer: CAMetalLayer) {
        self.layer = layer
        super.init()
        frameTarget.link = self
    }

    /// What receives the frames.
    @objc weak var delegate: CAMetalDisplayLinkDelegate?

    /// Starts the calls on a run loop.
    @objc(addToRunLoop:forMode:) func add(to runLoop: RunLoop, forMode mode: RunLoop.Mode) {
        guard link == nil else { return }
        let made = CADisplayLink(target: frameTarget, selector: #selector(FrameTarget.frame(_:)))
        made.preferredFrameRateRange = range
        made.isPaused = held
        made.add(to: runLoop, forMode: mode)
        link = made
    }

    /// Stops the calls.
    @objc(removeFromRunLoop:forMode:) func remove(from runLoop: RunLoop, forMode mode: RunLoop.Mode) { invalidate() }

    /// Stops the calls for good.
    @objc func invalidate() {
        link?.invalidate()
        link = nil
    }

    /// How many frames ahead the presentation is.
    @objc var preferredFrameLatency: Float {
        get { latency }
        set { latency = max(newValue, 1) }
    }

    /// The range of rates wanted.
    @objc var preferredFrameRateRange: CAFrameRateRange {
        get { range }
        set { range = newValue; link?.preferredFrameRateRange = newValue }
    }

    /// Whether the calls are held back.
    @objc(paused) var isPaused: Bool {
        @objc(isPaused) get { held }
        @objc(setPaused:) set { held = newValue; link?.isPaused = newValue }
    }

    /// One frame: the layer's next drawable, in an update for the delegate; none when no drawable is ready.
    @nonobjc final func tick(_ sender: CADisplayLink) {
        guard !held, let delegate, let drawable = layer.nextDrawable() else { return }
        let update = CAMetalDisplayLink.Update()
        update.drawableValue = drawable
        update.target = sender.targetTimestamp
        update.presentation = sender.targetTimestamp + Double(max(latency - 1, 0)) * sender.duration
        delegate.metalDisplayLink(self, needsUpdate: update)
    }
}
