import Foundation
import MobileTimer
import MobileTimerSupportPrivate
import NetAppsUtilities

@objc @implementation
extension DefaultDateProvider {
    func date() -> Date { .now }
    @objc(updateDate:)
    func update(_ date: Date) {}
}

private extension LapTimer {
    init(_ stopwatch: MTStopwatch) {
        self.init(phase: Phase(rawValue: stopwatch.state.rawValue) ?? .stopped, start: stopwatch.startDate, offset: stopwatch.offset, shown: stopwatch.currentInterval,
                  previous: stopwatch.previousLapsTotalInterval, laps: stopwatch.laps.map(\.doubleValue))
    }
    func fill(_ stopwatch: MTStopwatch) {
        stopwatch.state = MTStopwatchState(rawValue: phase.rawValue) ?? .stopped
        (stopwatch.startDate, stopwatch.offset, stopwatch.currentInterval) = (start, offset, shown)
        (stopwatch.previousLapsTotalInterval, stopwatch.laps) = (previous, laps.map { NSNumber(value: $0) })
    }
}

/// What a class can't have as stored properties, and the repeated update.
private final class ModelBox {
    var timer: LapTimer
    var ticker: Timer?
    var tokens: [any NSObjectProtocol] = []

    init(_ timer: LapTimer) { self.timer = timer }
    deinit {
        ticker?.invalidate()
        tokens.forEach(NotificationCenter.default.removeObserver)
    }
}

@objc @implementation
extension MTStopwatchViewModel {
    private final let box: ModelBox
    private final var watch: MTStopwatch
    private final let manager: MTStopwatchManager?
    private final weak var delegate: (any StopwatchViewModelDelegate)?
    private final let dateProvider: any StopwatchDateProvider
    /// Whether this one is telling the manager, whose notification then isn't news.
    private final var isTelling = false

    @objc(initWithStopwatch:manager:delegate:dateProvider:registerForNotifications:broadcastUpdates:)
    init(stopwatch: MTStopwatch, manager: MTStopwatchManager?, delegate: (any StopwatchViewModelDelegate)?, dateProvider: (any StopwatchDateProvider)?,
         registerForNotifications registersForNotifications: Bool, broadcastUpdates broadcastsUpdates: Bool) {
        (box, watch, self.manager, self.delegate) = (ModelBox(LapTimer(stopwatch)), stopwatch, manager, delegate)
        self.dateProvider = dateProvider ?? DefaultDateProvider()
        super.init()
        if registersForNotifications, let manager { follow(manager) }
    }
    @nonobjc private final func follow(_ manager: MTStopwatchManager) {
        let events: [(Notification.Name, (any StopwatchViewModelDelegate, MTStopwatch) -> Void)] = [
            (.MTStopwatchManagerDidStartLapTimer, { delegate, _ in delegate.didStartLapTimer() }),
            (.MTStopwatchManagerDidPauseLapTimer, { delegate, _ in delegate.didPauseLapTimer(); delegate.didPauseStopwatch() }),
            (.MTStopwatchManagerDidResumeLapTimer, { delegate, _ in delegate.didResumeLapTimer() }),
            (.MTStopwatchManagerDidLapLapTimer, { delegate, _ in delegate.didLapLapTimer() }),
            (.MTStopwatchManagerDidResetLapTimer, { delegate, _ in delegate.didResetLapTimer() }),
            (.MTStopwatchManagerDidClearAllLaps, { delegate, _ in delegate.didClearAllLaps() }),
            (.MTStopwatchManagerLapAdded, { delegate, stopwatch in delegate.didAddLap(stopwatch.laps.last?.doubleValue ?? 0) }),
        ]
        for (name, tell) in events {
            nonisolated(unsafe) let tell = tell
            box.tokens.append(NotificationCenter.default.addObserver(forName: name, object: manager, queue: nil) { [weak self] note in
                guard let self, !isTelling, let changed = note.userInfo?[MTStopwatchManagerStopwatchKey] as? MTStopwatch, changed.identifier == watch.identifier else { return }
                updateStopwatch(changed)
                if let delegate { tell(delegate, changed) }
            })
        }
    }

    var stopwatch: MTStopwatch {
        @objc(getStopwatch) get {
            box.timer.fill(watch)
            return watch
        }
    }
    @objc(updateStopwatch:)
    func updateStopwatch(_ stopwatch: MTStopwatch) {
        watch = stopwatch.mutableCopy() as! MTStopwatch
        box.timer = LapTimer(stopwatch)
        if box.timer.phase != .running { invalidateDisplayLink() }
    }

    /// Changes the timer, and tells the manager if that did something.
    @nonobjc private final func change(_ change: (inout LapTimer, Date) -> Bool, _ tell: (MTStopwatchManager) -> (MTStopwatch, Any?) -> NAFuture) {
        guard change(&box.timer, dateProvider.date()) else { return }
        if box.timer.phase != .running { invalidateDisplayLink() }
        isTelling = true
        if let manager { _ = tell(manager)(stopwatch, self) }
        isTelling = false
    }
    func startLapTimer() { change({ $0.begin(now: $1) }, { $0.didStartLapTimer(for:sender:) }) }
    func pauseLapTimer() { change({ $0.pause(now: $1) }, { $0.didPauseLapTimer(for:sender:) }) }
    func resumeLapTimer() { change({ $0.resume(now: $1) }, { $0.didResumeLapTimer(for:sender:) }) }
    func lapLapTimer() { change({ $0.nextLap(now: $1) }, { $0.didLapLapTimer(for:sender:) }) }
    func resetLapTimer() {
        guard box.timer.reset() else { return }
        // The manager hears of both, after the delegate. Observed on macOS 27.0.
        updateTime()
        change({ _, _ in true }, { $0.didClearAllLaps(for:sender:) })
        change({ _, _ in true }, { $0.didResetLapTimer(for:sender:) })
    }
    @objc(addLap:)
    func addLap(_ lap: TimeInterval) {
        change({ timer, _ in timer.add(lap); return true }, { manager in { manager.didAddLap(NSNumber(value: lap), for: $0, sender: $1) } })
    }
    func clearAllLaps() { change({ timer, _ in timer.clearLaps(); return true }, { $0.didClearAllLaps(for:sender:) }) }
    @objc(runningTotalForLap:)
    func runningTotal(forLap lap: Int) -> TimeInterval { box.timer.total(before: lap) }

    func updateTime() {
        let now = dateProvider.date(), timer = box.timer
        box.timer.show(now: now)
        let (lap, total) = (timer.lap(at: now), timer.total(at: now))
        delegate?.didUpdateCurrentInterval(lap, adjustedCurrentInterval: lap, totalInterval: total, adjustedTotalInterval: total,
                                           isStopwatchRunning: timer.phase == .running, isStopwatchStopped: timer.phase == .stopped)
    }
    func updateWithDisplayLink() {
        guard box.ticker == nil, box.timer.phase == .running else { return }
        let ticker = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] in
            guard let self else { return $0.invalidate() }
            updateTime()
        }
        RunLoop.main.add(ticker, forMode: .common)
        box.ticker = ticker
    }
    func invalidateDisplayLink() {
        box.ticker?.invalidate()
        box.ticker = nil
    }
}
