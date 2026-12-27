// The Thread Manager's counts of threads made ahead of time, which only the
// 32-bit CarbonCore has.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

/// How many threads made ahead of time a program hasn't used.
@c(GetFreeThreadCount)
public func getFreeThreadCount(_ style: UInt32, _ count: UnsafeMutablePointer<Int16>?) -> Int16 { getSpecificFreeThreadCount(style, 0, count) }

/// How many of them have a stack of some size or more.
@c(GetSpecificFreeThreadCount)
public func getSpecificFreeThreadCount(_ style: UInt32, _ stackSize: Int, _ count: UnsafeMutablePointer<Int16>?) -> Int16 {
    count?.pointee = ThreadFamily.shared.pooled(stackSize: stackSize)
    return 0
}
#endif
