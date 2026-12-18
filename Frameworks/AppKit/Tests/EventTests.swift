import CoreGraphics
import AppKit
import Foundation

nonisolated(unsafe) var failures = 0
func check(_ condition: @autoclosure () -> Bool, _ message: String, line: Int = #line) {
    if !condition() { print("FAIL line \(line): \(message)"); failures += 1 }
}

// An event reports what a subclass says; the base class is a plain
// application-defined event with every detail zero.
final class KeyPress: NSEvent {
    override var type: NSEvent.EventType { .keyDown }
    override var modifierFlags: NSEvent.ModifierFlags { [.shift, .command] }
    override var characters: String? { "A" }
    override var charactersIgnoringModifiers: String? { "a" }
    override var keyCode: UInt16 { 0 }
    override var isARepeat: Bool { true }
    override var timestamp: TimeInterval { 7.5 }
}

func runEventTests() {
    let plain = NSEvent()
    check(plain.type == .applicationDefined && plain.timestamp == 0 && plain.windowNumber == 0, "a plain event is application-defined, at time zero")
    check(plain.modifierFlags.isEmpty && plain.characters == nil && !plain.isARepeat, "a plain event has no keys held and no text")
    check(plain.locationInWindow == NSPoint() && plain.deltaX == 0 && plain.scrollingDeltaY == 0, "a plain event has no position or movement")
    check(plain.phase.isEmpty && plain.momentumPhase.isEmpty && !plain.isDirectionInvertedFromDevice, "a plain event has no phase")

    let key = KeyPress()
    check(key.type == .keyDown && key.characters == "A" && key.charactersIgnoringModifiers == "a", "a subclass reports its own key")
    check(key.modifierFlags.contains(.shift) && key.modifierFlags.contains(.command) && !key.modifierFlags.contains(.option), "modifier flags combine")
    check(key.isARepeat && key.timestamp == 7.5, "a subclass reports repeat and time")

    // The ObjC runtime sees the property and its getter under the names the SDK has.
    check((key as NSObject).responds(to: Selector(("isARepeat"))), "isARepeat is the getter's selector")
    check((key as NSObject).value(forKey: "ARepeat") as? Bool == true, "the property is called ARepeat")
    check((plain as NSObject).responds(to: Selector(("isDirectionInvertedFromDevice"))), "isDirectionInvertedFromDevice is the getter's selector")

    // Values the platform fixed.
    check(NSEvent.EventType.leftMouseDown.rawValue == 1 && NSEvent.EventType.keyDown.rawValue == 10, "event types keep their values")
    check(NSEvent.EventType.rotate.rawValue == 18 && NSEvent.EventType.scrollWheel.rawValue == 22 && NSEvent.EventType.mouseCancelled.rawValue == 40, "with the gaps where kinds were retired")
    check(NSEvent.ModifierFlags.shift.rawValue == 1 << 17 && NSEvent.ModifierFlags.function.rawValue == 1 << 23, "modifier flags sit in the high half")
    check(NSEvent.ModifierFlags.deviceIndependentFlagsMask.rawValue == 0xffff0000, "the device independent mask covers the high half")
    check(NSEvent.EventTypeMask.keyDown.rawValue == 1 << 10 && NSEvent.EventTypeMask.any.rawValue == UInt64.max, "masks are a bit per type, or all")
    check(NSEvent.Phase.began.rawValue == 1 && NSEvent.Phase.mayBegin.rawValue == 32, "phases are bits")
}
