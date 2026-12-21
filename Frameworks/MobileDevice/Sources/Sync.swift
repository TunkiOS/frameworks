import Foundation
import MobileDevicePrivate

// The sync calls a client makes before it syncs or backs up a device. The
// helper programs that would answer are not here, so a client is told that
// sync services are off, that no data class has settings, and that there is
// nothing to restore from.

@c(AMSIsSyncServicesEnabled)
public func syncServicesEnabled(_ enabled: UnsafeMutablePointer<UInt8>?) -> Int32 {
    enabled?.pointee = 0
    return 0
}

@c(AMSGetDataClassInfoForTarget)
public func dataClassInfo(_ target: Int, _ info: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard target != 0, let info else { return 3 }
    info.pointee = References.retained(NSDictionary())
    return 0
}

@c(AMSCopySourcesForRestoreCompatibleWith)
public func restoreSources(_ device: Int, _ sources: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let sources else { return 3 }
    sources.pointee = References.retained(NSArray())
    return 0
}
