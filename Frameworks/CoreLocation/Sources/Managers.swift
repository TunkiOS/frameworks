import CoreLocationPrivate
import Foundation

/// Runs work where a manager was made: on the main queue, or in another thread's run loop.
final class Delivery: @unchecked Sendable {
    private let loop: CFRunLoop?

    init() { loop = Thread.isMainThread ? nil : CFRunLoopGetCurrent() }

    func perform(_ work: @escaping () -> Void) {
        guard let loop else { return DispatchQueue.main.async(execute: work) }
        CFRunLoopPerformBlock(loop, CFRunLoopMode.commonModes.rawValue, work)
        CFRunLoopWakeUp(loop)
    }
}

/// The managers there are, which all hear about the program's regions.
enum Managers {
    private static let lock = NSLock()
    nonisolated(unsafe) private static let table = NSHashTable<CLLocationManager>.weakObjects()

    static func add(_ manager: CLLocationManager) { lock.withLock { table.add(manager) } }
    static var all: [CLLocationManager] { lock.withLock { table.allObjects } }
}

/// The program's regions, which its managers share.
final class SharedRegions: @unchecked Sendable {
    static let shared = SharedRegions()

    private let lock = NSLock()
    private var regions: [String: CLRegion] = [:]
    private var monitor: ConditionMonitor?

    private init() {
        monitor = ConditionMonitor(service: Shared.service, measure: Shared.distance) { [unowned self] in receive($0) }
    }

    var all: Set<CLRegion> { lock.withLock { Set(regions.values) } }

    private func region(_ identifier: String) -> CLRegion? { lock.withLock { regions[identifier] } }

    /// Monitors a region in place of the one that has its name, or gives the reason it can't be.
    func add(_ region: CLRegion) -> CLError.Code? {
        guard region.details.beacon == nil else { return .regionMonitoringFailure }
        guard Shared.service.authorization.isAllowed else { return .regionMonitoringDenied }
        let copy = region.copy() as! CLRegion, identifier = region.identifier
        let isFull = lock.withLock {
            guard regions[identifier] != nil || regions.count < ConditionMonitor.limit else { return true }
            regions[identifier] = copy
            return false
        }
        guard !isFull else { return .regionMonitoringFailure }
        monitor?.add(region.details.place, identifier: identifier)
        return nil
    }

    func remove(_ region: CLRegion) {
        lock.withLock { _ = regions.removeValue(forKey: region.identifier) }
        monitor?.remove(region.identifier)
    }

    func state(of region: CLRegion) -> CLRegionState {
        if let known = monitor?.containment(of: region.identifier) { return CLRegionState(rawValue: known.rawValue) ?? .unknown }
        guard region.details.beacon == nil, let fix = Shared.service.lastFix else { return .unknown }
        return region.details.contains(fix.coordinate) ? .inside : .outside
    }

    /// Tells every manager when the location goes in or out. Where it is at first is not a crossing.
    private func receive(_ event: MonitorEvent) {
        guard event.isCrossing, let region = region(event.identifier) else { return }
        let entered = event.containment == .inside
        for manager in Managers.all { manager.tell(region, entered: entered) }
    }
}
