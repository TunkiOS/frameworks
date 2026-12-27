import Foundation
import QuartzCore

// Update links. There is no display-driven update cycle here, so an enabled
// link's own timer starts each update at its preferred rate (60 a second by
// default), and the link runs its actions in phase order. Late events are
// never handled separately, so the low-latency phases are skipped and
// updates never confirm low-latency dispatch.

@objc @implementation
extension UIUpdateActionPhase {
    @nonobjc final var phaseOrder = 0

    /// A phase at a place in the order.
    @objc(_compatInitWithOrder:) private init(order: Int) {
        phaseOrder = order
        super.init()
    }

    /// A phase that is none of an update's: a link never runs what is added to it.
    @objc override init() {
        phaseOrder = UpdatePhases.none
        super.init()
    }

    /// The phase at a place in the order, made once.
    @nonobjc final class func phase(_ order: Int) -> UIUpdateActionPhase {
        if let made = UpdatePhases.made[order] { return made }
        let made = UIUpdateActionPhase(order: order)
        UpdatePhases.made[order] = made
        return made
    }

    /// First.
    @objc class var afterUpdateScheduled: UIUpdateActionPhase { phase(0) }
    /// Second.
    @objc class var beforeEventDispatch: UIUpdateActionPhase { phase(1) }
    /// Third.
    @objc class var afterEventDispatch: UIUpdateActionPhase { phase(2) }
    /// Fourth.
    @objc class var beforeCADisplayLinkDispatch: UIUpdateActionPhase { phase(3) }
    /// Fifth.
    @objc class var afterCADisplayLinkDispatch: UIUpdateActionPhase { phase(4) }
    /// Sixth.
    @objc class var beforeCATransactionCommit: UIUpdateActionPhase { phase(5) }
    /// Seventh.
    @objc class var afterCATransactionCommit: UIUpdateActionPhase { phase(6) }
    /// Eighth; skipped here.
    @objc class var beforeLowLatencyEventDispatch: UIUpdateActionPhase { phase(7) }
    /// Ninth; skipped here.
    @objc class var afterLowLatencyEventDispatch: UIUpdateActionPhase { phase(8) }
    /// Tenth; skipped here.
    @objc class var beforeLowLatencyCATransactionCommit: UIUpdateActionPhase { phase(9) }
    /// Eleventh; skipped here.
    @objc class var afterLowLatencyCATransactionCommit: UIUpdateActionPhase { phase(10) }
    /// Last.
    @objc class var afterUpdateComplete: UIUpdateActionPhase { phase(11) }
}

/// The phases made so far.
@MainActor
enum UpdatePhases {
    static var made: [Int: UIUpdateActionPhase] = [:]
    /// The places of the low-latency phases, which are skipped.
    static let lowLatency = 7...10
    /// The place of a phase made with `init`, before every other.
    nonisolated static let none = -1
}

@objc @implementation
extension UIUpdateInfo {
    @nonobjc final var timing = UpdateTiming()

    /// Information for one update.
    @objc(_compatInitWithModelTime:frameDuration:immediate:) private init(modelTime: TimeInterval, frameDuration: TimeInterval, immediate: Bool) {
        timing = UpdateTiming(modelTime: modelTime, frameDuration: frameDuration, immediate: immediate)
        super.init()
    }

    /// Information for no update: every time is zero.
    @objc override init() {
        timing = UpdateTiming(modelTime: 0, frameDuration: 0, immediate: false)
        super.init()
    }

    /// Information for an update that starts now.
    @nonobjc final class func starting(frameDuration: TimeInterval, immediate: Bool) -> UIUpdateInfo {
        UIUpdateInfo(modelTime: ProcessInfo.processInfo.systemUptime, frameDuration: frameDuration, immediate: immediate)
    }

    /// The update a link of the scene is running.
    @objc(currentUpdateInfoForWindowScene:) class func current(for windowScene: UIWindowScene) -> Self? {
        UpdateLinks.running.first { $0.linkRecord.scene === windowScene || $0.linkRecord.view?.window?.windowScene === windowScene }?.linkRecord.current as? Self
    }

    /// The update a link of the view's window is running.
    @objc(currentUpdateInfoForView:) class func current(for view: UIView) -> Self? {
        guard let window = view.window else { return nil }
        return UpdateLinks.running.first {
            $0.linkRecord.view?.window === window || ($0.linkRecord.scene != nil && $0.linkRecord.scene === window.windowScene)
        }?.linkRecord.current as? Self
    }

    /// The time content is drawn for.
    @objc var modelTime: TimeInterval { timing.modelTime }
    /// One frame after the model time.
    @objc var completionDeadlineTime: TimeInterval { timing.modelTime + timing.frameDuration }
    /// One frame after the model time when presented at once, two otherwise.
    @objc var estimatedPresentationTime: TimeInterval { timing.modelTime + timing.frameDuration * (timing.immediate ? 1 : 2) }
    /// Whether the link asked for immediate presentation.
    @objc(isImmediatePresentationExpected) final func immediatePresentationExpectedGetter() -> Bool { timing.immediate }
    @objc(immediatePresentationExpected) var isImmediatePresentationExpected: Bool { timing.immediate }
    /// Never: late events are not handled separately here.
    @objc(isLowLatencyEventDispatchConfirmed) final func lowLatencyEventDispatchConfirmedGetter() -> Bool { false }
    @objc(lowLatencyEventDispatchConfirmed) var isLowLatencyEventDispatchConfirmed: Bool { false }
    /// Never, as the low-latency phases are skipped.
    @objc(isPerformingLowLatencyPhases) final func performingLowLatencyPhasesGetter() -> Bool { false }
    @objc(performingLowLatencyPhases) var isPerformingLowLatencyPhases: Bool { false }
}

/// An update's times.
struct UpdateTiming {
    var modelTime: TimeInterval = 0
    var frameDuration: TimeInterval = 1.0 / 60
    var immediate = false
}

@objc @implementation
extension UIUpdateLink {
    @nonobjc final let linkRecord = UpdateLinkRecord()

    /// A disabled link for a view or a window scene.
    @objc(_compatInitWithView:windowScene:) private init(view: UIView?, windowScene: UIWindowScene?) {
        linkRecord.view = view
        linkRecord.scene = windowScene
        super.init()
    }

    /// A disabled link for no view, which runs nothing when enabled.
    @objc override init() {
        super.init()
    }

    /// Adds a block at a phase.
    @objc(addActionToPhase:handler:) func addAction(to phase: UIUpdateActionPhase, handler: @escaping (UIUpdateLink, UIUpdateInfo) -> Void) {
        linkRecord.actions.append((phase.phaseOrder, .block(handler)))
    }

    /// Adds a message at a phase.
    @objc(addActionToPhase:target:selector:) func addAction(to phase: UIUpdateActionPhase, target: Any, selector: Selector) {
        linkRecord.actions.append((phase.phaseOrder, .message(target as AnyObject, selector)))
    }

    /// Whether the link runs; enabling it starts its timer.
    @objc(isEnabled) final func enabledGetter() -> Bool { linkRecord.timer != nil }
    @objc(enabled) var isEnabled: Bool {
        get { linkRecord.timer != nil }
        set {
            if newValue { start() } else { stop() }
        }
    }

    /// Kept; this link updates every frame either way.
    @objc var requiresContinuousUpdates: Bool {
        get { linkRecord.continuous }
        set { linkRecord.continuous = newValue }
    }

    /// Kept; late events are not handled separately here.
    @objc var wantsLowLatencyEventDispatch: Bool {
        get { linkRecord.lowLatency }
        set { linkRecord.lowLatency = newValue }
    }

    /// Whether updates expect immediate presentation.
    @objc var wantsImmediatePresentation: Bool {
        get { linkRecord.immediate }
        set { linkRecord.immediate = newValue }
    }

    /// The rates asked for; the preferred one sets the timer's rate.
    @objc var preferredFrameRateRange: CAFrameRateRange {
        get { linkRecord.rates }
        set {
            linkRecord.rates = newValue
            if linkRecord.timer != nil { stop(); start() }
        }
    }

    /// The update in progress.
    @objc func currentUpdateInfo() -> UIUpdateInfo? { linkRecord.current }

    /// Starts the timer.
    @nonobjc final func start() {
        guard linkRecord.timer == nil else { return }
        let rate = Double(linkRecord.rates.__preferred > 0 ? linkRecord.rates.__preferred : (linkRecord.rates.maximum > 0 ? linkRecord.rates.maximum : 60))
        let timer = Timer(timeInterval: 1 / rate, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.update(frameDuration: 1 / rate) }
        }
        RunLoop.main.add(timer, forMode: .common)
        linkRecord.timer = timer
    }

    /// Stops the timer.
    @nonobjc final func stop() {
        linkRecord.timer?.invalidate()
        linkRecord.timer = nil
    }

    /// Runs one update, if the link's view is in a window.
    @nonobjc final func update(frameDuration: TimeInterval) {
        if linkRecord.scene == nil && linkRecord.view?.window == nil { return }
        let info = UIUpdateInfo.starting(frameDuration: frameDuration, immediate: linkRecord.immediate)
        linkRecord.current = info
        UpdateLinks.running.append(self)
        defer {
            linkRecord.current = nil
            UpdateLinks.running.removeAll { $0 === self }
        }
        let ordered = linkRecord.actions.enumerated().sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }
        for (_, action) in ordered where action.0 != UpdatePhases.none && !UpdatePhases.lowLatency.contains(action.0) {
            switch action.1 {
            case .block(let handler): handler(self, info)
            case .message(let target, let selector): _ = target.perform(selector, with: self, with: info)
            }
        }
    }
}

/// The links whose updates are running.
@MainActor
enum UpdateLinks {
    static var running: [UIUpdateLink] = []
}

/// A link's target, actions, settings and timer.
final class UpdateLinkRecord {
    enum Action {
        case block((UIUpdateLink, UIUpdateInfo) -> Void)
        case message(AnyObject, Selector)
    }

    weak var view: UIView?
    weak var scene: UIWindowScene?
    var actions: [(Int, Action)] = []
    var continuous = false
    var lowLatency = false
    var immediate = false
    var rates = CAFrameRateRange(minimum: 0, maximum: 0, __preferred: 0)
    var timer: Timer?
    var current: UIUpdateInfo?

    deinit { timer?.invalidate() }
}
