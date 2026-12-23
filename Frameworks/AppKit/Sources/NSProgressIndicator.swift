#if os(macOS)
import AppKitPrivate
import Foundation

// A progress indicator keeps a value inside a range and whether it shows
// activity without a value. Starting its animation sets a flag; nothing here
// draws.

@objc @implementation
extension NSProgressIndicator {
    private var progressLow = 0.0
    private var progressHigh = 100.0
    /// The numbers behind the indicator, gathered.
    @nonobjc private final var progressScale: ProgressScale {
        get { ProgressScale(minValue: progressLow, maxValue: progressHigh) }
        set { progressLow = newValue.minValue; progressHigh = newValue.maxValue }
    }
    private var progressValue = 0.0
    private var progressIndeterminate = true
    private var progressSize = NSControl.ControlSize.regular
    private var progressStyle = NSProgressIndicator.Style.bar
    private var progressDisplayedWhenStopped = true
    private var progressThreaded = true
    private var progressAnimating = false
    private var progressBezeled = true
    private var progressTracked: Progress?
    private var progressObservation: NSKeyValueObservation?

    /// Makes a progress indicator from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedProgressState(coder)
    }

    /// Makes an indeterminate bar with the range 0 to 100.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
    }

    /// Makes an indicator with an empty frame.
    @objc override init() {
        super.init()
    }

    /// An indicator is laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    /// Whether the indicator shows activity without a value.
    @objc(indeterminate) var isIndeterminate: Bool {
        @objc(isIndeterminate) get { progressIndeterminate }
        set { progressIndeterminate = newValue; needsDisplay = true }
    }

    /// The size.
    @objc var controlSize: NSControl.ControlSize {
        get { progressSize }
        set { progressSize = newValue; needsDisplay = true }
    }

    /// The value, inside the range.
    /// QUIRK: setting a value outside the range keeps the nearest end, and changing the range later leaves the value where it was; observed on macOS 27.0.1 through NSProgressIndicator.doubleValue, pinned by ValueControlTests.
    @objc var doubleValue: Double {
        get { progressValue }
        set { progressValue = progressScale.clamped(newValue); needsDisplay = true }
    }

    /// Adds to the value, keeping it in the range.
    @objc(incrementBy:) func increment(by delta: Double) { doubleValue = progressValue + delta }

    /// The value of an empty bar.
    @objc var minValue: Double {
        get { progressScale.minValue }
        set { progressScale.minValue = newValue; needsDisplay = true }
    }

    /// The value of a full bar.
    @objc var maxValue: Double {
        get { progressScale.maxValue }
        set { progressScale.maxValue = newValue; needsDisplay = true }
    }

    /// The look.
    @objc var style: NSProgressIndicator.Style {
        get { progressStyle }
        set { progressStyle = newValue; needsDisplay = true }
    }

    /// Whether the indicator shows while stopped.
    @objc(displayedWhenStopped) var isDisplayedWhenStopped: Bool {
        @objc(isDisplayedWhenStopped) get { progressDisplayedWhenStopped }
        set { progressDisplayedWhenStopped = newValue; needsDisplay = true }
    }

    /// Whether a threaded animation is asked for.
    @objc var usesThreadedAnimation: Bool {
        get { progressThreaded }
        set { progressThreaded = newValue }
    }

    /// The progress followed: its fraction completed sets the value on the range 0 to 100, and an unknown total makes the indicator indeterminate.
    @objc var observedProgress: Progress? {
        get { progressTracked }
        set {
            progressObservation = nil
            progressTracked = newValue
            guard let tracked = newValue else { return }
            progressScale = ProgressScale(minValue: 0, maxValue: 100)
            follow(tracked)
            progressObservation = tracked.observe(\.fractionCompleted, options: []) { [weak self] progress, _ in
                self?.follow(progress)
            }
        }
    }

    private func follow(_ tracked: Progress) {
        progressIndeterminate = tracked.isIndeterminate
        doubleValue = tracked.fractionCompleted * 100
    }

    /// Starts the animation.
    @objc(startAnimation:) func startAnimation(_ sender: Any?) { progressAnimating = true; needsDisplay = true }

    /// Stops the animation.
    @objc(stopAnimation:) func stopAnimation(_ sender: Any?) { progressAnimating = false; needsDisplay = true }

    /// The frame stays as it is.
    @objc func sizeToFit() {}

    /// Whether the bar has a bezel.
    @objc(bezeled) var isBezeled: Bool {
        @objc(isBezeled) get { progressBezeled }
        set { progressBezeled = newValue; needsDisplay = true }
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeProgressIndicatorState(coder)
    }
}
#endif
