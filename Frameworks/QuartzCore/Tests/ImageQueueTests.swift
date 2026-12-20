import Foundation
import QuartzCore

nonisolated(unsafe) private var released: [UInt64] = []

/// The queue's C functions: buffers are registered, inserted, and given back by collecting.
func runImageQueueTests() {
    guard let queue = CAImageQueueCreate(2, 2, 2) else { check(false, "a queue is made"); return }
    defer { Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(queue)).release() }
    var pixels = [UInt8](repeating: 7, count: 16)
    pixels.withUnsafeMutableBytes { bytes in
        let id = CAImageQueueRegisterBuffer(queue, bytes.baseAddress, 8, 2, 2, 1)
        check(id != 0, "a buffer is registered")
        check(CAImageQueueRegisterBuffer(queue, bytes.baseAddress, 8, 2, 2, 5) == 0, "a format that is not known is refused")
        let release: @convention(c) (UInt32, UInt64, UnsafeMutableRawPointer?) -> Void = { _, id, _ in released.append(id) }
        check(CAImageQueueInsertImage(queue, 0, 3, id, 0, release, nil), "a picture is inserted")
        check(!CAImageQueueInsertImage(queue, 0, 2, id, 0, release, nil), "only registered buffers are accepted")
        check(CAImageQueueInsertImage(queue, 0, 3, id, 0, release, nil), "a second picture fits")
        check(!CAImageQueueInsertImage(queue, 0, 3, id, 0, release, nil), "a third does not")
        check(CAImageQueueCollect(queue) == 2 && released == [id, id], "collecting gives both back")
        CAImageQueueDeleteBuffer(queue, id)
        check(!CAImageQueueInsertImage(queue, 0, 3, id, 0, release, nil), "a deleted buffer cannot be inserted")
    }
    check(CAImageQueueGetDisplayMask(queue) == 0, "no display shows it")
    CAImageQueueFlush(queue)
    check(CAImageQueueCollect(nil) == 0, "no queue, nothing collected")
}
