#if !os(macOS)
import GLKitPrivate
import QuartzCore
import UIKit

/// What a subclass may have.
@objc private protocol Updates {
    @objc optional func update()
}

private final class Frames {
    var times = FrameTimes()
}

@objc @implementation extension GLKViewController {
    @nonobjc private final let frames = Frames()
    @nonobjc private final var link: CADisplayLink?
    @nonobjc private final var isVisible = false

    unowned(unsafe) var delegate: (any GLKViewControllerDelegate)?
    var pauseOnWillResignActive = true
    var resumeOnDidBecomeActive = true

    // QUIRK: this is at least 1, and framesPerSecond is the same, also for what a display can't show. Seen through the public
    // properties on macOS 27.0, whose Mac Catalyst has the framework; testController pins it.
    @nonobjc private final var rate = 30
    var preferredFramesPerSecond: Int {
        get { rate }
        set {
            rate = max(newValue, 1)
            link?.preferredFramesPerSecond = rate
        }
    }
    var framesPerSecond: Int { rate }

    @nonobjc private final var pauses = false
    @objc(paused) var isPaused: Bool {
        @objc(isPaused) get { pauses }
        set {
            guard newValue != pauses else { return }
            delegate?.glkViewController?(self, willPause: newValue)
            pauses = newValue
            run()
        }
    }

    public override init(nibName: String?, bundle: Bundle?) {
        super.init(nibName: nibName, bundle: bundle)
        observe()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        observe()
    }

    deinit {
        link?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    @nonobjc private final func observe() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(gl_willResignActive), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(gl_didBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    @objc private final func gl_willResignActive() { if pauseOnWillResignActive { isPaused = true } }
    @objc private final func gl_didBecomeActive() { if resumeOnDidBecomeActive { isPaused = false } }

    // MARK: The view

    public override func loadView() {
        // One of a nib or a storyboard, or else one of the screen's size.
        if nibName != nil { super.loadView() } else { view = GLKView(frame: UIScreen.main.bounds) }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        if let view = view as? GLKView, view.delegate == nil { view.delegate = self }
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isVisible = true
        run()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isVisible = false
        run()
    }

    // For subclasses, which draw here if they aren't the delegate of their view.
    @objc(glkView:drawInRect:) func glkView(_ view: GLKView, drawIn rect: CGRect) {}

    // MARK: Frames

    /// The display link keeps its target, so that it has one that doesn't keep the controller.
    @nonobjc private final func run() {
        let runs = isVisible && !isPaused
        guard runs != (link != nil) else { return }
        link?.invalidate()
        link = nil
        guard runs else { return }
        frames.times.resume(at: CACurrentMediaTime())
        let link = CADisplayLink(target: Ticker(self), selector: #selector(Ticker.tick))
        link.preferredFramesPerSecond = rate
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @nonobjc fileprivate final func drawFrame() {
        frames.times.update(at: CACurrentMediaTime())
        // A subclass's own goes first.
        if responds(to: #selector(Updates.update)) {
            unsafeBitCast(self, to: Updates.self).update?()
        } else {
            delegate?.glkViewControllerUpdate(self)
        }
        guard let view = viewIfLoaded as? GLKView else { return }
        view.display()
        frames.times.draw(at: CACurrentMediaTime())
    }

    var framesDisplayed: Int { frames.times.framesDisplayed }
    var timeSinceFirstResume: TimeInterval { frames.times.sinceFirstResume(at: CACurrentMediaTime()) }
    var timeSinceLastResume: TimeInterval { frames.times.sinceLastResume(at: CACurrentMediaTime()) }
    var timeSinceLastUpdate: TimeInterval { frames.times.sinceLastUpdate }
    var timeSinceLastDraw: TimeInterval { frames.times.sinceLastDraw(at: CACurrentMediaTime()) }
}

private final class Ticker: NSObject {
    private weak var controller: GLKViewController?
    init(_ controller: GLKViewController) { self.controller = controller }
    @objc func tick(_ link: CADisplayLink) {
        guard let controller else { return link.invalidate() }
        controller.drawFrame()
    }
}
#endif
