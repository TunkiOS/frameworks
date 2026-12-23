import Foundation
import IOKitPrivate

// MARK: Assertions

/// An object that a program has set, which it is not to change afterwards.
struct Property: @unchecked Sendable { let object: AnyObject }
private typealias Assertion = PowerAssertion<Date, Property>

/// The program's assertions, and what the platform does for them.
private enum Assertions {
    private static let lock = NSLock()
    private static var table = PowerAssertions<Date, Property>()

    private static func inhibit(_ identifier: UInt32) {
        let assertion = lock.withLock { table[identifier] }
        Platform.inhibit(assertion?.inhibition ?? [], reason: assertion?.name ?? "", for: identifier)
    }

    static func add(_ assertion: Assertion) -> UInt32? {
        guard let identifier = lock.withLock({ table.add(assertion) }) else { return nil }
        inhibit(identifier)
        limit(identifier, to: assertion.timeout)
        return identifier
    }

    private static func limit(_ identifier: UInt32, to timeout: Double) {
        guard timeout > 0 else { return }
        DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
            lock.withLock { table.expire(identifier) }
            inhibit(identifier)
        }
    }

    static func change(_ identifier: UInt32, _ body: (inout Assertion) -> Void) -> Bool {
        guard lock.withLock({ table.change(identifier, body) }) else { return false }
        inhibit(identifier)
        return true
    }

    static func retain(_ identifier: UInt32) { lock.withLock { table.retain(identifier) } }

    static func release(_ identifier: UInt32) -> Bool {
        guard lock.withLock({ table.release(identifier) }) else { return false }
        inhibit(identifier)
        return true
    }

    static func properties(_ identifier: UInt32) -> NSDictionary? { lock.withLock { table[identifier] }.map { describe($0, identifier) } }
    static var all: [NSDictionary] { lock.withLock { table.identifiers.map { describe(table[$0]!, $0) } } }
    static var levels: [String: Int] { lock.withLock { table.levels } }

    private static func describe(_ assertion: Assertion, _ identifier: UInt32) -> NSDictionary {
        let properties = NSMutableDictionary(dictionary: [
            "AssertType": assertion.type, "AssertName": assertion.name, "AssertLevel": assertion.level, "AssertionId": identifier,
            "AssertPID": getpid(), "AssertStartWhen": assertion.start, "Process Name": ProcessInfo.processInfo.processName,
            "GlobalUniqueID": UInt64(getpid()) << 32 | UInt64(identifier),
        ])
        properties["Details"] = assertion.details
        properties["HumanReadableReason"] = assertion.reason
        properties["BundlePath"] = assertion.localizationPath
        if assertion.timeout > 0 {
            properties["TimeoutSeconds"] = assertion.timeout
            properties["AssertTimeoutTimeLeft"] = max(0, Int((assertion.timeout + assertion.start.timeIntervalSinceNow).rounded(.up)))
            properties["AssertTimeoutUpdateTime"] = Date()
        }
        properties["TimeoutAction"] = assertion.timeoutAction?.rawValue
        for (key, value) in assertion.extras { properties[key] = value.object }
        return properties
    }
}

extension Assertion {
    /// Takes a property that a program gives. False for one of the wrong type.
    fileprivate mutating func set(_ key: String, _ value: AnyObject) -> Bool {
        func put(_ path: WritableKeyPath<Assertion, String?>) -> Bool {
            guard let text = value as? String else { return false }
            self[keyPath: path] = text
            return true
        }
        switch key {
        case "AssertLevel":
            guard let number = value as? Int else { return false }
            level = number
        case "AssertName":
            guard let text = value as? String else { return false }
            name = text
        case "TimeoutSeconds":
            guard let number = value as? Double else { return false }
            timeout = number
        case "TimeoutAction": timeoutAction = (value as? String).flatMap(Timeout.init)
        case "Details": return put(\.details)
        case "HumanReadableReason": return put(\.reason)
        case "BundlePath": return put(\.localizationPath)
        case "AssertType": break
        default: extras[key] = Property(object: value)
        }
        return true
    }
}

/// Makes an assertion and hands its number out.
private func create(_ type: CFString?, _ name: CFString?, _ out: UnsafeMutablePointer<IOPMAssertionID>?, _ prepare: (inout Assertion) -> Void) -> IOReturn {
    guard let type = type as String?, let name = name as String?, let out else { return badArgument }
    var assertion = Assertion(type: type, name: name, start: Date())
    prepare(&assertion)
    guard let identifier = Assertions.add(assertion) else {
        out.pointee = 0
        return badArgument
    }
    out.pointee = identifier
    return kernSuccess
}

@_cdecl("IOPMAssertionCreateWithName") @implementation
public func IOPMAssertionCreateWithName(_ AssertionType: CFString!, _ AssertionLevel: IOPMAssertionLevel, _ AssertionName: CFString!,
                                        _ AssertionID: UnsafeMutablePointer<IOPMAssertionID>!) -> IOReturn {
    create(AssertionType, AssertionName, AssertionID) { $0.level = Int(AssertionLevel) }
}

@_cdecl("IOPMAssertionCreate")
public func createNameless(_ type: CFString?, _ level: IOPMAssertionLevel, _ identifier: UnsafeMutablePointer<IOPMAssertionID>?) -> IOReturn {
    create(type, "Nameless (via IOPMAssertionCreate)" as NSString, identifier) { $0.level = Int(level) }
}

@_cdecl("IOPMAssertionCreateWithDescription") @implementation
public func IOPMAssertionCreateWithDescription(_ AssertionType: CFString!, _ Name: CFString!, _ Details: CFString!, _ HumanReadableReason: CFString!,
                                               _ LocalizationBundlePath: CFString!, _ Timeout: CFTimeInterval, _ TimeoutAction: CFString!,
                                               _ AssertionID: UnsafeMutablePointer<IOPMAssertionID>!) -> IOReturn {
    create(AssertionType, Name, AssertionID) { assertion in
        assertion.details = Details as String?
        assertion.reason = HumanReadableReason as String?
        assertion.localizationPath = LocalizationBundlePath as String?
        assertion.timeout = Timeout
        assertion.timeoutAction = (TimeoutAction as String?).flatMap(Assertion.Timeout.init)
    }
}

@_cdecl("IOPMAssertionCreateWithProperties") @implementation
public func IOPMAssertionCreateWithProperties(_ AssertionProperties: CFDictionary!, _ AssertionID: UnsafeMutablePointer<IOPMAssertionID>!) -> IOReturn {
    let properties = AssertionProperties as NSDictionary? ?? [:]
    return create(properties["AssertType"] as? NSString, properties["AssertName"] as? NSString, AssertionID) { assertion in
        for (key, value) in properties { if let key = key as? String { _ = assertion.set(key, value as AnyObject) } }
    }
}

@_cdecl("IOPMAssertionDeclareUserActivity") @implementation
public func IOPMAssertionDeclareUserActivity(_ AssertionName: CFString!, _ userType: IOPMUserActiveType, _ AssertionID: UnsafeMutablePointer<IOPMAssertionID>!) -> IOReturn {
    declare("UserIsActive", AssertionName, for: 120, AssertionID)
}

@_cdecl("IOPMDeclareNetworkClientActivity") @implementation
public func IOPMDeclareNetworkClientActivity(_ AssertionName: CFString!, _ AssertionID: UnsafeMutablePointer<IOPMAssertionID>!) -> IOReturn {
    declare("NetworkClientActive", AssertionName, for: 60, AssertionID)
}

/// Makes an assertion that ends by itself, in place of the one the program had, if it gives one.
private func declare(_ type: String, _ name: CFString?, for seconds: Double, _ identifier: UnsafeMutablePointer<IOPMAssertionID>?) -> IOReturn {
    guard name != nil, let identifier else { return badArgument }
    if identifier.pointee != 0 { _ = Assertions.release(identifier.pointee) }
    return create(type as NSString, name, identifier) { ($0.timeout, $0.timeoutAction) = (seconds, .release) }
}

@_cdecl("IOPMAssertionRetain") @implementation
public func IOPMAssertionRetain(_ theAssertion: IOPMAssertionID) { Assertions.retain(theAssertion) }

@_cdecl("IOPMAssertionRelease") @implementation
public func IOPMAssertionRelease(_ AssertionID: IOPMAssertionID) -> IOReturn { Assertions.release(AssertionID) ? kernSuccess : badArgument }

@_cdecl("IOPMAssertionCopyProperties") @implementation
public func IOPMAssertionCopyProperties(_ theAssertion: IOPMAssertionID) -> Unmanaged<CFDictionary>! { Assertions.properties(theAssertion).map { owned($0) } }

@_cdecl("IOPMAssertionSetProperty") @implementation
public func IOPMAssertionSetProperty(_ theAssertion: IOPMAssertionID, _ theProperty: CFString!, _ theValue: CFTypeRef!) -> IOReturn {
    guard let key = theProperty as String?, let theValue else { return badArgument }
    var isTaken = false
    return Assertions.change(theAssertion) { isTaken = $0.set(key, theValue) } && isTaken ? kernSuccess : badArgument
}

@_cdecl("IOPMCopyAssertionsByProcess") @implementation
public func IOPMCopyAssertionsByProcess(_ AssertionsByPID: UnsafeMutablePointer<Unmanaged<CFDictionary>?>!) -> IOReturn {
    guard let AssertionsByPID else { return badArgument }
    // Those of other programs aren't known.
    let all = Assertions.all
    AssertionsByPID.pointee = owned((all.isEmpty ? [:] : [getpid() as NSNumber: all as NSArray]) as NSDictionary)
    return kernSuccess
}

@_cdecl("IOPMCopyAssertionsStatus") @implementation
public func IOPMCopyAssertionsStatus(_ AssertionsStatus: UnsafeMutablePointer<Unmanaged<CFDictionary>?>!) -> IOReturn {
    guard let AssertionsStatus else { return badArgument }
    AssertionsStatus.pointee = owned(Assertions.levels.mapValues { $0 > 0 ? 1 : 0 } as NSDictionary)
    return kernSuccess
}

// MARK: The machine's sleep

/// Those who are told when the machine sleeps.
private enum SleepListeners {
    static let lock = NSLock()
    static var all: [UInt32: InterestNotification] = [:]
    private static var change = 0

    static func tell(_ isSleeping: Bool) {
        let listeners = lock.withLock {
            change += 1
            return Array(all.values)
        }
        for listener in listeners {
            if isSleeping { listener.send(0xE000_0280, argument: change) } else {
                listener.send(0xE000_0320)
                listener.send(0xE000_0300)
            }
        }
    }
}

@_cdecl("IOPMFindPowerManagement") @implementation
public func IOPMFindPowerManagement(_ master_device_port: mach_port_t) -> io_connect_t {
    System.use { system in
        system.registry.services(matching: ["IOProviderClass": .string("IOPMrootDomain")]).first.map { system.name(Connection(to: $0)) } ?? 0
    }
}

@_cdecl("IORegisterForSystemPower") @implementation
public func IORegisterForSystemPower(_ refcon: UnsafeMutableRawPointer!, _ thePortRef: UnsafeMutablePointer<IONotificationPortRef?>!, _ callback: IOServiceInterestCallback!,
                                     _ notifier: UnsafeMutablePointer<io_object_t>!) -> io_connect_t {
    guard let thePortRef, let callback, let notifier else { return 0 }
    let connect = IOPMFindPowerManagement(0)
    guard let service = System.use({ ($0.names.object(connect) as? Connection)?.service }) else { return 0 }
    let port = NotificationPort()
    let listener = InterestNotification(service: service, events: port.events) { callback(refcon, $0, $1, UnsafeMutableRawPointer(bitPattern: $2)) }
    thePortRef.pointee = port.reference
    notifier.pointee = System.use { $0.name(listener) }
    SleepListeners.lock.withLock { SleepListeners.all[notifier.pointee] = listener }
    Platform.followSleep(SleepListeners.tell)
    return connect
}

@_cdecl("IODeregisterForSystemPower") @implementation
public func IODeregisterForSystemPower(_ notifier: UnsafeMutablePointer<io_object_t>!) -> IOReturn {
    guard let notifier else { return badArgument }
    SleepListeners.lock.withLock { SleepListeners.all[notifier.pointee] = nil }
    IOObjectRelease(notifier.pointee)
    notifier.pointee = 0
    return kernSuccess
}

@_cdecl("IORegisterApp")
public func registerApp(_ refcon: UnsafeMutableRawPointer?, _ theDriver: io_service_t, _ thePortRef: UnsafeMutablePointer<IONotificationPortRef?>?,
                        _ callback: IOServiceInterestCallback?, _ notifier: UnsafeMutablePointer<io_object_t>?) -> io_connect_t {
    // No driver here changes its power.
    0
}

@_cdecl("IODeregisterApp") @implementation
public func IODeregisterApp(_ notifier: UnsafeMutablePointer<io_object_t>!) -> IOReturn { IODeregisterForSystemPower(notifier) }

/// Does something for a program that is connected to power management.
private func managePower(_ connect: io_connect_t, _ body: () -> IOReturn) -> IOReturn { withConnection(connect, or: generalError) { _, _ in body() } }

// The platform doesn't wait for programs before it sleeps, so there is nothing to allow or to cancel.
@_cdecl("IOAllowPowerChange") @implementation
public func IOAllowPowerChange(_ kernelPort: io_connect_t, _ notificationID: Int) -> IOReturn { managePower(kernelPort) { kernSuccess } }

@_cdecl("IOCancelPowerChange") @implementation
public func IOCancelPowerChange(_ kernelPort: io_connect_t, _ notificationID: Int) -> IOReturn { managePower(kernelPort) { kernSuccess } }

@_cdecl("IOPMSetAggressiveness") @implementation
public func IOPMSetAggressiveness(_ fb: io_connect_t, _ type: UInt, _ aggressiveness: UInt) -> IOReturn { managePower(fb) { notPrivileged } }

@_cdecl("IOPMGetAggressiveness") @implementation
public func IOPMGetAggressiveness(_ fb: io_connect_t, _ type: UInt, _ aggressiveness: UnsafeMutablePointer<UInt>!) -> IOReturn {
    managePower(fb) {
        // Zero is never, for the times until something sleeps.
        aggressiveness.pointee = 0
        return kernSuccess
    }
}

@_cdecl("IOPMSleepEnabled") @implementation
public func IOPMSleepEnabled() -> boolean_t { 0 }

@_cdecl("IOPMSleepSystem") @implementation
public func IOPMSleepSystem(_ fb: io_connect_t) -> IOReturn { managePower(fb) { unsupported } }

@_cdecl("IOPMCopyBatteryInfo") @implementation
public func IOPMCopyBatteryInfo(_ masterPort: mach_port_t, _ info: UnsafeMutablePointer<Unmanaged<CFArray>?>!) -> IOReturn { unsupported }

@_cdecl("IOPMSchedulePowerEvent") @implementation
public func IOPMSchedulePowerEvent(_ time_to_wake: CFDate!, _ my_id: CFString!, _ type: CFString!) -> IOReturn { notPrivileged }

@_cdecl("IOPMCancelScheduledPowerEvent") @implementation
public func IOPMCancelScheduledPowerEvent(_ time_to_wake: CFDate!, _ my_id: CFString!, _ type: CFString!) -> IOReturn { notPrivileged }

@_cdecl("IOPMCopyScheduledPowerEvents") @implementation
public func IOPMCopyScheduledPowerEvents() -> Unmanaged<CFArray>! { owned(NSArray()) }

@_cdecl("IOPMCopyCPUPowerStatus") @implementation
public func IOPMCopyCPUPowerStatus(_ cpuPowerStatus: UnsafeMutablePointer<Unmanaged<CFDictionary>?>!) -> IOReturn {
    guard let cpuPowerStatus else { return badArgument }
    cpuPowerStatus.pointee = nil
    return notFound
}

@_cdecl("IOPMGetThermalWarningLevel") @implementation
public func IOPMGetThermalWarningLevel(_ thermalLevel: UnsafeMutablePointer<UInt32>!) -> IOReturn { thermalLevel == nil ? badArgument : notFound }

/// A good time for work, as far as the battery goes: 1 for bad, 2 for fair and 3 for good.
private var loadAdvisory: Int32 { PowerSources.battery?.isDischarging == true ? 1 : 2 }

@_cdecl("IOGetSystemLoadAdvisory") @implementation
public func IOGetSystemLoadAdvisory() -> IOSystemLoadAdvisoryLevel { loadAdvisory }

@_cdecl("IOCopySystemLoadAdvisoryDetailed") @implementation
public func IOCopySystemLoadAdvisoryDetailed() -> Unmanaged<CFDictionary>! {
    let level = loadAdvisory
    return owned(["BatteryLevel": level, "CombinedLevel": level, "ThermalLevel": 3, "UserLevel": 2] as NSDictionary)
}
