// How much memory the machine has, for Gestalt.

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Android)
import Android
#endif

public enum MachineMemory {

    /// The bytes in some pages, counted in 64 bits: a 32-bit machine can have more of them than an `Int` counts. 0 for
    /// a system that doesn't tell.
    public static func bytes(pages: Int, pageSize: Int) -> UInt64 {
        pages > 0 && pageSize > 0 ? UInt64(pages) * UInt64(pageSize) : 0
    }

    /// The bytes of memory in this machine.
    public static var bytes: UInt64 { bytes(pages: sysconf(Int32(_SC_PHYS_PAGES)), pageSize: sysconf(Int32(_SC_PAGESIZE))) }
}
