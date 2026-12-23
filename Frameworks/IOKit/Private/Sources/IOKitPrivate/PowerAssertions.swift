/// What an assertion keeps the machine from.
public struct PowerInhibition: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let idleSleep = PowerInhibition(rawValue: 1), systemSleep = PowerInhibition(rawValue: 2), displaySleep = PowerInhibition(rawValue: 4)

    static let types: [String: PowerInhibition] = [
        "NoIdleSleepAssertion": .idleSleep, "PreventUserIdleSystemSleep": .idleSleep,
        "NoDisplaySleepAssertion": [.idleSleep, .displaySleep], "PreventUserIdleDisplaySleep": [.idleSleep, .displaySleep],
        "PreventSystemSleep": .systemSleep, "UserIsActive": [.idleSleep, .displaySleep], "NetworkClientActive": .idleSleep,
        // These have no effect on sleep that the platform could have.
        "PreventDiskIdle": [], "ExternalMedia": [], "BackgroundTask": [], "ApplePushServiceTask": [], "DisableLowPowerBatteryWarnings": [],
        "DisableInflow": [], "ChargeInhibit": [],
    ]
}

/// A program's wish that the machine stay awake in some way.
public struct PowerAssertion<Time: Sendable, Property>: Sendable where Property: Sendable {
    public enum Timeout: String, Sendable { case log = "TimeoutActionLog", turnOff = "TimeoutActionTurnOff", release = "TimeoutActionRelease" }

    public var type: String, name: String
    public var level: Int = 255
    public var start: Time
    public var details: String?, reason: String?, localizationPath: String?
    /// The seconds after which something happens, or zero.
    public var timeout = 0.0
    public var timeoutAction: Timeout?
    /// What else the program has set, for others to see.
    public var extras: [String: Property] = [:]
    public fileprivate(set) var count = 1

    public init(type: String, name: String, start: Time) { (self.type, self.name, self.start) = (type, name, start) }

    /// What the assertion keeps from happening now.
    public var inhibition: PowerInhibition { level == 0 ? [] : PowerInhibition.types[type] ?? [] }
}

/// The assertions of the program.
public struct PowerAssertions<Time: Sendable, Property: Sendable> {
    public typealias Assertion = PowerAssertion<Time, Property>
    private var assertions: [UInt32: Assertion] = [:]
    private var last: UInt32 = 0x8000
    public init() {}

    public static func isType(_ name: String) -> Bool { PowerInhibition.types[name] != nil }

    /// Adds an assertion and gives its number. Nil for a type there is none of.
    public mutating func add(_ assertion: Assertion) -> UInt32? {
        guard Self.isType(assertion.type) else { return nil }
        last += 1
        assertions[last] = assertion
        return last
    }

    public subscript(identifier: UInt32) -> Assertion? { assertions[identifier] }
    public var identifiers: [UInt32] { assertions.keys.sorted() }

    /// Changes an assertion, and says whether there is one.
    public mutating func change(_ identifier: UInt32, _ body: (inout Assertion) -> Void) -> Bool {
        guard var assertion = assertions[identifier] else { return false }
        body(&assertion)
        assertions[identifier] = assertion
        return true
    }

    public mutating func retain(_ identifier: UInt32) { assertions[identifier]?.count += 1 }

    /// Lets go of an assertion once. False if there is none.
    public mutating func release(_ identifier: UInt32) -> Bool {
        guard let assertion = assertions[identifier] else { return false }
        if assertion.count > 1 { assertions[identifier]!.count -= 1 } else { assertions[identifier] = nil }
        return true
    }

    /// Does what an assertion asks for when its time is over.
    public mutating func expire(_ identifier: UInt32) {
        switch assertions[identifier]?.timeoutAction {
        case .release: assertions[identifier] = nil
        case .turnOff: assertions[identifier]?.level = 0
        case .log, nil: break
        }
    }

    /// The highest level of each type there is.
    public var levels: [String: Int] {
        var levels = PowerInhibition.types.mapValues { _ in 0 }
        for assertion in assertions.values { levels[assertion.type] = max(levels[assertion.type] ?? 0, assertion.level) }
        return levels
    }
}
