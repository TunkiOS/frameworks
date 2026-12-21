import Foundation
import MobileDevicePrivate

// The sync calls a client makes before it syncs or backs up a device. The
// helper programs that would sync data classes are not here: a client is told
// that sync services are on, that no data class has settings yet, and which
// backups on this computer it can restore from.

@c(AMSIsSyncServicesEnabled)
public func syncServicesEnabled(_ enabled: UnsafeMutablePointer<UInt8>?) -> Int32 {
    enabled?.pointee = 1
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
    sources.pointee = References.retained(MobileBackup.sources(in: backupRoot()) as NSArray)
    return 0
}

/// The folder backups go in: iTunes' MobileSync folder in the home folder.
func backupRoot() -> String {
    MobileBackup.defaultRoot(home: ProcessInfo.processInfo.environment["HOME"] ?? NSHomeDirectory())
}
