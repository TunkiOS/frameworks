import Dispatch
import Foundation
import Testing
import UserNotificationsPrivate

private var utc: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    return calendar
}

@Test func times() {
    let start = Date(timeIntervalSinceReferenceDate: 3600 * 10)
    #expect(Trigger.interval(5, repeats: false).next(after: start) == start.addingTimeInterval(5))
    #expect(Trigger.calendar(DateComponents(hour: 8), repeats: true).next(after: start, calendar: utc) == Date(timeIntervalSinceReferenceDate: 3600 * 32))
    #expect(Trigger.calendar(DateComponents(year: 2000), repeats: false).next(after: start, calendar: utc) == nil)
    let zone = DateComponents(timeZone: TimeZone(secondsFromGMT: 3600), hour: 12)
    #expect(Trigger.calendar(zone, repeats: false).next(after: start, calendar: utc) == Date(timeIntervalSinceReferenceDate: 3600 * 11))
    #expect(Trigger.push.next(after: start) == nil && !Trigger.push.repeats && Trigger.interval(60, repeats: true).repeats)
}

@Test func attachments() {
    #expect(AttachmentType.type(hint: nil, extension: "PNG") == "public.png" && AttachmentType.type(hint: nil, extension: "txt") == nil)
    #expect(AttachmentType.type(hint: "public.jpeg", extension: "txt") == "public.jpeg" && AttachmentType.type(hint: "public.text", extension: "png") == nil)
    #expect(Notice.body(["", "a", "b"]) == "a\nb" && Notice.body([""]) == "")
}

private final class Screen: NotificationBackend {
    weak var events: NotificationEvents?
    var answer = NotificationPermission.allowed, current = NotificationPermission.notDetermined
    var log: [String] = [], choice: (String, String?)?
    func permission() -> NotificationPermission { current }
    func requestPermission() -> Bool { log.append("ask"); return true }
    func show(_ notice: Notice) -> Bool { log.append("show \(notice.identifier) \(notice.title)"); return true }
    func close(_ identifier: String) { log.append("close \(identifier)") }
    func pump() {
        if current == .notDetermined { current = answer; events?.permissionChanged() }
        if let (identifier, action) = choice { choice = nil; events?.activated(identifier, action: action) }
    }
}

private typealias Service = NotificationService<String, String>

/// What a call answers.
private func answer<T>(_ call: (@escaping (T) -> Void) -> Void) -> T {
    let done = DispatchSemaphore(value: 0)
    var result: T?
    call { result = $0; done.signal() }
    done.wait()
    return result!
}

@Test func permissions() {
    let screen = Screen()
    let service = Service(backend: screen, interval: 0.01, due: { _ in }, chosen: { _, _ in })
    #expect(answer(service.permission) == .notDetermined)
    #expect(answer { service.add("r", identifier: "a", trigger: nil, $0) } == .notAllowed)
    #expect(answer(service.requestPermission) && answer(service.requestPermission) && screen.log == ["ask"])
    #expect(answer(service.permission) == .allowed)
    let refused = Screen()
    refused.answer = .denied
    #expect(!answer(Service(backend: refused, interval: 0.01, due: { _ in }, chosen: { _, _ in }).requestPermission))
}

@Test func deliveries() {
    let screen = Screen(), due = DispatchSemaphore(value: 0), picked = DispatchSemaphore(value: 0)
    screen.current = .allowed
    var log: [String] = []
    let service = Service(backend: screen, interval: 0.01, due: { log.append($0); due.signal() }, chosen: { log.append("\($0) \($1 ?? "-")"); picked.signal() })
    #expect(answer { service.add("now", identifier: "a", trigger: nil, $0) } == nil)
    due.wait()
    #expect(answer { service.add("never", identifier: "a", trigger: .calendar(DateComponents(year: 2000), repeats: false), $0) } == .noDate)
    // A request takes the place of one with its identifier, and a removed one never comes.
    for (request, identifier, seconds) in [("old", "b", 0.05), ("removed", "c", 0.05), ("late", "d", 60), ("new", "b", 0.05)] {
        #expect(answer { service.add(request, identifier: identifier, trigger: .interval(seconds, repeats: false), $0) } == nil)
    }
    service.removePending(["c"])
    #expect(answer(service.pending) == ["late", "new"])
    due.wait()
    #expect(answer(service.pending) == ["late"] && log == ["now", "new"])
    service.removePending(nil)
    #expect(answer(service.pending) == [])

    #expect(answer { service.add("again", identifier: "e", trigger: .interval(0.02, repeats: true), $0) } == nil)
    due.wait()
    due.wait()
    #expect(answer(service.pending) == ["again"])
    service.removePending(["e"])
    _ = answer(service.pending)
    log = []

    service.deliver("one", Notice(identifier: "1", title: "t", body: ""))
    service.deliver("two", Notice(identifier: "2", title: "t", body: ""))
    service.deliver("one!", Notice(identifier: "1", title: "u", body: ""))
    #expect(answer(service.delivered) == ["two", "one!"])
    service.permission { _ in screen.choice = ("1", "reply") }
    picked.wait()
    #expect(log == ["one! reply"] && answer(service.delivered) == ["two"])
    service.removeDelivered(["1", "2"])
    #expect(answer(service.delivered) == [] && screen.log == ["show 1 t", "show 2 t", "show 1 u", "close 2"])
}
