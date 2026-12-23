import Foundation
import UserNotificationsPrivate

// The functions of Bridge.h, in Foundation's types.

private typealias Service = NotificationService<AnyObject, AnyObject>

/// The program's one service. The center starts it before anything else is called.
nonisolated(unsafe) private var service: Service!

@_cdecl("UNStartService")
func startService(_ due: @escaping @convention(block) (AnyObject) -> Void, _ chosen: @escaping @convention(block) (AnyObject, NSString?) -> Void) {
    service = Service(backend: PlatformNotifications.shared, due: { due($0) }, chosen: { chosen($0, $1 as NSString?) })
}

@_cdecl("UNGetPermission")
func getPermission(_ done: @escaping @convention(block) (Int) -> Void) { service.permission { done($0.rawValue) } }

@_cdecl("UNRequestPermission")
func requestPermission(_ done: @escaping @convention(block) (Bool) -> Void) { service.requestPermission { done($0) } }

private func trigger(_ kind: Int, _ interval: Double, _ components: NSDateComponents?, _ repeats: Bool) -> Trigger? {
    switch kind {
    case 1: return .interval(interval, repeats: repeats)
    case 2: return .calendar(components.map { $0 as DateComponents } ?? DateComponents(), repeats: repeats)
    case 3: return .push
    default: return nil
    }
}

@_cdecl("UNAddRequest")
func addRequest(_ request: AnyObject, _ identifier: NSString, _ kind: Int, _ interval: Double, _ components: NSDateComponents?, _ repeats: Bool,
                _ done: @escaping @convention(block) (Int) -> Void) {
    service.add(request, identifier: identifier as String, trigger: trigger(kind, interval, components, repeats)) { failure in
        switch failure {
        case nil: done(0)
        case .notAllowed: done(1)
        case .noDate: done(1400)
        }
    }
}

@_cdecl("UNGetPending")
func getPending(_ done: @escaping @convention(block) (NSArray) -> Void) { service.pending { done($0 as NSArray) } }

@_cdecl("UNRemovePending")
func removePending(_ identifiers: NSArray?) { service.removePending(identifiers.map { $0 as? [String] ?? [] }) }

@_cdecl("UNDeliver")
func deliver(_ notification: AnyObject, _ identifier: NSString, _ title: NSString, _ lines: NSArray, _ actions: NSArray) {
    let texts = actions as? [String] ?? []
    let buttons = stride(from: 0, to: texts.count - 1, by: 2).map { Notice.Action(identifier: texts[$0], title: texts[$0 + 1]) }
    service.deliver(notification, Notice(identifier: identifier as String, title: title as String, body: Notice.body(lines as? [String] ?? []), actions: buttons))
}

@_cdecl("UNGetDelivered")
func getDelivered(_ done: @escaping @convention(block) (NSArray) -> Void) { service.delivered { done($0 as NSArray) } }

@_cdecl("UNRemoveDelivered")
func removeDelivered(_ identifiers: NSArray?) { service.removeDelivered(identifiers.map { $0 as? [String] ?? [] }) }

@_cdecl("UNNextDate")
func nextDate(_ kind: Int, _ interval: Double, _ components: NSDateComponents?) -> Unmanaged<AnyObject>? {
    trigger(kind, interval, components, false)?.next(after: Date()).map { .passRetained($0 as NSDate) }
}

@_cdecl("UNAttachmentType")
func attachmentType(_ hint: NSString?, _ name: NSString) -> Unmanaged<AnyObject>? {
    AttachmentType.type(hint: hint as String?, extension: name as String).map { .passRetained($0 as NSString) }
}
