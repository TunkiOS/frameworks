// Core Foundation's strings, dictionaries and run loops as the calls of the
// 32-bit CarbonCore off Apple platforms take and give them: as pointers.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation

/// The object at a pointer, which the caller keeps.
func foundationObject(_ pointer: UnsafeRawPointer?) -> AnyObject? {
    pointer.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
}

/// The characters of a CFStringRef, or nil for NULL or another type.
func characters(ofString pointer: UnsafeRawPointer?) -> [UInt16]? {
    guard let object = foundationObject(pointer), CFGetTypeID(object) == CFStringGetTypeID() else { return nil }
    let string = unsafeBitCast(object, to: CFString.self), count = CFStringGetLength(string)
    guard count > 0 else { return [] }
    var characters = [UInt16](repeating: 0, count: count)
    CFStringGetCharacters(string, CFRange(location: 0, length: count), &characters)
    return characters
}

/// A CFString that the caller owns.
func ownedString(_ text: String) -> UnsafeRawPointer {
    let units = Array(text.utf16)
    return UnsafeRawPointer(Unmanaged.passRetained(CFStringCreateWithCharacters(nil, units, units.count)!).toOpaque())
}

/// A CFDictionary of numbers that the caller owns.
func ownedDictionary(_ numbers: [(key: String, value: Int64)]) -> UnsafeRawPointer {
    var keys = kCFTypeDictionaryKeyCallBacks, values = kCFTypeDictionaryValueCallBacks
    let dictionary = CFDictionaryCreateMutable(nil, 0, &keys, &values)!
    for (key, value) in numbers {
        var value = value
        let key = ownedString(key), number = UnsafeRawPointer(Unmanaged.passRetained(CFNumberCreate(nil, .sInt64Type, &value)!).toOpaque())
        // The dictionary keeps its own references.
        CFDictionarySetValue(dictionary, key, number)
        releaseObject(key)
        releaseObject(number)
    }
    return UnsafeRawPointer(Unmanaged.passRetained(dictionary).toOpaque())
}

func retainObject(_ pointer: UnsafeRawPointer) { _ = Unmanaged<AnyObject>.fromOpaque(pointer).retain() }
func releaseObject(_ pointer: UnsafeRawPointer) { Unmanaged<AnyObject>.fromOpaque(pointer).release() }

/// Work that is done in run loops, in the order it was asked for, by whichever of them comes to it first.
final class RunLoopWork: @unchecked Sendable {

    private struct Place {
        var loop: CFRunLoop
        var mode: CFRunLoopMode
        var source: CFRunLoopSource
    }

    private let lock = NSLock()
    private var places: [Place] = []
    private var waiting: [() -> Void] = []

    var hasPlaces: Bool { lock.withLock { !places.isEmpty } }

    /// Does the work in a mode of a run loop from now on.
    func add(_ loop: CFRunLoop, _ mode: CFRunLoopMode) {
        var context = CFRunLoopSourceContext()
        context.info = Unmanaged.passUnretained(self).toOpaque()
        // The source keeps what it is for.
        context.retain = { info in
            if let info { _ = Unmanaged<RunLoopWork>.fromOpaque(info).retain() }
            return info
        }
        context.release = { info in if let info { Unmanaged<RunLoopWork>.fromOpaque(info).release() } }
        context.perform = { info in if let info { Unmanaged<RunLoopWork>.fromOpaque(info).takeUnretainedValue().perform() } }
        let source = CFRunLoopSourceCreate(nil, 0, &context)!
        lock.withLock { places.append(Place(loop: loop, mode: mode, source: source)) }
        CFRunLoopAddSource(loop, source, mode)
    }

    /// Does no more work in a mode of a run loop, or anywhere without one.
    func remove(_ loop: CFRunLoop? = nil, _ mode: CFRunLoopMode? = nil) {
        let removed = lock.withLock {
            let isRemoved = { (place: Place) in (loop == nil || place.loop === loop) && (mode == nil || CFEqual(unsafeBitCast(place.mode, to: CFString.self), unsafeBitCast(mode, to: CFString.self))) }
            defer { places.removeAll(where: isRemoved) }
            return places.filter(isRemoved)
        }
        for place in removed { CFRunLoopSourceInvalidate(place.source) }
    }

    /// Asks for work, from any thread.
    func post(_ work: @escaping () -> Void) {
        let places = lock.withLock {
            waiting.append(work)
            return self.places
        }
        for place in places {
            CFRunLoopSourceSignal(place.source)
            CFRunLoopWakeUp(place.loop)
        }
    }

    private func perform() {
        while let work = lock.withLock({ waiting.isEmpty ? nil : waiting.removeFirst() }) { work() }
    }
}
#endif
