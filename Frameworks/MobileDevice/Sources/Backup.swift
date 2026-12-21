import Foundation
import MobileDevicePrivate

/// void progress(intptr_t target, int percent, void *context).
public typealias BackupProgressCallback = @convention(c) (Int, Int32, UnsafeMutableRawPointer?) -> Void

/// A service connection as the stream a device-link protocol runs over.
private final class ServiceChannel: DeviceLinkChannel {
    let connection: ServiceConnectionObject
    init(_ connection: ServiceConnectionObject) { self.connection = connection }

    func send(_ bytes: [UInt8]) -> Bool { connection.send(bytes, count: bytes.count) == bytes.count }

    func receive(into buffer: UnsafeMutableRawPointer, count: Int, timeout: UInt32) -> Int? {
        let got = connection.receive(into: buffer, count: count, timeout: timeout)
        return got < 0 ? nil : got
    }
}

/// Backs the device up into the backup folder over its mobilebackup2 service;
/// true if it finished whole.
private func backUp(_ device: DeviceObject, report: (Int32) -> Void) -> Bool {
    // A client does not hold a session on the device while it backs up, so
    // the backup makes one, and leaves it open: the client reads the device's
    // values afterwards.
    if !device.hasSession {
        if !device.isConnected { _ = device.connect() }
        _ = device.startSession()
    }
    guard let connection = device.startService(MobileBackup.serviceName).connection else { return false }
    defer { connection.invalidate() }
    let backup = MobileBackup(channel: ServiceChannel(connection), root: backupRoot(), udid: device.udid) { key in
        device.copyValue(domain: nil, key: key).value as? String
    }
    return backup.run(report: report)
}

/// Backs up the device the identifier names (or the first one attached) and
/// reports progress; 0 when the backup is whole, 1 when it failed, 3 with no device.
@c(AMSBackupWithOptions)
public func backUpDevice(_ target: Int, _ device: UnsafeRawPointer?, _ options: UnsafeRawPointer?, _ reserved: Int,
                         _ progress: BackupProgressCallback?, _ context: UnsafeMutableRawPointer?) -> Int32 {
    let found = text(device).flatMap { Devices.find(udid: $0) } ?? Devices.all().first
    guard let found else { return 3 }
    return backUp(found) { percent in progress?(target, percent, context) } ? 0 : 1
}
