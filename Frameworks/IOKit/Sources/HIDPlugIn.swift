import Foundation
import IOKitPrivate

// The older way to an input device: interfaces that a program asks a service for, each a table of functions. What a program has is a
// pointer to a pointer to the table, and every function is given it back.

private let underrun = kern_return_t(bitPattern: 0xE000_02E7)
private let noInterface = HRESULT(bitPattern: 0x8000_0004)

/// One of the interfaces of an object: the pointer to its table, and after it the object.
private struct Face<Table> {
    private var table: UnsafeMutablePointer<Table>, owner: UnsafeMutableRawPointer

    static func make(_ table: Table, owner: AnyObject) -> UnsafeMutableRawPointer {
        let copy = UnsafeMutablePointer<Table>.allocate(capacity: 1)
        copy.initialize(to: table)
        let face = UnsafeMutablePointer<Face>.allocate(capacity: 1)
        face.initialize(to: Face(table: copy, owner: Unmanaged.passUnretained(owner).toOpaque()))
        return UnsafeMutableRawPointer(face)
    }
    static func destroy(_ pointer: UnsafeMutableRawPointer) {
        let face = pointer.assumingMemoryBound(to: Face.self)
        face.pointee.table.deallocate()
        face.deallocate()
    }
}

/// An object with interfaces.
private class Component {
    /// The object behind an interface.
    static func owner<Object: Component>(of face: UnsafeMutableRawPointer?, as _: Object.Type = Object.self) -> Object {
        let owner = face!.load(fromByteOffset: MemoryLayout<UnsafeRawPointer>.size, as: UnsafeRawPointer.self)
        return unsafeDowncast(Unmanaged<Component>.fromOpaque(owner).takeUnretainedValue(), to: Object.self)
    }

    private var count: UInt32 = 1
    /// The interface with an identifier, or nil.
    func face(_ identifier: CFUUID) -> UnsafeMutableRawPointer? { nil }

    // A program holds the object once for each of its interfaces it asked for, and once for each time it said so.
    static let query: @convention(c) (UnsafeMutableRawPointer?, REFIID, UnsafeMutablePointer<LPVOID?>?) -> HRESULT = { face, bytes, out in
        let component: Component = owner(of: face)
        guard let found = component.face(CFUUIDCreateFromUUIDBytes(nil, bytes)) else {
            out?.pointee = nil
            return noInterface
        }
        _ = component.retain()
        out?.pointee = found
        return 0
    }
    static let addReference: @convention(c) (UnsafeMutableRawPointer?) -> ULONG = { owner(of: $0, as: Component.self).retain() }
    static let release: @convention(c) (UnsafeMutableRawPointer?) -> ULONG = { owner(of: $0, as: Component.self).release() }

    private func retain() -> UInt32 {
        _ = Unmanaged.passRetained(self)
        return System.use { _ in
            count += 1
            return count
        }
    }
    private func release() -> UInt32 {
        let left = System.use { _ in
            count -= 1
            return count
        }
        Unmanaged.passUnretained(self).release()
        return left
    }
}

private func isEqual(_ identifier: CFUUID, _ text: String) -> Bool { CFEqual(identifier, CFUUIDCreateFromString(nil, text as CFString)) }
private let unknown = "00000000-0000-0000-C000-000000000046"

/// Puts a value into the older structure for one.
private func fill(_ event: UnsafeMutablePointer<IOHIDEventStruct>, with value: HIDValueObject) {
    var new = IOHIDEventStruct()
    new.type = IOHIDElementType(rawValue: value.element.model.kind?.rawValue ?? 0)
    new.elementCookie = value.element.model.cookie
    new.value = Int32(truncatingIfNeeded: value.reading.integer)
    // The time is two halves, the lower one first.
    withUnsafeMutableBytes(of: &new.timestamp) { $0.storeBytes(of: value.reading.timeStamp, as: UInt64.self) }
    event.pointee = new
}

/// The interfaces of an input device.
private final class DeviceComponent: Component {
    static let type = "FA12FA38-6F1A-11D4-BA0C-0005028F18D5"
    private static let plugIn = "C244E858-109C-11D4-91D4-0050E4C6426F"
    private static let devices = ["78BD420C-6F14-11D4-9474-0005028F18D5", "7D0B510E-16D5-11D7-9E9B-000393992E38", "B70ABF31-16D5-11D7-AB35-000393992E38"]
    let device: HIDDevice
    private var plugInFace: UnsafeMutableRawPointer!, deviceFace: UnsafeMutableRawPointer!

    init(_ device: HIDDevice) {
        self.device = device
        super.init()
        plugInFace = Face.make(Self.plugInTable, owner: self)
        deviceFace = Face.make(Self.deviceTable, owner: self)
    }
    deinit {
        Face<IOCFPlugInInterface>.destroy(plugInFace)
        Face<IOHIDDeviceInterface122>.destroy(deviceFace)
    }

    override func face(_ identifier: CFUUID) -> UnsafeMutableRawPointer? {
        if isEqual(identifier, Self.plugIn) || isEqual(identifier, unknown) { return plugInFace }
        // The later versions have the earlier one's functions first.
        return Self.devices.contains { isEqual(identifier, $0) } ? deviceFace : nil
    }

    var reference: IOHIDDevice { unsafeBitCast(device, to: IOHIDDevice.self) }
    func value(_ cookie: IOHIDElementCookie) -> HIDValueObject? { device.values.first { $0.element.model.cookie == cookie } }
    func element(_ cookie: IOHIDElementCookie) -> HIDElementObject? { device.elements.first { $0.model.cookie == cookie } }

    private static func of(_ face: UnsafeMutableRawPointer?) -> DeviceComponent { owner(of: face) }

    private static let plugInTable = IOCFPlugInInterface(
        _reserved: nil, QueryInterface: query, AddRef: addReference, Release: release, version: 1, revision: 0,
        Probe: { _, _, _, score in
            score?.pointee = 0
            return kernSuccess
        },
        Start: { _, _, _ in kernSuccess }, Stop: { _ in kernSuccess })

    private static let getValue: @convention(c) (UnsafeMutableRawPointer?, IOHIDElementCookie, UnsafeMutablePointer<IOHIDEventStruct>?) -> IOReturn = { face, cookie, event in
        System.use { _ in
            guard of(face).device.openings > 0 else { return notOpen }
            guard let event, let value = of(face).value(cookie) else { return badArgument }
            fill(event, with: value)
            return kernSuccess
        }
    }

    private static let deviceTable = IOHIDDeviceInterface122(
        _reserved: nil, QueryInterface: query, AddRef: addReference, Release: release,
        createAsyncEventSource: { createSource(of($0).device.delivery, $1) },
        getAsyncEventSource: { source(of($0).device.delivery) },
        createAsyncPort: { createPort($1) }, getAsyncPort: { _ in 0 },
        open: { IOHIDDeviceOpen(of($0).reference, $1) }, close: { IOHIDDeviceClose(of($0).reference, 0) },
        setRemovalCallback: { face, callback, target, context in
            System.use { _ in of(face).device.removed = callback.map { callback in { callback(target, kernSuccess, context, face) } } }
            return kernSuccess
        },
        getElementValue: getValue,
        setElementValue: { face, _, _, _, _, _, _ in System.use { _ in of(face).device.openings > 0 ? unsupported : notOpen } },
        // The values are always the latest, so to ask the device is the same.
        queryElementValue: { face, cookie, event, _, callback, target, context in
            let result = getValue(face, cookie, event)
            if result == kernSuccess, let callback { System.use { _ in of(face).device.perform { callback(target, kernSuccess, context, face, cookie) } } }
            return result
        },
        startAllQueues: { face in
            System.use { _ in of(face).device.setQueues(started: true) }
            return kernSuccess
        },
        stopAllQueues: { face in
            System.use { _ in of(face).device.setQueues(started: false) }
            return kernSuccess
        },
        allocQueue: { face in QueueComponent(of(face)).reference },
        // Nothing here takes values.
        allocOutputTransaction: { _ in nil },
        setReport: { face, _, _, _, _, _, _, _, _ in System.use { _ in of(face).device.openings > 0 ? unsupported : notOpen } },
        getReport: { face, type, identifier, buffer, size, _, callback, target, context in
            guard let buffer, let size else { return badArgument }
            var length = CFIndex(size.pointee)
            let result = IOHIDDeviceGetReport(of(face).reference, type, CFIndex(identifier), buffer.assumingMemoryBound(to: UInt8.self), &length)
            guard result == kernSuccess else { return result }
            size.pointee = UInt32(length)
            if let callback { System.use { _ in of(face).device.perform { callback(target, kernSuccess, context, face, UInt32(length)) } } }
            return result
        },
        copyMatchingElements: { face, matching, elements in
            let found = of(face).device.elements(matching: queries([matching])[0])
            elements?.pointee = owned(found.map { $0.model.description.object } as NSArray)
            return kernSuccess
        },
        setInterruptReportHandlerCallback: { face, buffer, size, callback, target, context in
            guard let buffer else { return badArgument }
            System.use { _ in
                of(face).device.reportCallbacks[2] = callback.map { callback in
                    { report, _ in callback(target, kernSuccess, context, face, UInt32(IOKit.fill(buffer.assumingMemoryBound(to: UInt8.self), CFIndex(size), with: report))) }
                }
            }
            return kernSuccess
        })
}

private func createSource(_ delivery: Delivery, _ out: UnsafeMutablePointer<Unmanaged<CFRunLoopSource>?>?) -> IOReturn {
    out?.pointee = .passRetained(System.use { _ in delivery.makeEvents().source })
    return kernSuccess
}
private func source(_ delivery: Delivery) -> Unmanaged<CFRunLoopSource>? { System.use { _ in delivery.events.map { .passUnretained($0.source) } } }
/// Nothing is sent to a port: a program that wants to be called takes the source.
private func createPort(_ out: UnsafeMutablePointer<mach_port_t>?) -> IOReturn {
    out?.pointee = 0
    return unsupported
}

/// The interface of a queue, which keeps the device's.
private final class QueueComponent: Component {
    private static let identifier = "8138629E-6F14-11D4-970E-0005028F18D5"
    private let parent: DeviceComponent, queue: HIDQueue
    private var face: UnsafeMutableRawPointer!
    private var callout: (function: IOHIDCallbackFunction?, target: UnsafeMutableRawPointer?, context: UnsafeMutableRawPointer?)

    init(_ parent: DeviceComponent) {
        self.parent = parent
        queue = HIDQueue(device: parent.device, depth: 0)
        super.init()
        face = Face.make(Self.table, owner: self)
        // The program lets go of it with Release.
        _ = Unmanaged.passRetained(self)
    }
    deinit { Face<IOHIDQueueInterface>.destroy(face) }

    var reference: UnsafeMutablePointer<UnsafeMutablePointer<IOHIDQueueInterface>?> { face.assumingMemoryBound(to: UnsafeMutablePointer<IOHIDQueueInterface>?.self) }
    override func face(_ identifier: CFUUID) -> UnsafeMutableRawPointer? { isEqual(identifier, Self.identifier) || isEqual(identifier, unknown) ? face : nil }

    private static func of(_ face: UnsafeMutableRawPointer?) -> QueueComponent { owner(of: face) }
    /// Does something with an element of the queue's device.
    private static func with(_ face: UnsafeMutableRawPointer?, _ cookie: IOHIDElementCookie, _ body: (HIDQueue, HIDElementObject) -> Void) -> IOReturn {
        System.use { _ in
            guard let element = of(face).parent.element(cookie) else { return badArgument }
            body(of(face).queue, element)
            return kernSuccess
        }
    }

    private static let table = IOHIDQueueInterface(
        _reserved: nil, QueryInterface: query, AddRef: addReference, Release: release,
        createAsyncEventSource: { createSource(of($0).queue.delivery, $1) }, getAsyncEventSource: { source(of($0).queue.delivery) },
        createAsyncPort: { createPort($1) }, getAsyncPort: { _ in 0 },
        create: { face, _, depth in
            System.use { _ in of(face).queue.values.depth = Int(depth) }
            return kernSuccess
        },
        dispose: { face in
            System.use { _ in of(face).queue.values.isStarted = false }
            return kernSuccess
        },
        addElement: { face, cookie, _ in with(face, cookie) { queue, element in if !queue.elements.contains(element) { queue.elements.append(element) } } },
        removeElement: { face, cookie in with(face, cookie) { queue, element in queue.elements.removeAll { $0 === element } } },
        hasElement: { face, cookie in DarwinBoolean(System.use { _ in of(face).queue.elements.contains { $0.model.cookie == cookie } }) },
        start: { face in
            System.use { _ in of(face).queue.values.isStarted = true }
            return kernSuccess
        },
        stop: { face in
            System.use { _ in of(face).queue.values.isStarted = false }
            return kernSuccess
        },
        getNextEvent: { face, event, _, timeout in
            guard let event else { return badArgument }
            let queue = unsafeBitCast(of(face).queue, to: IOHIDQueue.self)
            // Without a timeout it doesn't wait.
            guard let value = IOHIDQueueCopyNextValueWithTimeout(queue, Double(timeout) / 1000)?.takeRetainedValue() else { return underrun }
            fill(event, with: object(value))
            return kernSuccess
        },
        setEventCallout: { face, callback, target, context in
            System.use { _ in
                of(face).callout = (callback, target, context)
                of(face).queue.available = callback.map { callback in { callback(target, kernSuccess, context, face) } }
            }
            return kernSuccess
        },
        getEventCallout: { face, callback, target, context in
            let callout = System.use { _ in of(face).callout }
            callback?.pointee = callout.function
            target?.pointee = callout.target
            context?.pointee = callout.context
            return kernSuccess
        })
}

@_cdecl("IOCreatePlugInInterfaceForService") @implementation
public func IOCreatePlugInInterfaceForService(_ service: io_service_t, _ pluginType: CFUUID!, _ interfaceType: CFUUID!,
                                              _ theInterface: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutablePointer<IOCFPlugInInterface>?>?>!,
                                              _ theScore: UnsafeMutablePointer<Int32>!) -> kern_return_t {
    System.use { system in
        // Only input devices have a plug-in here.
        guard let pluginType, let interfaceType, let theInterface, isEqual(pluginType, DeviceComponent.type), let device = HIDDevice(service: service, in: system) else { return unsupported }
        let component = DeviceComponent(device)
        guard let face = component.face(interfaceType) else { return unsupported }
        _ = Unmanaged.passRetained(component)
        theInterface.pointee = face.assumingMemoryBound(to: UnsafeMutablePointer<IOCFPlugInInterface>?.self)
        theScore?.pointee = 0
        return kernSuccess
    }
}

@_cdecl("IODestroyPlugInInterface") @implementation
public func IODestroyPlugInInterface(_ interface: UnsafeMutablePointer<UnsafeMutablePointer<IOCFPlugInInterface>?>!) -> kern_return_t {
    guard let interface else { return badArgument }
    _ = Component.release(UnsafeMutableRawPointer(interface))
    return kernSuccess
}
