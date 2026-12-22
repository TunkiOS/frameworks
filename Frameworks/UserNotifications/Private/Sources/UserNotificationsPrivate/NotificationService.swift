import Dispatch
import Foundation

/// The notifications of a program: those that wait for their time and those that were delivered. An answer is given on the
/// service's queue.
public final class NotificationService<Request, Notification>: NotificationEvents, @unchecked Sendable {
    private struct Pending {
        var identifier: String, request: Request, trigger: Trigger?
        /// Tells a request from one that took its place.
        var generation: Int
    }

    private let queue: DispatchQueue
    private let backend: NotificationBackend
    private let interval: TimeInterval
    /// The time of a request has come.
    private let due: (Request) -> Void
    /// The person chose a delivered notification, or one of its actions.
    private let chosen: (Notification, String?) -> Void

    private var pending: [Pending] = []
    private var delivered: [(identifier: String, notification: Notification)] = []
    private var shown: Set<String> = []
    private var generation = 0
    private var waiting: [(Bool) -> Void] = []
    private var isPumping = false

    /// `interval` is the time between looks for events, while there may be any.
    public init(backend: NotificationBackend, interval: TimeInterval = 0.1, due: @escaping (Request) -> Void,
                chosen: @escaping (Notification, String?) -> Void) {
        queue = DispatchQueue(label: "UserNotifications.service")
        (self.backend, self.interval, self.due, self.chosen) = (backend, interval, due, chosen)
        backend.events = self
    }

    /// Does work on the queue. What it holds is only used there from then on.
    private func perform(_ work: @escaping () -> Void) {
        nonisolated(unsafe) let work = work
        queue.async { work() }
    }

    // MARK: Permission

    public func permission(_ done: @escaping (NotificationPermission) -> Void) { perform { done(self.backend.permission()) } }

    /// Asks the person if they weren't, and says whether notifications are allowed.
    public func requestPermission(_ done: @escaping (Bool) -> Void) {
        perform { [self] in
            let permission = backend.permission()
            guard permission == .notDetermined, backend.requestPermission() else { return done(permission == .allowed) }
            waiting.append(done)
            pump()
        }
    }

    public func permissionChanged() {
        let permission = backend.permission()
        guard permission != .notDetermined else { return }
        let answered = waiting
        waiting = []
        for done in answered { done(permission == .allowed) }
    }

    // MARK: Requests

    @frozen public enum Failure: Error, Equatable, Sendable {
        case notAllowed
        /// The trigger's time never comes.
        case noDate
    }

    /// Adds a request in place of the pending one with its identifier. Without a trigger its time is now.
    public func add(_ request: Request, identifier: String, trigger: Trigger?, _ done: @escaping (Failure?) -> Void) {
        perform { [self] in
            guard backend.permission() == .allowed else { return done(.notAllowed) }
            if let trigger, trigger != .push, trigger.next(after: Date()) == nil { return done(.noDate) }
            pending.removeAll { $0.identifier == identifier }
            done(nil)
            guard let trigger else { return due(request) }
            generation += 1
            pending.append(Pending(identifier: identifier, request: request, trigger: trigger, generation: generation))
            schedule(trigger, generation)
        }
    }

    private func schedule(_ trigger: Trigger, _ generation: Int) {
        guard let date = trigger.next(after: Date()) else { return }
        queue.asyncAfter(wallDeadline: .now() + date.timeIntervalSinceNow) { [weak self] in self?.fire(trigger, generation) }
    }

    private func fire(_ trigger: Trigger, _ generation: Int) {
        guard let index = pending.firstIndex(where: { $0.generation == generation }) else { return }
        let request = pending[index].request
        if trigger.repeats { schedule(trigger, generation) } else { pending.remove(at: index) }
        due(request)
    }

    public func pending(_ done: @escaping ([Request]) -> Void) { perform { done(self.pending.map(\.request)) } }

    /// Removes the requests with the identifiers, or all of them for nil.
    public func removePending(_ identifiers: [String]?) {
        perform { self.pending.removeAll { identifiers?.contains($0.identifier) ?? true } }
    }

    // MARK: Delivered notifications

    /// Keeps a notification in place of the one with its identifier, and shows it.
    public func deliver(_ notification: Notification, _ notice: Notice) {
        perform { [self] in
            delivered.removeAll { $0.identifier == notice.identifier }
            delivered.append((notice.identifier, notification))
            guard backend.show(notice) else { return }
            shown.insert(notice.identifier)
            pump()
        }
    }

    public func delivered(_ done: @escaping ([Notification]) -> Void) { perform { done(self.delivered.map(\.notification)) } }

    /// Removes the notifications with the identifiers, or all of them for nil.
    public func removeDelivered(_ identifiers: [String]?) {
        perform { [self] in
            for (identifier, _) in delivered where identifiers?.contains(identifier) ?? true {
                if shown.remove(identifier) != nil { backend.close(identifier) }
            }
            delivered.removeAll { identifiers?.contains($0.identifier) ?? true }
        }
    }

    public func activated(_ identifier: String, action: String?) {
        guard let index = delivered.firstIndex(where: { $0.identifier == identifier }) else { return }
        shown.remove(identifier)
        chosen(delivered.remove(at: index).notification, action)
    }

    // MARK: Events

    /// Looks for events for as long as something is shown or asked.
    private func pump() {
        guard !isPumping else { return }
        isPumping = true
        queue.asyncAfter(deadline: .now() + interval) { [self] in
            isPumping = false
            guard !shown.isEmpty || !waiting.isEmpty else { return }
            backend.pump()
            pump()
        }
    }
}
