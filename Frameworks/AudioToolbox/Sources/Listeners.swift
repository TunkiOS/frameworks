import AudioToolboxPrivate
import Foundation

/// What a program listens to: a parameter or a property of a unit, or the start or the end of a parameter's being moved.
private struct Topic: Hashable {
    let kind: UInt32, unit: UInt, id: UInt32, scope: UInt32, element: UInt32
    init(_ event: AudioUnitEvent) {
        kind = event.mEventType.rawValue
        // A parameter and a property are laid out alike.
        let place = event.mArgument.mParameter
        (unit, id, scope, element) = (UInt(bitPattern: place.mAudioUnit), place.mParameterID, place.mScope, place.mElement)
    }
    init(_ parameter: AudioUnitParameter) { self.init(AudioUnitEvent(mEventType: .parameterValueChange, mArgument: .init(mParameter: parameter))) }
    var event: AudioUnitEvent {
        let parameter = AudioUnitParameter(mAudioUnit: AudioUnit(bitPattern: unit)!, mParameterID: id, mScope: scope, mElement: element)
        return AudioUnitEvent(mEventType: AudioUnitEventType(rawValue: kind)!, mArgument: .init(mParameter: parameter))
    }
    /// All the parameters of a unit at once.
    var isAny: Bool { kind == 0 && id == .max }
}

/// Collects what happens to units and tells it now and then, so that a fast change isn't told in every step.
final class EventListener: @unchecked Sendable {
    typealias Handler = (_ object: UnsafeMutableRawPointer?, _ event: AudioUnitEvent, _ time: UInt64, _ value: Float) -> Void
    /// Where the handler is called.
    enum Place { case queue(DispatchQueue), loop(CFRunLoop, CFRunLoopMode) }
    private struct Entry { let object: UnsafeMutableRawPointer?, topic: Topic }
    private struct News { let object: UnsafeMutableRawPointer?, topic: Topic; var time: UInt64, value: Float }

    private let place: Place, interval: Double, granularity: Double, handler: Handler
    private let lock = NSLock()
    private var entries: [Entry] = [], news: [News] = [], isWaiting = false, isDisposed = false

    init(_ place: Place, interval: Float, granularity: Float, _ handler: @escaping Handler) {
        (self.place, self.interval, self.granularity, self.handler) = (place, Double(max(0, interval)), Double(max(0, granularity)), handler)
    }

    private static let propertyChanged: AudioUnitPropertyListenerProc = { context, unit, id, scope, element in
        let listener = Unmanaged<EventListener>.fromOpaque(context).takeUnretainedValue()
        let property = AudioUnitProperty(mAudioUnit: unit, mPropertyID: id, mScope: scope, mElement: element)
        listener.note(Topic(AudioUnitEvent(mEventType: .propertyChange, mArgument: .init(mProperty: property))), 0, except: nil)
    }
    private var context: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }

    fileprivate func add(_ object: UnsafeMutableRawPointer?, _ topic: Topic) throws {
        let unit = try instance(AudioComponentInstance(bitPattern: topic.unit))
        let isFirst = try lock.withLock {
            guard !entries.contains(where: { $0.object == object && $0.topic == topic }) else { throw AudioError.parameter }
            defer { entries.append(Entry(object: object, topic: topic)) }
            return !entries.contains { $0.topic.kind == 3 && $0.topic.unit == topic.unit && $0.topic.id == topic.id }
        }
        if topic.kind == 3, isFirst { try unit.addListener(topic.id, Self.propertyChanged, context) }
    }
    fileprivate func remove(_ object: UnsafeMutableRawPointer?, _ topic: Topic) throws {
        let isLast = try lock.withLock {
            guard let index = entries.firstIndex(where: { $0.object == object && $0.topic == topic }) else { throw AudioError.parameter }
            entries.remove(at: index)
            news.removeAll { $0.object == object && $0.topic == topic }
            return !entries.contains { $0.topic.kind == 3 && $0.topic.unit == topic.unit && $0.topic.id == topic.id }
        }
        if topic.kind == 3, isLast { try? instance(AudioComponentInstance(bitPattern: topic.unit)).removeListener(topic.id, Self.propertyChanged, context) }
    }
    func dispose() {
        let topics = lock.withLock { () -> [Topic] in
            defer { (entries, news, isDisposed) = ([], [], true) }
            return Array(Set(entries.map(\.topic).filter { $0.kind == 3 }))
        }
        for topic in topics { try? instance(AudioComponentInstance(bitPattern: topic.unit)).removeListener(topic.id, Self.propertyChanged, context) }
    }
    func forget(_ unit: UInt) {
        lock.withLock {
            entries.removeAll { $0.topic.unit == unit }
            news.removeAll { $0.topic.unit == unit }
        }
    }

    /// Something happened. The object that did it isn't told.
    fileprivate func note(_ topic: Topic, _ value: Float, except sender: UnsafeMutableRawPointer??) {
        let now = HostClock.now
        let wakes = lock.withLock {
            for entry in entries where topic.isAny ? entry.topic.unit == topic.unit && entry.topic.kind == 0 : entry.topic == topic {
                if let sender, entry.object == sender { continue }
                let value = topic.isAny ? currentValue(entry.topic) : value
                // A change soon after the last one takes its place.
                if let last = news.lastIndex(where: { $0.object == entry.object && $0.topic == entry.topic }), topic.kind != 1, topic.kind != 2,
                   HostClock.seconds(now &- news[last].time) < max(granularity, 1e-9) {
                    (news[last].time, news[last].value) = (now, value)
                } else { news.append(News(object: entry.object, topic: entry.topic, time: now, value: value)) }
            }
            guard !news.isEmpty, !isWaiting else { return false }
            isWaiting = true
            return true
        }
        guard wakes else { return }
        switch place {
        case .queue(let queue): queue.asyncAfter(deadline: .now() + interval) { self.tell() }
        case .loop(let loop, let mode):
            let timer = CFRunLoopTimerCreateWithHandler(nil, CFAbsoluteTimeGetCurrent() + interval, 0, 0, 0) { _ in self.tell() }
            CFRunLoopAddTimer(loop, timer, mode)
            CFRunLoopWakeUp(loop)
        }
    }
    private func tell() {
        let all = lock.withLock { () -> [News] in
            defer { (news, isWaiting) = ([], false) }
            return news
        }
        for one in all where !lock.withLock({ isDisposed }) { handler(one.object, one.topic.event, one.time, one.value) }
    }
}
private func currentValue(_ topic: Topic) -> Float { (try? instance(AudioComponentInstance(bitPattern: topic.unit)).parameter(topic.id, topic.scope, topic.element)) ?? 0 }

/// All the listeners there are.
final class ListenerCenter: @unchecked Sendable {
    static let shared = ListenerCenter()
    private let lock = NSLock()
    private var listeners: [EventListener] = []
    func add(_ listener: EventListener) { lock.withLock { listeners.append(listener) } }
    func remove(_ listener: EventListener) { lock.withLock { listeners.removeAll { $0 === listener } } }
    func forget(_ unit: ComponentInstance) { for listener in lock.withLock({ listeners }) { listener.forget(UInt(bitPattern: unit.handle)) } }

    /// Tells everyone but the object of the listener that it came from.
    fileprivate func note(_ topic: Topic, _ value: Float, from sender: EventListener?, _ object: UnsafeMutableRawPointer?) {
        for listener in lock.withLock({ listeners }) { listener.note(topic, value, except: listener === sender ? .some(object) : nil) }
    }
}

private func make(_ result: UnsafeMutablePointer<AUEventListenerRef?>?, _ place: EventListener.Place, _ interval: Float, _ granularity: Float, _ handler: EventListener.Handler?) -> OSStatus {
    status {
        guard let result, let handler else { throw AudioError.parameter }
        let listener = EventListener(place, interval: interval, granularity: granularity, handler)
        ListenerCenter.shared.add(listener)
        result.pointee = reference(listener)
    }
}
private func loop(_ loop: CFRunLoop?, _ mode: CFString?) -> EventListener.Place { .loop(loop ?? CFRunLoopGetCurrent(), mode.map { CFRunLoopMode($0) } ?? .defaultMode) }
private func listener(_ reference: AUEventListenerRef?) throws -> EventListener? { try reference.map { try object($0) } }

@_cdecl("AUListenerCreateWithDispatchQueue")
public func makeListener(_ result: UnsafeMutablePointer<AUParameterListenerRef?>?, _ interval: Float, _ queue: DispatchQueue, _ block: @escaping AUParameterListenerBlock) -> OSStatus {
    make(result, .queue(queue), interval, interval) { object, event, _, value in
        var parameter = event.mArgument.mParameter
        block(object, &parameter, value)
    }
}
@_cdecl("AUListenerCreate")
public func makeListener(_ function: AUParameterListenerProc?, _ context: UnsafeMutableRawPointer?, _ runLoop: CFRunLoop?, _ mode: CFString?, _ interval: Float,
                         _ result: UnsafeMutablePointer<AUParameterListenerRef?>?) -> OSStatus {
    make(result, loop(runLoop, mode), interval, interval, function.map { function in
        { object, event, _, value in
            var parameter = event.mArgument.mParameter
            function(context, object, &parameter, value)
        }
    })
}
@_cdecl("AUEventListenerCreateWithDispatchQueue")
public func makeEventListener(_ result: UnsafeMutablePointer<AUEventListenerRef?>?, _ interval: Float, _ granularity: Float, _ queue: DispatchQueue, _ block: @escaping AUEventListenerBlock) -> OSStatus {
    make(result, .queue(queue), interval, granularity) { object, event, time, value in
        var event = event
        block(object, &event, time, value)
    }
}
@_cdecl("AUEventListenerCreate")
public func makeEventListener(_ function: AUEventListenerProc?, _ context: UnsafeMutableRawPointer?, _ runLoop: CFRunLoop?, _ mode: CFString?, _ interval: Float, _ granularity: Float,
                              _ result: UnsafeMutablePointer<AUEventListenerRef?>?) -> OSStatus {
    make(result, loop(runLoop, mode), interval, granularity, function.map { function in
        { object, event, time, value in
            var event = event
            function(context, object, &event, time, value)
        }
    })
}
@_cdecl("AUListenerDispose")
public func disposeListener(_ listener: AUParameterListenerRef?) -> OSStatus {
    status {
        let object: EventListener = try object(listener)
        object.dispose()
        ListenerCenter.shared.remove(object)
        try dispose(listener, EventListener.self)
    }
}
@_cdecl("AUListenerAddParameter")
public func addParameter(_ listener: AUParameterListenerRef?, _ target: UnsafeMutableRawPointer?, _ parameter: UnsafePointer<AudioUnitParameter>?) -> OSStatus {
    status {
        guard let parameter else { throw AudioError.parameter }
        try (object(listener) as EventListener).add(target, Topic(parameter.pointee))
    }
}
@_cdecl("AUListenerRemoveParameter")
public func removeParameter(_ listener: AUParameterListenerRef?, _ target: UnsafeMutableRawPointer?, _ parameter: UnsafePointer<AudioUnitParameter>?) -> OSStatus {
    status {
        guard let parameter else { throw AudioError.parameter }
        try (object(listener) as EventListener).remove(target, Topic(parameter.pointee))
    }
}
@_cdecl("AUEventListenerAddEventType")
public func addEvent(_ listener: AUEventListenerRef?, _ target: UnsafeMutableRawPointer?, _ event: UnsafePointer<AudioUnitEvent>?) -> OSStatus {
    status {
        guard let event else { throw AudioError.parameter }
        try (object(listener) as EventListener).add(target, Topic(event.pointee))
    }
}
@_cdecl("AUEventListenerRemoveEventType")
public func removeEvent(_ listener: AUEventListenerRef?, _ target: UnsafeMutableRawPointer?, _ event: UnsafePointer<AudioUnitEvent>?) -> OSStatus {
    status {
        guard let event else { throw AudioError.parameter }
        try (object(listener) as EventListener).remove(target, Topic(event.pointee))
    }
}
@_cdecl("AUParameterSet")
public func setParameter(_ sender: AUParameterListenerRef?, _ target: UnsafeMutableRawPointer?, _ parameter: UnsafePointer<AudioUnitParameter>?, _ value: Float, _ offset: UInt32) -> OSStatus {
    status {
        guard let parameter = parameter?.pointee else { throw AudioError.parameter }
        try instance(parameter.mAudioUnit).setParameter(parameter.mParameterID, parameter.mScope, parameter.mElement, value, offset)
        ListenerCenter.shared.note(Topic(parameter), value, from: try listener(sender), target)
    }
}
@_cdecl("AUParameterListenerNotify")
public func notify(_ sender: AUParameterListenerRef?, _ target: UnsafeMutableRawPointer?, _ parameter: UnsafePointer<AudioUnitParameter>?) -> OSStatus {
    status {
        guard let parameter else { throw AudioError.parameter }
        let topic = Topic(parameter.pointee)
        ListenerCenter.shared.note(topic, topic.isAny ? 0 : currentValue(topic), from: try listener(sender), target)
    }
}
@_cdecl("AUEventListenerNotify")
public func notifyEvent(_ sender: AUEventListenerRef?, _ target: UnsafeMutableRawPointer?, _ event: UnsafePointer<AudioUnitEvent>?) -> OSStatus {
    status {
        guard let event else { throw AudioError.parameter }
        let topic = Topic(event.pointee)
        ListenerCenter.shared.note(topic, topic.kind == 0 && !topic.isAny ? currentValue(topic) : 0, from: try listener(sender), target)
    }
}

/// What a unit says of a parameter.
private func info(_ parameter: UnsafePointer<AudioUnitParameter>?) -> ParameterInfo? {
    guard let parameter = parameter?.pointee, let unit = try? instance(parameter.mAudioUnit) else { return nil }
    guard let info = unit.value(4, parameter.mScope, parameter.mParameterID, of: AudioUnitParameterInfo.self), info.minValue <= info.maxValue else { return nil }
    return ParameterInfo(parameter.mParameterID, "", .init(rawValue: info.unit.rawValue) ?? .generic, info.minValue...info.maxValue, info.defaultValue, scale: .init(flags: info.flags.rawValue))
}
@_cdecl("AUParameterValueFromLinear")
public func parameterValue(_ place: Float, _ parameter: UnsafePointer<AudioUnitParameter>?) -> Float { info(parameter)?.value(at: place) ?? 0 }
@_cdecl("AUParameterValueToLinear")
public func parameterPlace(_ value: Float, _ parameter: UnsafePointer<AudioUnitParameter>?) -> Float { info(parameter)?.place(of: value) ?? 0 }
@_cdecl("AUParameterFormatValue")
public func formatParameter(_ value: Double, _ parameter: UnsafePointer<AudioUnitParameter>?, _ text: UnsafeMutablePointer<CChar>?, _ digits: UInt32) -> UnsafeMutablePointer<CChar>? {
    guard let text else { return nil }
    let info = info(parameter) ?? ParameterInfo(0, "", .generic, 0...1, 0)
    let bytes = info.text(value, digits: Int(min(digits, 32))).utf8CString
    for (index, byte) in bytes.enumerated() { text[index] = byte }
    return text
}
