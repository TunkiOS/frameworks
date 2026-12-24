import Synchronization

// The threading model asked of BLAS and LAPACK. Nothing here runs on more than one thread yet, so the model is only
// kept and given back.

/// The model: 0 for many threads, 1 for one.
private let model = Atomic<UInt32>(0)

/// How many models there are.
private let modelCount: UInt32 = 2

@c
public func BLASSetThreading(_ threading: UInt32) -> Int32 {
    guard threading < modelCount else { return -1 }
    model.store(threading, ordering: .relaxed)
    return 0
}

@c
public func BLASGetThreading() -> UInt32 {
    model.load(ordering: .relaxed)
}
