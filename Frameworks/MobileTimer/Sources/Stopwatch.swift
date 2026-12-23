import Foundation
import NetAppsUtilities

@objc @implementation
extension MTStopwatch {
    var identifier: String
    var title: String?
    var state = MTStopwatchState.stopped
    private final var start: NSDate?
    var startDate: Date? { get { start as Date? } set { start = newValue as NSDate? } }
    var offset: TimeInterval = 0
    var currentInterval: TimeInterval = 0
    var previousLapsTotalInterval: TimeInterval = 0
    var laps: [NSNumber] = []

    @objc(initWithId:)
    init(id identifier: String) {
        self.identifier = identifier
        super.init()
    }
    public override convenience init() { self.init(id: UUID().uuidString) }

    @objc(descriptionForState:)
    class func description(for state: MTStopwatchState) -> String {
        switch state {
        case .stopped: "Stopped"
        case .paused: "Paused"
        case .running: "Running"
        @unknown default: "Invalid State"
        }
    }

    @nonobjc private final func fill(_ copy: MTStopwatch) -> MTStopwatch {
        (copy.title, copy.state, copy.startDate, copy.offset) = (title, state, startDate, offset)
        (copy.currentInterval, copy.previousLapsTotalInterval, copy.laps) = (currentInterval, previousLapsTotalInterval, laps)
        return copy
    }
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { fill(MTStopwatch(id: identifier)) }
    @objc(mutableCopyWithZone:)
    func mutableCopy(with zone: NSZone? = nil) -> Any { fill(MTMutableStopwatch(id: identifier)) }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? MTStopwatch else { return false }
        return identifier == other.identifier && title == other.title && state == other.state && startDate == other.startDate && offset == other.offset
            && currentInterval == other.currentInterval && previousLapsTotalInterval == other.previousLapsTotalInterval && laps == other.laps
    }
    public override var hash: Int { identifier.hashValue }
    public override var description: String {
        "<\(type(of: self)): \(MTStopwatch.description(for: state)), \(laps.count) laps in \(previousLapsTotalInterval) s, \(identifier)>"
    }
}

@objc @implementation
extension MTMutableStopwatch {}

private final class Stopwatches: @unchecked Sendable {
    static let shared = Stopwatches()
    private let lock = NSLock()
    private var stopwatches: [MTStopwatch] = []
    private let managers = NSHashTable<MTStopwatchManager>.weakObjects()

    func add(_ manager: MTStopwatchManager) { lock.withLock { managers.add(manager) } }
    /// Copies, so that nobody changes these.
    var all: [MTStopwatch] {
        lock.withLock {
            if stopwatches.isEmpty { stopwatches = [MTStopwatch()] }
            return stopwatches.map { $0.copy() as! MTStopwatch }
        }
    }
    func put(_ stopwatch: MTStopwatch?, for identifier: String) {
        lock.withLock {
            let index = stopwatches.firstIndex { $0.identifier == identifier }
            switch (index, stopwatch) {
            case (let index?, let stopwatch?): stopwatches[index] = stopwatch
            case (let index?, nil): stopwatches.remove(at: index)
            case (nil, let stopwatch?): stopwatches.append(stopwatch)
            case (nil, nil): break
            }
        }
    }
    func post(_ name: Notification.Name, _ stopwatch: MTStopwatch) {
        for manager in lock.withLock({ managers.allObjects }) {
            NotificationCenter.default.post(name: name, object: manager, userInfo: [MTStopwatchManagerStopwatchKey: stopwatch])
        }
    }
}

@objc @implementation
extension MTStopwatchManager {
    public override init() {
        super.init()
        Stopwatches.shared.add(self)
    }

    @nonobjc private final func save(_ stopwatch: MTStopwatch, _ name: Notification.Name) -> NAFuture {
        let copy = stopwatch.copy() as! MTStopwatch
        Stopwatches.shared.put(copy, for: copy.identifier)
        Stopwatches.shared.post(name, copy)
        return .future(withResult: copy)
    }

    func getStopwatches() -> NAFuture { .future(withResult: Stopwatches.shared.all) }
    @objc(createStopwatch:)
    func createStopwatch(_ stopwatch: MTStopwatch) -> NAFuture { save(stopwatch, .MTStopwatchManagerStopwatchCreated) }
    @objc(updateStopwatch:)
    func update(_ stopwatch: MTStopwatch) -> NAFuture { save(stopwatch, .MTStopwatchManagerStopwatchUpdated) }
    @objc(removeStopwatch:)
    func remove(_ stopwatch: MTStopwatch) -> NAFuture {
        Stopwatches.shared.put(nil, for: stopwatch.identifier)
        Stopwatches.shared.post(.MTStopwatchManagerStopwatchDeleted, stopwatch)
        return .future(withResult: stopwatch)
    }

    @objc(didStartLapTimerForStopwatch:sender:)
    func didStartLapTimer(for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerDidStartLapTimer) }
    @objc(didPauseLapTimerForStopwatch:sender:)
    func didPauseLapTimer(for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerDidPauseLapTimer) }
    @objc(didResumeLapTimerForStopwatch:sender:)
    func didResumeLapTimer(for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerDidResumeLapTimer) }
    @objc(didLapLapTimerForStopwatch:sender:)
    func didLapLapTimer(for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerDidLapLapTimer) }
    @objc(didResetLapTimerForStopwatch:sender:)
    func didResetLapTimer(for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerDidResetLapTimer) }
    @objc(didClearAllLapsForStopwatch:sender:)
    func didClearAllLaps(for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerDidClearAllLaps) }
    @objc(didAddLap:forStopwatch:sender:)
    func didAddLap(_ lap: NSNumber, for stopwatch: MTStopwatch, sender: Any?) -> NAFuture { save(stopwatch, .MTStopwatchManagerLapAdded) }
}
