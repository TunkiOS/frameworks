import Foundation
import MobileDevicePrivate

/// void callback(CFStringRef name, void *context).
public typealias RelayCallback = @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?) -> Void

private func send(_ command: String, name: String, on connection: ServiceConnectionObject) -> Int32 {
    guard let framed = NotificationProxyWire.frame(command: command, name: name) else { return AMDError.undefined }
    return connection.send(framed, count: framed.count) == framed.count ? 0 : AMDError.undefined
}

/// Reads a notification proxy connection and relays what the device posts.
private final class Listener: @unchecked Sendable {
    let connection: ServiceConnectionObject
    let callback: RelayCallback
    let context: UnsafeMutableRawPointer?

    init(connection: ServiceConnectionObject, callback: @escaping RelayCallback, context: UnsafeMutableRawPointer?) {
        (self.connection, self.callback, self.context) = (connection, callback, context)
    }

    func run() {
        var reader = NotificationProxyWire.FrameReader()
        var chunk = [UInt8](repeating: 0, count: 4096)
        while true {
            while let next = reader.next() {
                guard case .success(let body) = next else { return }
                guard let message = NotificationProxyWire.decode(body) else { continue }
                if message.command == "RelayNotification", let name = message.name {
                    let reference = name as NSString
                    withExtendedLifetime(reference) { callback(References.address(reference), context) }
                } else if message.command == "ProxyDeath" {
                    return
                }
            }
            let count = connection.receive(into: &chunk, count: chunk.count, timeout: 500)
            if count < 0 { return }
            if count > 0 { reader.append(Array(chunk[0..<count])) }
        }
    }
}

@c(AMDSecureListenForNotifications)
public func listenForNotifications(_ connection: UnsafeRawPointer?, _ callback: RelayCallback?, _ context: UnsafeMutableRawPointer?, _ reserved: Int) -> Int32 {
    guard let connection = References.resolve(connection, as: ServiceConnectionObject.self), let callback else { return AMDError.invalidArgument }
    let listener = Listener(connection: connection, callback: callback, context: context)
    Thread.detachNewThread { listener.run() }
    return AMDError.success
}

@c(AMDSecureObserveNotification)
public func observeNotification(_ connection: UnsafeRawPointer?, _ name: UnsafeRawPointer?) -> Int32 {
    guard let connection = References.resolve(connection, as: ServiceConnectionObject.self), let name = text(name) else { return AMDError.invalidArgument }
    return send("ObserveNotification", name: name, on: connection)
}

@c(AMDSecurePostNotification)
public func postNotification(_ connection: UnsafeRawPointer?, _ name: UnsafeRawPointer?, _ reserved: Int) -> Int32 {
    guard let connection = References.resolve(connection, as: ServiceConnectionObject.self), let name = text(name) else { return AMDError.invalidArgument }
    return send("PostNotification", name: name, on: connection)
}
