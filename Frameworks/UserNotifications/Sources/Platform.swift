internal import CTKP
import Foundation
import UserNotificationsPrivate

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// Shows notifications through the platform library's desktop and permissions extensions. The service makes every call on
/// its queue.
final class PlatformNotifications: NotificationBackend, @unchecked Sendable {
    static let shared = PlatformNotifications()

    weak var events: NotificationEvents?

    private var core: UnsafePointer<TKPInterface>?
    private var desktop: UnsafePointer<TKPDesktopInterface>?
    private var permissions: UnsafePointer<TKPPermissionsInterface>?
    private var isLoaded = false

    /// Opens the platform library the first time it is needed: the one TKP_PLATFORM_LIBRARY names, or the default.
    private func load() {
        guard !isLoaded else { return }
        isLoaded = true
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let lookup = table.pointee.extension else { return }
        core = table
        if let found = lookup(kTKPDesktopExtension, UInt32(kTKPDesktopVersion)) {
            let interface = found.assumingMemoryBound(to: TKPDesktopInterface.self)
            var handler = TKPDesktopHandler()
            handler.size = UInt32(MemoryLayout<TKPDesktopHandler>.size)
            handler.notificationActivated = { _, identifier, action in
                guard let identifier else { return }
                PlatformNotifications.shared.events?.activated(String(cString: identifier), action: action.map { String(cString: $0) })
            }
            if interface.pointee.start(kept(handler)) == .success { desktop = interface }
        }
        if let found = lookup(kTKPPermissionsExtension, UInt32(kTKPPermissionsVersion)) {
            let interface = found.assumingMemoryBound(to: TKPPermissionsInterface.self)
            let handler = kept(TKPPermissionsHandler(size: UInt32(MemoryLayout<TKPPermissionsHandler>.size), context: nil, statusChanged: { _, permission, _ in
                if permission == .notifications { PlatformNotifications.shared.events?.permissionChanged() }
            }))
            if interface.pointee.start(handler) == .success { permissions = interface }
        }
    }

    /// A platform that keeps no permissions allows every program's notifications.
    func permission() -> NotificationPermission {
        load()
        switch permissions?.pointee.status(.notifications) {
        case .denied?, .unsupported?: return .denied
        case .notDetermined?: return .notDetermined
        default: return .allowed
        }
    }

    func requestPermission() -> Bool { permissions?.pointee.request(.notifications) == .success }

    func show(_ notice: Notice) -> Bool {
        load()
        guard let show = desktop?.pointee.showNotification else { return false }
        // The strings are copied by the call.
        let texts = ([notice.identifier, notice.title, notice.body] + notice.actions.flatMap { [$0.identifier, $0.title] }).map { strdup($0) }
        defer { texts.forEach { free($0) } }
        let actions = texts.dropFirst(3).map { UnsafePointer($0) }
        return actions.withUnsafeBufferPointer { actions in
            var notification = TKPNotification()
            notification.size = UInt32(MemoryLayout<TKPNotification>.size)
            notification.identifier = UnsafePointer(texts[0])
            notification.title = UnsafePointer(texts[1])
            notification.body = UnsafePointer(texts[2])
            notification.actions = actions.baseAddress
            notification.actionCount = notice.actions.count
            return show(&notification) == .success
        }
    }

    func close(_ identifier: String) { desktop?.pointee.closeNotification?(identifier) }
    func pump() { _ = core?.pointee.pumpEvents(0) }
}
