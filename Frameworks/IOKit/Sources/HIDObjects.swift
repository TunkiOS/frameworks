import Foundation
import IOKitPrivate

// The references that the HID functions give out are Objective-C objects of the classes here, which Core Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and
/// functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum HIDType {
    static let device = makeType("IOHIDDevice"), element = makeType("IOHIDElement"), value = makeType("IOHIDValue")
    static let manager = makeType("IOHIDManager"), queue = makeType("IOHIDQueue"), transaction = makeType("IOHIDTransaction")
}

/// An object behind one of the references.
class HIDObject: NSObject {
    class var type: CFTypeID { fatalError("A class of its own names its type.") }
    @objc(_cfTypeID) final func coreFoundationType() -> CFTypeID { Self.type }
}

/// The object behind a reference.
func object<Object: HIDObject>(_ reference: AnyObject, as _: Object.Type = Object.self) -> Object { unsafeDowncast(reference, to: Object.self) }

/// Where a program wants to be called: on a run loop, or on a queue once it has said that it is ready.
final class Delivery {
    private var runLoops: [(loop: CFRunLoop, mode: CFString)] = [], queue: DispatchQueue?, isActive = false
    private var cancelled: (() -> Void)?
    /// The source that calls the program instead, once the program has asked for one.
    private(set) var events: EventSource?

    func makeEvents() -> EventSource {
        let events = events ?? EventSource()
        self.events = events
        return events
    }

    var isReady: Bool { events != nil || !runLoops.isEmpty || (queue != nil && isActive) }
    func schedule(_ loop: CFRunLoop, _ mode: CFString) { runLoops.append((loop, mode)) }
    func unschedule(_ loop: CFRunLoop, _ mode: CFString) { runLoops.removeAll { $0.loop === loop && CFEqual($0.mode, mode) } }
    func use(_ queue: DispatchQueue) { self.queue = queue }
    func onCancel(_ body: @escaping () -> Void) { cancelled = body }
    func activate() { isActive = true }
    func cancel() {
        isActive = false
        if let cancelled, let queue { queue.async(execute: cancelled) }
        cancelled = nil
    }

    /// Calls the program there. Nothing happens if it hasn't said where.
    func perform(_ body: @escaping () -> Void) {
        if let events { return events.post(body) }
        if let queue, isActive { return queue.async(execute: body) }
        guard let (loop, mode) = runLoops.first else { return }
        CFRunLoopPerformBlock(loop, mode, body)
        CFRunLoopWakeUp(loop)
    }
}

/// The gamepads the platform has, each with its entry in the registry.
enum Gamepads {
    private struct Pad {
        let port: Int, entry: RegistryEntry
        var state = GamepadState(), time = mach_absolute_time()
    }
    private static var pads: [UInt64: Pad] = [:]
    private struct Weak { weak var device: HIDDevice? }
    private static var devices: [Weak] = []

    static func add(_ identifier: UInt64) {
        System.use { system in
            guard pads[identifier] == nil else { return }
            let used = Set(pads.values.map(\.port)), port = (1...).first { !used.contains($0) }!
            let pad = Pad(port: port, entry: GamepadLayout.entry(port: port))
            pads[identifier] = pad
            system.add(pad.entry)
        }
    }

    static func remove(_ identifier: UInt64) {
        System.use { system in if let pad = pads.removeValue(forKey: identifier) { system.remove(pad.entry) } }
    }

    static func change(_ identifier: UInt64, to state: GamepadState) {
        System.use { _ in
            guard let pad = pads[identifier], pad.state != state else { return }
            pads[identifier]!.state = state
            pads[identifier]!.time = mach_absolute_time()
            devices.removeAll { $0.device == nil }
            for device in devices { if let device = device.device, device.entry === pad.entry { device.read(from: state, at: pads[identifier]!.time) } }
        }
    }

    /// Lets a device hear of changes from now on, and gives it what its controls are.
    static func connect(_ device: HIDDevice) {
        devices.append(Weak(device: device))
        if let pad = pads.values.first(where: { $0.entry === device.entry }) { device.read(from: pad.state, at: pad.time) }
    }
}
