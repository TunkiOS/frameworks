import Foundation
import MobileTimerPrivate
import ToneLibrary

/// Plays the sounds of what is over, on the main thread.
private final class Ringer: @unchecked Sendable {
    static let shared = Ringer()
    private var alerts: [UUID: TLAlert] = [:]

    func ring(_ sound: SoundRecord?, as type: TLAlertType, id: UUID) {
        DispatchQueue.main.async { [self] in
            guard alerts[id] == nil, sound?.tone != "<none>" else { return }
            let configuration = TLAlertConfiguration(type: type)
            configuration.toneIdentifier = sound?.tone
            configuration.shouldRepeat = true
            if let volume = sound?.volume { configuration.audioVolume = Float(volume) }
            alerts[id] = TLAlert.alert(with: configuration)
            alerts[id]?.play()
        }
    }
    func stop(_ id: UUID) { DispatchQueue.main.async { [self] in alerts.removeValue(forKey: id)?.stop() } }
}

/// What the timers and the alarms have in common: they are saved, they are due at some time, and then they ring.
protocol Ringing: Codable, Sendable {
    static var alertType: TLAlertType { get }
    var id: UUID { get }
    var sound: SoundRecord? { get }
    var isFiring: Bool { get }
    /// `previous` is when it had to go off before, if this is because it did.
    func due(after previous: Date?, now: Date) -> Date?
    mutating func fire(now: Date)
}
extension TimerRecord: Ringing {
    static var alertType: TLAlertType { .timer }
    func due(after previous: Date?, now: Date) -> Date? { course.end }
}
extension AlarmRecord: Ringing {
    static var alertType: TLAlertType { .alarm }
    func due(after previous: Date?, now: Date) -> Date? { next(afterDue: previous, now: now, calendar: .current) }
}

/// Keeps timers or alarms for all managers of the program, in its preferences.
final class Keeper<Record: Ringing>: @unchecked Sendable {
    /// The names of the notifications about them.
    struct Names {
        var fired, firingChanged, dismissed, nextChanged, changed: Notification.Name
        var records, next: String
    }
    private let key: String
    private let names: Names
    /// Makes the object that programs see.
    private let object: (Record) -> AnyObject
    private let lock = NSRecursiveLock()
    private var agenda: Agenda<Record>
    private let managers = NSHashTable<AnyObject>.weakObjects()
    private var wakeUp: Timer?

    init(key: String, names: Names, object: @escaping (Record) -> AnyObject) {
        (self.key, self.names, self.object) = (key, names, object)
        agenda = UserDefaults.standard.data(forKey: key).flatMap { try? PropertyListDecoder().decode(Agenda<Record>.self, from: $0) } ?? Agenda()
        for record in agenda.items where record.isFiring { Ringer.shared.ring(record.sound, as: Record.alertType, id: record.id) }
        schedule()
    }

    func add(manager: AnyObject) { lock.withLock { managers.add(manager) } }
    func post(_ name: Notification.Name, _ info: [String: Any]) {
        for manager in lock.withLock({ managers.allObjects }) { NotificationCenter.default.post(name: name, object: manager, userInfo: info) }
    }
    private func post(_ name: Notification.Name, _ records: [Record]) { post(name, [names.records: records.map(object)]) }

    var records: [Record] { lock.withLock { agenda.items } }
    subscript(id: UUID) -> Record? { lock.withLock { agenda[id] } }
    /// Those that are due after a date, the first one first.
    func upcoming(after date: Date) -> [Record] {
        records.compactMap { record in record.due(after: nil, now: date).map { ($0, record) } }.sorted { $0.0 < $1.0 }.map(\.1)
    }

    /// Changes something, saves it, and tells if another one is next.
    private func change<Result>(_ body: (inout Agenda<Record>) -> Result) -> Result {
        lock.lock()
        let before = agenda.nextDue
        let result = body(&agenda)
        let isNextAnother = agenda.nextDue != before
        UserDefaults.standard.set(try? PropertyListEncoder().encode(agenda), forKey: key)
        lock.unlock()
        schedule()
        if isNextAnother { post(names.nextChanged, upcoming(after: .now).first.map { [names.next: object($0)] } ?? [:]) }
        return result
    }
    /// Adds one or replaces the one with its identifier. Says whether it is new.
    func put(_ record: Record) -> Bool {
        let isNew = change { $0.put(record, id: record.id, due: record.due(after: nil, now: .now)) }
        if !record.isFiring { Ringer.shared.stop(record.id) }
        return isNew
    }
    func remove(_ id: UUID) -> Record? {
        Ringer.shared.stop(id)
        return change { $0.remove(id) }
    }
    /// Changes one that rings, or waits to, so that it is quiet.
    func quiet(_ id: UUID, _ change: (inout Record) -> Bool) -> Record? {
        guard var record = self[id], change(&record) else { return nil }
        _ = put(record)
        return record
    }
    func postDismissed(_ record: Record) {
        post(names.dismissed, [record])
        post(names.firingChanged, [record])
    }

    private func schedule() {
        DispatchQueue.main.async { [self] in
            wakeUp?.invalidate()
            wakeUp = lock.withLock { agenda.nextDue }.map { due in
                let timer = Timer(fire: due, interval: 0, repeats: false) { [weak self] _ in self?.fire() }
                RunLoop.main.add(timer, forMode: .common)
                return timer
            }
        }
    }
    private func fire() {
        let now = Date.now
        let fired = change { agenda in
            agenda.due(at: now).map { record in
                var record = record
                let due = agenda.due(of: record.id)
                record.fire(now: now)
                agenda.put(record, id: record.id, due: record.due(after: due, now: now))
                return record
            }
        }
        for record in fired { Ringer.shared.ring(record.sound, as: Record.alertType, id: record.id) }
        guard !fired.isEmpty else { return }
        for name in [names.fired, names.firingChanged, names.changed] { post(name, fired) }
    }
}
