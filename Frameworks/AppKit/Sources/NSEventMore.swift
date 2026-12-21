#if os(macOS)
import Foundation
import CoreGraphics
import AppKitPrivate

/// What the application learns from the events it sends, and the monitors and periodic events of NSEvent.
enum EventTracking {
    nonisolated(unsafe) static var mouseLocation = NSPoint.zero
    nonisolated(unsafe) static var modifierFlags: NSEvent.ModifierFlags = []
    nonisolated(unsafe) static var pressedButtons: UInt = 0
    nonisolated(unsafe) static var localMonitors: [EventMonitor] = []
    nonisolated(unsafe) static var periodicTimer: Timer?
    nonisolated(unsafe) static var coalescing = true

    /// Notes what the event says about the pointer, the buttons and the keys.
    static func note(_ event: NSEvent) {
        let type = event.type
        switch type {
        case .leftMouseDown, .leftMouseUp, .leftMouseDragged, .rightMouseDown, .rightMouseUp, .rightMouseDragged,
             .otherMouseDown, .otherMouseUp, .otherMouseDragged, .mouseMoved:
            let point = event.locationInWindow
            mouseLocation = event.window?.convertPoint(toScreen: point) ?? point
            modifierFlags = event.modifierFlags
        case .keyDown, .keyUp, .flagsChanged:
            modifierFlags = event.modifierFlags
        default: break
        }
        let button: Int
        switch type {
        case .leftMouseDown, .leftMouseUp: button = 0
        case .rightMouseDown, .rightMouseUp: button = 1
        case .otherMouseDown, .otherMouseUp: button = max(2, event.buttonNumber)
        default: return
        }
        guard button < UInt.bitWidth else { return }
        let bit = UInt(1) << UInt(button)
        switch type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown: pressedButtons |= bit
        default: pressedButtons &= ~bit
        }
    }

    /// The event the local monitors leave, or nil when one drops it.
    static func filter(_ event: NSEvent) -> NSEvent? {
        var current = event
        for monitor in localMonitors where monitor.mask.rawValue & (UInt64(1) << UInt64(current.type.rawValue)) != 0 {
            guard let next = monitor.handler(current) else { return nil }
            current = next
        }
        return current
    }
}

/// A monitor: the kinds of event it wants and what it does with them.
final class EventMonitor: NSObject {
    let mask: NSEvent.EventTypeMask
    let handler: (NSEvent) -> NSEvent?

    init(mask: NSEvent.EventTypeMask, handler: @escaping (NSEvent) -> NSEvent?) {
        self.mask = mask
        self.handler = handler
    }
}

/// Posts a periodic event each time it fires.
private final class PeriodicPoster: NSObject {
    @objc func fire(_ timer: Timer) {
        guard let event = NSEvent.otherEvent(with: .periodic, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                             windowNumber: 0, context: nil, subtype: 0, data1: 0, data2: 0) else { return }
        NSApplication.shared.postEvent(event, atStart: false)
    }
}

@objc(NSEventMore) @implementation
extension NSEvent {
    @objc var context: NSGraphicsContext? { nil }

    /// The key's text by the U.S. layout with shift, option, control and caps lock as given; command leaves the plain text.
    @objc(charactersByApplyingModifiers:) func characters(byApplyingModifiers modifiers: NSEvent.ModifierFlags) -> String? {
        guard type == .keyDown || type == .keyUp else { return nil }
        var layout: KeyboardLayout.Modifiers = []
        if modifiers.contains(.shift) { layout.insert(.shift) }
        if modifiers.contains(.option) { layout.insert(.option) }
        if modifiers.contains(.control) { layout.insert(.control) }
        if modifiers.contains(.capsLock) { layout.insert(.capsLock) }
        if let typed = KeyboardLayout.characters(keyCode: keyCode, modifiers: layout) { return typed }
        let plain = charactersIgnoringModifiers ?? ""
        return modifiers.contains(.shift) ? plain.uppercased() : plain
    }

    @objc var trackingNumber: Int { 0 }
    @objc var userData: UnsafeMutableRawPointer? { nil }
    @objc(CGEvent) var cgEvent: CGEvent? { nil }

    @objc(mouseCoalescingEnabled) class var isMouseCoalescingEnabled: Bool {
        @objc(isMouseCoalescingEnabled) get { EventTracking.coalescing }
        set { EventTracking.coalescing = newValue }
    }

    @objc var deviceID: UInt { 0 }
    @objc func allTouches() -> Set<NSTouch> { [] }

    @objc(swipeTrackingFromScrollEventsEnabled) class var isSwipeTrackingFromScrollEventsEnabled: Bool {
        @objc(isSwipeTrackingFromScrollEventsEnabled) get { true }
    }

    @objc(startPeriodicEventsAfterDelay:withPeriod:) class func startPeriodicEvents(afterDelay delay: TimeInterval, withPeriod period: TimeInterval) {
        EventTracking.periodicTimer?.invalidate()
        let poster = PeriodicPoster()
        let timer = Timer(fireAt: Date(timeIntervalSinceNow: delay), interval: max(period, 0.001), target: poster,
                          selector: #selector(PeriodicPoster.fire(_:)), userInfo: nil, repeats: true)
        RunLoop.current.add(timer, forMode: .common)
        RunLoop.current.add(timer, forMode: RunLoop.Mode("NSEventTrackingRunLoopMode"))
        EventTracking.periodicTimer = timer
    }

    @objc class func stopPeriodicEvents() {
        EventTracking.periodicTimer?.invalidate()
        EventTracking.periodicTimer = nil
    }

    @objc class var mouseLocation: NSPoint { EventTracking.mouseLocation }
    @objc class var modifierFlags: NSEvent.ModifierFlags { EventTracking.modifierFlags }
    @objc class var pressedMouseButtons: UInt { EventTracking.pressedButtons }
    @objc class var doubleClickInterval: TimeInterval { 0.5 }
    @objc class var keyRepeatDelay: TimeInterval { 0.5 }
    @objc class var keyRepeatInterval: TimeInterval { 1.0 / 12 }

    @objc(addGlobalMonitorForEventsMatchingMask:handler:)
    class func addGlobalMonitorForEvents(matching mask: NSEvent.EventTypeMask, handler block: @escaping (NSEvent) -> Void) -> Any? {
        EventMonitor(mask: mask) { block($0); return $0 }
    }

    @objc(addLocalMonitorForEventsMatchingMask:handler:)
    class func addLocalMonitorForEvents(matching mask: NSEvent.EventTypeMask, handler block: @escaping (NSEvent) -> NSEvent?) -> Any? {
        let monitor = EventMonitor(mask: mask, handler: block)
        EventTracking.localMonitors.append(monitor)
        return monitor
    }

    @objc(removeMonitor:) class func removeMonitor(_ eventMonitor: Any) {
        EventTracking.localMonitors.removeAll { $0 === eventMonitor as AnyObject }
    }
}

/// The event for eventWithCGEvent:, which Swift imports as an initializer and so cannot implement.
/// QUIRK: the place is flipped against the main screen's height, as Core Graphics counts from the top; observed on macOS 27.0.1, pinned by EventMoreTests.
/// The event comes back retained, for the caller to take over.
@_cdecl("_AppKitEventWithCGEvent")
func _AppKitEventWithCGEvent(_ cgEvent: CGEvent) -> UnsafeMutableRawPointer? {
    eventFromCGEvent(cgEvent).map { Unmanaged.passRetained($0).toOpaque() }
}

private func eventFromCGEvent(_ cgEvent: CGEvent) -> NSEvent? {
    guard let kind = NSEvent.EventType(rawValue: UInt(cgEvent.type.rawValue)) else { return nil }
    let height = NSScreen.main?.frame.height ?? 0
    let place = cgEvent.location
    let location = NSPoint(x: place.x, y: height - place.y)
    let flags = NSEvent.ModifierFlags(rawValue: UInt(cgEvent.flags.rawValue))
    let time = TimeInterval(cgEvent.timestamp) / 1_000_000_000
    switch kind {
    case .keyDown, .keyUp, .flagsChanged:
        var length = 0
        var units = [UniChar](repeating: 0, count: 8)
        cgEvent.keyboardGetUnicodeString(maxStringLength: units.count, actualStringLength: &length, unicodeString: &units)
        let text = String(utf16CodeUnits: units, count: length)
        let code = UInt16(truncatingIfNeeded: cgEvent.getIntegerValueField(.keyboardEventKeycode))
        let repeated = cgEvent.getIntegerValueField(.keyboardEventAutorepeat) != 0
        return NSEvent.keyEvent(with: kind, location: location, modifierFlags: flags, timestamp: time, windowNumber: 0, context: nil,
                        characters: text, charactersIgnoringModifiers: text, isARepeat: repeated, keyCode: code)
    case .leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp, .otherMouseDown, .otherMouseUp,
         .leftMouseDragged, .rightMouseDragged, .otherMouseDragged, .mouseMoved:
        let clicks = Int(cgEvent.getIntegerValueField(.mouseEventClickState))
        let number = Int(cgEvent.getIntegerValueField(.mouseEventNumber))
        let pressure = Float(cgEvent.getDoubleValueField(.mouseEventPressure))
        return NSEvent.mouseEvent(with: kind, location: location, modifierFlags: flags, timestamp: time, windowNumber: 0, context: nil,
                          eventNumber: number, clickCount: clicks, pressure: pressure)
    default:
        return NSEvent.otherEvent(with: kind == .appKitDefined || kind == .systemDefined || kind == .periodic ? kind : .applicationDefined,
                          location: location, modifierFlags: flags, timestamp: time, windowNumber: 0, context: nil, subtype: 0, data1: 0, data2: 0)
    }
}
#endif
