import CoreGraphics
import Foundation
import QuartzCorePrivate

/// The object behind a queue reference, so the reference is retained and released as a Core Foundation object is.
private final class ImageQueueObject: NSObject {
    let state: ImageQueueState
    init(capacity: UInt32) { state = ImageQueueState(capacity: capacity) }
}

private func queue(_ ref: OpaquePointer?) -> ImageQueueState? {
    guard let ref else { return nil }
    return (Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(ref)).takeUnretainedValue() as? ImageQueueObject)?.state
}

/// The type id of image queues: not a registered Core Foundation type, a fixed number.
private let imageQueueTypeID: CFTypeID = 0x4341_0001

@c @implementation
public func CAImageQueueCreate(_ width: UInt32, _ height: UInt32, _ capacity: UInt32) -> OpaquePointer? {
    OpaquePointer(Unmanaged.passRetained(ImageQueueObject(capacity: capacity)).toOpaque())
}

@c @implementation
public func CAImageQueueGetTypeID() -> CFTypeID { imageQueueTypeID }

@c @implementation
public func CAImageQueueRegisterBuffer(_ ref: OpaquePointer?, _ bytes: UnsafeMutableRawPointer?, _ stride: Int, _ width: Int, _ height: Int, _ format: UInt32) -> UInt64 {
    guard let state = queue(ref), let bytes else { return 0 }
    return state.register(bytes: bytes, stride: stride, width: width, height: height, format: format)
}

@c @implementation
public func CAImageQueueDeleteBuffer(_ ref: OpaquePointer?, _ id: UInt64) { queue(ref)?.delete(id) }

@c @implementation
public func CAImageQueueInsertImage(_ ref: OpaquePointer?, _ time: CFTimeInterval, _ type: UInt32, _ id: UInt64, _ flags: UInt32,
                                    _ release: (@convention(c) (UInt32, UInt64, UnsafeMutableRawPointer?) -> Void)?,
                                    _ context: UnsafeMutableRawPointer?) -> Bool {
    // Type 3 is a buffer registered with the queue.
    guard type == 3, let state = queue(ref) else { return false }
    return state.insert(type: type, id: id, release: release, context: context)
}

@c @implementation
public func CAImageQueueCollect(_ ref: OpaquePointer?) -> UInt32 { queue(ref)?.collect() ?? 0 }

@c @implementation
public func CAImageQueueFlush(_ ref: OpaquePointer?) { queue(ref)?.flush() }

@c @implementation
public func CAImageQueueGetDisplayMask(_ ref: OpaquePointer?) -> UInt32 { 0 }

@c @implementation
public func CAImageQueueSetFlags(_ ref: OpaquePointer?, _ mask: UInt32, _ flags: UInt32) {}

@c @implementation
public func CAImageQueueSetOwner(_ ref: OpaquePointer?, _ owner: UnsafeMutableRawPointer?) {}

@c @implementation
public func CAImageQueueSetSize(_ ref: OpaquePointer?, _ width: UInt32, _ height: UInt32) {}
