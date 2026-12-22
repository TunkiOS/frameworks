import CoreLocationPrivate
import Foundation

@objc @implementation
extension __CLMonitorConfiguration {
    @nonobjc private final var monitorName = ""
    @nonobjc private final var eventQueue = DispatchQueue.main
    @nonobjc private final var handler: (__CLMonitor, __CLMonitoringEvent) -> Void = { _, _ in }

    var name: String { monitorName }
    var queue: DispatchQueue { eventQueue }
    var eventHandler: (__CLMonitor, __CLMonitoringEvent) -> Void { handler }

    @objc(configWithMonitorName:queue:eventHandler:)
    class func config(withMonitorName name: String, queue: DispatchQueue,
                      eventHandler: @escaping (__CLMonitor, __CLMonitoringEvent) -> Void) -> __CLMonitorConfiguration {
        let configuration = __CLMonitorConfiguration()
        (configuration.monitorName, configuration.eventQueue, configuration.handler) = (name, queue, eventHandler)
        return configuration
    }
}

/// Follows conditions while it is there. It keeps them in memory only, as its events say.
@objc @implementation
extension __CLMonitor {
    @nonobjc private final var configuration: __CLMonitorConfiguration?
    @nonobjc private final var records: MonitorRecords?

    public override init() { super.init() }

    /// QUIRK: a name with other characters than letters and digits stops the program with an
    /// NSInternalInconsistencyException, "Monitor name is not valid". Observed on macOS 27. The rule is pinned by
    /// `monitorNames`.
    @objc(requestMonitorWithConfiguration:completion:)
    class func __request(with config: __CLMonitorConfiguration, completion completionHandler: @escaping (__CLMonitor) -> Void) {
        guard MonitorName.isValid(config.name) else {
            NSException(name: .internalInconsistencyException, reason: "Monitor name is not valid").raise()
            return
        }
        let monitor = make(__CLMonitor.self)
        monitor.configuration = config
        monitor.records = MonitorRecords { [weak monitor] event in
            config.queue.async { if let monitor { config.eventHandler(monitor, event) } }
        }
        config.queue.async { completionHandler(monitor) }
    }

    var name: String { configuration?.name ?? "" }
    var monitoredIdentifiers: [String] { records?.identifiers ?? [] }

    @objc(addConditionForMonitoring:identifier:)
    func addCondition(forMonitoring condition: __CLCondition, identifier: String) {
        records?.add(condition, identifier: identifier, assuming: .unknown)
    }

    @objc(addConditionForMonitoring:identifier:assumedState:)
    func addCondition(forMonitoring condition: __CLCondition, identifier: String, assumedState state: __CLMonitoringState) {
        records?.add(condition, identifier: identifier, assuming: Containment(rawValue: Int(state.rawValue)) ?? .unknown)
    }

    @objc(removeConditionFromMonitoringWithIdentifier:)
    func removeConditionFromMonitoring(withIdentifier identifier: String) { records?.remove(identifier) }

    @objc(monitoringRecordForIdentifier:)
    func monitoringRecord(forIdentifier identifier: String) -> __CLMonitoringRecord? { records?.record(identifier) }
}

/// A monitor's conditions, and the last event of each.
private final class MonitorRecords: @unchecked Sendable {
    private var monitor: ConditionMonitor?
    private let lock = NSLock()
    private var records: [String: __CLMonitoringRecord] = [:]
    private let handler: (__CLMonitoringEvent) -> Void

    init(handler: @escaping (__CLMonitoringEvent) -> Void) {
        self.handler = handler
        monitor = ConditionMonitor(service: Shared.service, measure: Shared.distance) { [unowned self] in receive($0) }
    }

    var identifiers: [String] { monitor?.identifiers ?? [] }

    func record(_ identifier: String) -> __CLMonitoringRecord? { lock.withLock { records[identifier] } }

    func add(_ condition: __CLCondition, identifier: String, assuming assumed: Containment) {
        lock.withLock {
            records[identifier] = .make(condition, .make(MonitorEvent(identifier: identifier, containment: assumed, isCrossing: false, diagnostics: [])))
        }
        monitor?.add(condition.place, identifier: identifier, assuming: assumed)
    }

    func remove(_ identifier: String) {
        monitor?.remove(identifier)
        lock.withLock { _ = records.removeValue(forKey: identifier) }
    }

    private func receive(_ change: MonitorEvent) {
        let event = __CLMonitoringEvent.make(change)
        lock.withLock {
            if change.diagnostics.contains(.conditionLimitExceeded) {
                records[change.identifier] = nil
            } else if let condition = records[change.identifier]?.condition {
                records[change.identifier] = .make(condition, event)
            }
        }
        handler(event)
    }
}

/// What an event says.
private final class EventContents {
    let identifier: String
    let refinement: __CLCondition?
    let state: Int
    let date: Date
    let diagnostics: Diagnostics

    init(identifier: String = "", refinement: __CLCondition? = nil, state: Int = 0, date: Date = Date(), diagnostics: Diagnostics = []) {
        (self.identifier, self.refinement, self.state, self.date) = (identifier, refinement, state, date)
        self.diagnostics = diagnostics
    }
}

@objc @implementation
extension __CLMonitoringEvent {
    @nonobjc private final var contents = EventContents()

    public override init() { super.init() }

    @nonobjc fileprivate static func make(_ event: MonitorEvent) -> __CLMonitoringEvent {
        let object = CoreLocation.make(__CLMonitoringEvent.self)
        object.contents = EventContents(identifier: event.identifier, state: event.containment.rawValue, diagnostics: event.diagnostics)
        return object
    }

    var identifier: String { contents.identifier }
    var refinement: __CLCondition? { contents.refinement }
    var state: __CLMonitoringState { __CLMonitoringState(rawValue: UInt(contents.state))! }
    var date: Date { contents.date }

    var authorizationDenied: Bool { contents.diagnostics.contains(.authorizationDenied) }
    var authorizationDeniedGlobally: Bool { contents.diagnostics.contains(.authorizationDeniedGlobally) }
    var authorizationRestricted: Bool { contents.diagnostics.contains(.authorizationRestricted) }
    var authorizationRequestInProgress: Bool { contents.diagnostics.contains(.authorizationRequestInProgress) }
    var insufficientlyInUse: Bool { false }
    var accuracyLimited: Bool { false }
    var conditionUnsupported: Bool { contents.diagnostics.contains(.conditionUnsupported) }
    var conditionLimitExceeded: Bool { contents.diagnostics.contains(.conditionLimitExceeded) }
    /// Monitors keep nothing for the next time the program runs.
    var persistenceUnavailable: Bool { true }
    var serviceSessionRequired: Bool { false }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(contents.identifier as NSString, forKey: "identifier")
        coder.encode(contents.refinement, forKey: "refinement")
        coder.encode(contents.state, forKey: "state")
        coder.encode(contents.date as NSDate, forKey: "date")
        coder.encode(contents.diagnostics.rawValue, forKey: "diagnostics")
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        contents = EventContents(identifier: coder.decodeObject(of: NSString.self, forKey: "identifier") as String? ?? "",
                                 refinement: coder.decodeObject(of: __CLCondition.self, forKey: "refinement"),
                                 state: min(max(coder.decodeInteger(forKey: "state"), 0), 3),
                                 date: coder.decodeObject(of: NSDate.self, forKey: "date") as Date? ?? .distantPast,
                                 diagnostics: Diagnostics(rawValue: coder.decodeInteger(forKey: "diagnostics")))
    }
}

@objc @implementation
extension __CLMonitoringRecord {
    @nonobjc private final var monitored: __CLCondition?
    @nonobjc private final var event: __CLMonitoringEvent?

    public override init() { super.init() }

    @nonobjc fileprivate static func make(_ condition: __CLCondition, _ event: __CLMonitoringEvent) -> __CLMonitoringRecord {
        let record = CoreLocation.make(__CLMonitoringRecord.self)
        (record.monitored, record.event) = (condition, event)
        return record
    }

    var condition: __CLCondition { monitored ?? CoreLocation.make(__CLCondition.self) }
    var lastEvent: __CLMonitoringEvent { event ?? CoreLocation.make(__CLMonitoringEvent.self) }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(monitored, forKey: "condition")
        coder.encode(event, forKey: "lastEvent")
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        monitored = coder.decodeObject(of: __CLCondition.self, forKey: "condition")
        event = coder.decodeObject(of: __CLMonitoringEvent.self, forKey: "lastEvent")
    }
}
