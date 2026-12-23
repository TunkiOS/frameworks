import Foundation
import IOKitPrivate

/// The power sources, which are the platform's battery if it has one.
enum PowerSources {
    private struct Listener { let events: EventSource, onlyKind: Bool, tell: () -> Void }
    private static let lock = NSLock()
    private static var current: Battery?, entry: RegistryEntry?, listeners: [Listener] = []

    static var battery: Battery? {
        Platform.start()
        return lock.withLock { current }
    }

    static func update(_ battery: Battery?) {
        let (old, listeners) = lock.withLock {
            defer { current = battery }
            // A program ends its interest by ending the source.
            self.listeners.removeAll { !CFRunLoopSourceIsValid($0.events.source) }
            return (current, self.listeners)
        }
        guard battery != old else { return }
        System.use { system in
            if let battery {
                if let entry { entry.properties = battery.properties } else {
                    let new = RegistryEntry(className: "AppleSmartBattery", name: "AppleSmartBattery", properties: battery.properties)
                    entry = new
                    system.add(new)
                }
            } else if let gone = entry {
                entry = nil
                system.remove(gone)
            }
        }
        let hasOtherKind = (battery?.isDischarging ?? false) != (old?.isDischarging ?? false)
        for listener in listeners where hasOtherKind || !listener.onlyKind { listener.events.post(listener.tell) }
    }

    /// A source that tells of changes, or only of those between a limited source and one that isn't.
    static func listen(onlyKind: Bool, _ tell: @escaping () -> Void) -> EventSource {
        Platform.start()
        let events = EventSource()
        lock.withLock { listeners.append(Listener(events: events, onlyKind: onlyKind, tell: tell)) }
        return events
    }
}

@_cdecl("IOPSCopyPowerSourcesInfo") @implementation
public func IOPSCopyPowerSourcesInfo() -> Unmanaged<CFTypeRef>! {
    owned((PowerSources.battery.map { [$0.description.object] } ?? []) as NSArray)
}

@_cdecl("IOPSCopyPowerSourcesList") @implementation
public func IOPSCopyPowerSourcesList(_ blob: CFTypeRef!) -> Unmanaged<CFArray>! { (blob as? NSArray).map { owned($0) } }

// QUIRK: a source is its own description, and so is whatever else is given for one. Observed on macOS 27.0; Tests/main.m pins it.
@_cdecl("IOPSGetPowerSourceDescription") @implementation
public func IOPSGetPowerSourceDescription(_ blob: CFTypeRef!, _ ps: CFTypeRef!) -> Unmanaged<CFDictionary>! { ps.map { borrowed($0) } }

private let mains = "AC Power" as NSString, battery = "Battery Power" as NSString

@_cdecl("IOPSGetProvidingPowerSourceType") @implementation
public func IOPSGetProvidingPowerSourceType(_ snapshot: CFTypeRef!) -> Unmanaged<CFString>! {
    let sources = (snapshot as? NSArray)?.compactMap { $0 as? NSDictionary } ?? []
    return borrowed(sources.contains { $0["Power Source State"] as? NSString == battery } ? battery : mains)
}

@_cdecl("IOPSGetBatteryWarningLevel") @implementation
public func IOPSGetBatteryWarningLevel() -> IOPSLowBatteryWarningLevel { IOPSLowBatteryWarningLevel(rawValue: .init(Battery.warning(for: PowerSources.battery))) }

@_cdecl("IOPSGetTimeRemainingEstimate") @implementation
public func IOPSGetTimeRemainingEstimate() -> CFTimeInterval { Battery.timeRemaining(for: PowerSources.battery) }

@_cdecl("IOPSNotificationCreateRunLoopSource") @implementation
public func IOPSNotificationCreateRunLoopSource(_ callback: IOPowerSourceCallbackType!, _ context: UnsafeMutableRawPointer!) -> Unmanaged<CFRunLoopSource>! {
    .passRetained(PowerSources.listen(onlyKind: false) { callback?(context) }.source)
}

@_cdecl("IOPSCreateLimitedPowerNotification") @implementation
public func IOPSCreateLimitedPowerNotification(_ callback: IOPowerSourceCallbackType!, _ context: UnsafeMutableRawPointer!) -> Unmanaged<CFRunLoopSource>! {
    .passRetained(PowerSources.listen(onlyKind: true) { callback?(context) }.source)
}

@_cdecl("IOPSCopyExternalPowerAdapterDetails") @implementation
public func IOPSCopyExternalPowerAdapterDetails() -> Unmanaged<CFDictionary>! { nil }
