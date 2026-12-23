import CoreMedia
import CoreMediaPrivate
import Foundation

/// The object behind CMSimpleQueueRef. What is in it isn't retained.
final class SimpleQueueObject: MediaObject {
    let ring: MediaRing<UnsafeRawPointer>
    init(capacity: Int) { ring = MediaRing(capacity: capacity) }
    override class var type: CFTypeID { MediaType.simpleQueue }
}

@c @implementation
public func CMSimpleQueueGetTypeID() -> CFTypeID { MediaType.simpleQueue }

@_cdecl("CMSimpleQueueCreate") @implementation
public func CMSimpleQueueCreate(_ allocator: CFAllocator?, _ capacity: Int32, _ queueOut: UnsafeMutablePointer<CMSimpleQueue?>) -> OSStatus {
    create(queueOut, missing: MediaError(kCMSimpleQueueError_RequiredParameterMissing)) { () throws(MediaError) in
        if capacity <= 0 {
            throw MediaError(capacity == 0 ? kCMSimpleQueueError_RequiredParameterMissing : kCMSimpleQueueError_ParameterOutOfRange)
        }
        return SimpleQueueObject(capacity: Int(capacity))
    }
}

@_cdecl("CMSimpleQueueEnqueue") @implementation
public func CMSimpleQueueEnqueue(_ queue: CMSimpleQueue, _ element: UnsafeRawPointer) -> OSStatus {
    guard let queue = object(queue, as: SimpleQueueObject.self), !isMissing(element) else { return kCMSimpleQueueError_RequiredParameterMissing }
    return queue.ring.enqueue(element) ? noError : kCMSimpleQueueError_QueueIsFull
}

@_cdecl("CMSimpleQueueDequeue") @implementation
public func CMSimpleQueueDequeue(_ queue: CMSimpleQueue) -> UnsafeRawPointer? { object(queue, as: SimpleQueueObject.self)?.ring.dequeue() }

@_cdecl("CMSimpleQueueGetHead") @implementation
public func CMSimpleQueueGetHead(_ queue: CMSimpleQueue) -> UnsafeRawPointer? { object(queue, as: SimpleQueueObject.self)?.ring.head }

@_cdecl("CMSimpleQueueReset") @implementation
public func CMSimpleQueueReset(_ queue: CMSimpleQueue) -> OSStatus {
    guard let queue = object(queue, as: SimpleQueueObject.self) else { return kCMSimpleQueueError_RequiredParameterMissing }
    queue.ring.removeAll()
    return noError
}

@_cdecl("CMSimpleQueueGetCapacity") @implementation
public func CMSimpleQueueGetCapacity(_ queue: CMSimpleQueue) -> Int32 { Int32(object(queue, as: SimpleQueueObject.self)?.ring.capacity ?? 0) }

@_cdecl("CMSimpleQueueGetCount") @implementation
public func CMSimpleQueueGetCount(_ queue: CMSimpleQueue) -> Int32 { Int32(object(queue, as: SimpleQueueObject.self)?.ring.count ?? 0) }

// MARK: - Memory pools

/// The object behind CMMemoryPoolRef. Its allocator can outlive it.
final class MemoryPoolObject: MediaObject {
    let shelf: MediaMemoryShelf
    let allocator: CFAllocator

    init(options: NSDictionary?) {
        shelf = MediaMemoryShelf(period: (options?[kCMMemoryPoolOption_AgeOutPeriod] as? NSNumber)?.doubleValue ?? 1)
        var context = CFAllocatorContext(
            version: 0, info: Unmanaged.passUnretained(self.shelf).toOpaque(),
            retain: { info in UnsafeRawPointer(Unmanaged<MediaMemoryShelf>.fromOpaque(info!).retain().toOpaque()) },
            release: { info in Unmanaged<MediaMemoryShelf>.fromOpaque(info!).release() },
            copyDescription: nil,
            allocate: { size, _, info in Unmanaged<MediaMemoryShelf>.fromOpaque(info!).takeUnretainedValue().allocate(size) },
            reallocate: { memory, size, _, info in
                let shelf = Unmanaged<MediaMemoryShelf>.fromOpaque(info!).takeUnretainedValue()
                guard let memory, let new = shelf.allocate(size) else { return nil }
                new.copyMemory(from: memory, byteCount: min(size, shelf.size(of: memory)))
                shelf.giveBack(memory)
                return new
            },
            deallocate: { memory, info in
                if let memory { Unmanaged<MediaMemoryShelf>.fromOpaque(info!).takeUnretainedValue().giveBack(memory) }
            },
            preferredSize: nil)
        allocator = CFAllocatorCreate(kCFAllocatorDefault, &context).takeRetainedValue()
    }

    deinit { shelf.close() }
    override class var type: CFTypeID { MediaType.memoryPool }
}

@c @implementation
public func CMMemoryPoolGetTypeID() -> CFTypeID { MediaType.memoryPool }

@_cdecl("CMMemoryPoolCreate") @implementation
public func CMMemoryPoolCreate(_ options: CFDictionary?) -> Unmanaged<CMMemoryPool> {
    Unmanaged.passRetained(reference(MemoryPoolObject(options: options as NSDictionary?)))
}

@_cdecl("CMMemoryPoolGetAllocator") @implementation
public func CMMemoryPoolGetAllocator(_ pool: CMMemoryPool) -> Unmanaged<CFAllocator> {
    .passUnretained(object(pool, as: MemoryPoolObject.self)?.allocator ?? kCFAllocatorDefault)
}

@_cdecl("CMMemoryPoolFlush") @implementation
public func CMMemoryPoolFlush(_ pool: CMMemoryPool) { object(pool, as: MemoryPoolObject.self)?.shelf.removeAll() }

@_cdecl("CMMemoryPoolInvalidate") @implementation
public func CMMemoryPoolInvalidate(_ pool: CMMemoryPool) { object(pool, as: MemoryPoolObject.self)?.shelf.close() }
