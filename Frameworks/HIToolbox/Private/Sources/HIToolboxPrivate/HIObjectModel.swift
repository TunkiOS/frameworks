import Foundation
import GraphiteCore
import GraphiteEvents
import GraphiteViews

// HIObject's class model, apart from Core Foundation and C calling
// conventions: classes registered over one another, objects made of them,
// the instance data each class keeps for an object, and delegates. The C
// interface wraps each object in a Core Foundation instance and supplies the
// calls into a program's handlers.

/// HIObject's result codes.
public enum HIObjectStatus {
    public static let parameter: Int32 = -50
    public static let notHandled: Int32 = -9874
    public static let classExists: Int32 = -22080
    public static let classHasInstances: Int32 = -22081
    public static let classHasSubclasses: Int32 = -22082
    public static let classIsAbstract: Int32 = -22083
    public static let cannotSubclassSingleton: Int32 = -22084
    public static let delegateAlreadyExists: Int32 = -22090
    public static let delegateNotFound: Int32 = -22091
}

/// A nonzero OSStatus, as a failure.
public struct ToolboxStatus: Error, Equatable {
    public let status: Int32

    public init(_ status: Int32) { self.status = status }
}

/// The event class and kinds HIObject sends.
public enum HIObjectEvent {
    public static let eventClass: GraphiteCore.FourCharCode = "hiob"
    public static let construct = EventType(eventClass: eventClass, kind: 1)
    public static let initialize = EventType(eventClass: eventClass, kind: 2)
    public static let destruct = EventType(eventClass: eventClass, kind: 3)
    public static let printDebugInfo = EventType(eventClass: eventClass, kind: 5)
    public static let encode = EventType(eventClass: eventClass, kind: 6)
    public static let createdFromArchive = EventType(eventClass: eventClass, kind: 7)
    /// kEventParamHIArchive.
    public static let archiveParameter: GraphiteCore.FourCharCode = "hiac"
    /// kEventParamDecodingForEditor.
    public static let editorParameter: GraphiteCore.FourCharCode = "defe"
    /// typeCFTypeRef.
    public static let coreFoundationType: GraphiteCore.FourCharCode = "cfty"
    /// typeBoolean.
    public static let booleanType: GraphiteCore.FourCharCode = "bool"
    /// kEventParamHIObjectInstance.
    public static let instanceParameter: GraphiteCore.FourCharCode = "hioi"
    /// typeHIObjectRef.
    public static let objectType: GraphiteCore.FourCharCode = "hiob"
    /// typeVoidPtr.
    public static let pointerType: GraphiteCore.FourCharCode = "void"
}

/// What a class registered with a handler runs. The host makes the calls,
/// since they go into a program's code.
public struct HIObjectClassHandler {
    /// The events the handler takes once an object is constructed.
    public let types: Set<EventType>
    /// Calls the handler directly, outside any handler chain, with the
    /// construct event; returns its status.
    public let construct: (EventReference) -> Int32
    /// Installs the handler on an object's target, with the instance data
    /// the class keeps for the object as its user data.
    public let install: (EventDispatchTarget, UInt) -> Void
    /// The user data given when the class was registered, which the
    /// handler gets when construction leaves no instance data.
    public let constructData: UInt
    /// Calls the handler alone with an event and its user data; the base of
    /// every class handles what it passes on.
    public let call: ((EventReference, UInt) -> EventHandlingResult)?
    /// Runs once every class has constructed its part of an object, before
    /// the object is initialized; the status stops it.
    public let constructed: ((HIObjectInstance) -> Int32)?

    public init(types: Set<EventType>, constructData: UInt, construct: @escaping (EventReference) -> Int32,
                call: ((EventReference, UInt) -> EventHandlingResult)? = nil,
                constructed: ((HIObjectInstance) -> Int32)? = nil, install: @escaping (EventDispatchTarget, UInt) -> Void) {
        self.call = call
        self.constructed = constructed
        self.types = types
        self.constructData = constructData
        self.construct = construct
        self.install = install
    }
}

/// A registered class, the HIObjectClassRef a program holds.
public final class HIObjectClassRecord {
    public let type: ObjectClass<HIObjectClassHandler>
    /// kHIClassOptionSingleton: one object, made on the first request.
    public let isSingleton: Bool
    /// The singleton's object, once made. The class keeps a reference to it.
    public var sharedInstance: HIObjectInstance?

    init(type: ObjectClass<HIObjectClassHandler>, isSingleton: Bool) {
        self.type = type
        self.isSingleton = isSingleton
    }

    public var identifier: String { type.identifier }
}

/// The classes a program has registered, by their identifiers.
public final class HIObjectClassRegistry: @unchecked Sendable {
    public static let shared = HIObjectClassRegistry()

    /// kHIClassOptionSingleton, the only option there is.
    public static let singletonOption: UInt32 = 1

    private let lock = NSRecursiveLock()
    private var classes = ObjectClasses<HIObjectClassHandler>()
    private var records: [String: HIObjectClassRecord] = [:]

    public init() {}

    public subscript(_ identifier: String) -> HIObjectClassRecord? {
        lock.lock()
        defer { lock.unlock() }
        return records[identifier]
    }

    /// HIObjectRegisterSubclass. A class with a handler has to take both the
    /// construct and the destruct event; one without is abstract.
    public func register(_ identifier: String, base: String?, options: UInt32,
                         handler: HIObjectClassHandler?) -> Result<HIObjectClassRecord, ToolboxStatus> {
        lock.lock()
        defer { lock.unlock() }
        guard options & ~Self.singletonOption == 0 else { return .failure(ToolboxStatus(HIObjectStatus.parameter)) }
        if let handler, !handler.types.isSuperset(of: [HIObjectEvent.construct, HIObjectEvent.destruct]) {
            return .failure(ToolboxStatus(HIObjectStatus.parameter))
        }
        if let base, records[base]?.isSingleton == true { return .failure(ToolboxStatus(HIObjectStatus.cannotSubclassSingleton)) }
        do {
            let type = try classes.register(identifier, base: base, handler: handler, constructs: true)
            let record = HIObjectClassRecord(type: type, isSingleton: options & Self.singletonOption != 0)
            records[identifier] = record
            return .success(record)
        } catch {
            return .failure(ToolboxStatus(error.rawValue))
        }
    }

    /// HIObjectUnregisterClass: not while it has objects or subclasses.
    public func unregister(_ record: HIObjectClassRecord) -> Int32 {
        lock.lock()
        defer { lock.unlock() }
        guard records[record.identifier] === record else { return HIObjectStatus.parameter }
        // Subclasses are reported ahead of objects, as the system does.
        if records.values.contains(where: { $0.type.base === record.type }) { return HIObjectStatus.classHasSubclasses }
        do {
            try classes.unregister(record.type)
        } catch {
            return error.rawValue
        }
        records[record.identifier] = nil
        return 0
    }

    /// The registered class at an address, for validating an
    /// HIObjectClassRef without following it.
    public func record(at address: UInt) -> HIObjectClassRecord? {
        lock.lock()
        defer { lock.unlock() }
        return records.values.first { UInt(bitPattern: Unmanaged.passUnretained($0).toOpaque()) == address }
    }
}

/// An HIObject: its class, its event target, what each of its classes keeps
/// for it, and its delegates.
public final class HIObjectInstance {
    /// The address of the Core Foundation instance that stands for it.
    public let address: UInt
    public let target: EventDispatchTarget
    /// None for the Toolbox's own objects that belong to no class.
    public let classIdentifier: String?
    public let objectClass: HIObjectClassRecord?
    public var isArchivingIgnored = true
    public var isAccessibilityIgnored = false
    /// The dictionary an archive keeps for the object beside what it encodes
    /// itself, by its address; the host retains it.
    public var customArchiveData: UInt = 0

    private var dataByClass: [String: UInt] = [:]
    /// What each class's handler gets as its user data.
    private var userData: [String: UInt] = [:]
    private var before: [HIObjectInstance] = []
    private var after: [HIObjectInstance] = []

    private static let lock = NSRecursiveLock()
    nonisolated(unsafe) private static var instances: [UInt: HIObjectInstance] = [:]

    /// Makes the model for a new Core Foundation instance at an address.
    /// The Toolbox's own objects, which belong to no class, own a target
    /// that exists already.
    public init(address: UInt, objectClass: HIObjectClassRecord?, classIdentifier: String? = nil,
                target: EventDispatchTarget = EventDispatchTarget()) {
        self.address = address
        self.objectClass = objectClass
        self.classIdentifier = objectClass?.identifier ?? classIdentifier
        self.target = target
        target.object = self
        Self.lock.lock()
        Self.instances[address] = self
        Self.lock.unlock()
        guard let objectClass else { return }
        // The base of every class: it has nothing to initialize or encode, so
        // a handler that passes either event on succeeds.
        _ = target.install(key: EventHandlerKey(procedure: 0, userData: address), types: [HIObjectEvent.initialize, HIObjectEvent.encode]) { _, _ in
            .handled
        }
        objectClass.type.addInstance()
    }

    /// The object at an address, if it is one.
    public static func at(_ address: UInt) -> HIObjectInstance? {
        lock.lock()
        defer { lock.unlock() }
        return instances[address]
    }

    /// The object a target belongs to.
    public static func owning(_ target: EventDispatchTarget) -> HIObjectInstance? { target.object }

    /// HIObjectIsOfClass: its class is the one named or comes from it.
    public func isOfClass(_ identifier: String) -> Bool { objectClass?.type.isKind(of: identifier) ?? false }

    /// HIObjectDynamicCast: what the class named keeps for the object, if
    /// the object is of it.
    public func instanceData(for identifier: String) -> UInt? { dataByClass[identifier] }

    // MARK: Construction

    /// Each class with a handler, from the base down, is called directly
    /// with the construct event naming the object; the instance data it
    /// leaves in the event becomes the user data of its handler, which is
    /// then installed on the object's target. The first failure stops it.
    public func construct(makeEvent: () -> EventReference) -> Int32 {
        guard let objectClass else { return 0 }
        for type in objectClass.type.lineage {
            guard let handler = type.handler else { continue }
            let event = makeEvent()
            event.setParameter(HIObjectEvent.instanceParameter, type: HIObjectEvent.objectType,
                               bytes: withUnsafeBytes(of: address) { Array($0) })
            let status = handler.construct(event)
            guard status == 0 else { return status }
            var userData = handler.constructData
            if let parameter = event.event.parameter(HIObjectEvent.instanceParameter), parameter.type == HIObjectEvent.pointerType,
               parameter.bytes.count == MemoryLayout<UInt>.size {
                let data = parameter.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
                dataByClass[type.identifier] = data
                userData = data
            }
            self.userData[type.identifier] = userData
            handler.install(target, userData)
        }
        for type in objectClass.type.lineage {
            if let status = type.handler?.constructed?(self), status != 0 { return status }
        }
        return 0
    }

    /// Sends an event to the handler of each class that takes it, alone, from
    /// the base down, with `then` given what each left. The first failure
    /// stops it.
    public func sendToClasses(_ type: EventType, makeEvent: () -> EventReference, then: (EventReference) -> Void) -> Int32 {
        for each in objectClass?.type.lineage ?? [] {
            guard let handler = each.handler, handler.types.contains(type), let call = handler.call else { continue }
            let event = makeEvent()
            if case .error(let status) = call(event, userData[each.identifier] ?? 0) { return status }
            then(event)
        }
        return 0
    }

    /// Sends the initialize event through the object's handlers, the most
    /// derived class first.
    public func initialize(with event: EventReference) -> Int32 {
        switch target.send(event) {
        case .handled, .notHandled: return 0
        case .error(let status): return status
        }
    }

    /// The object is going away. Delegates after it are removed first and
    /// never see the destruct event; the object's handlers and the
    /// delegates before it all get it; then those are removed too.
    /// Returns the delegates removed, one entry for each place, for the
    /// host to release.
    public func destroy(makeEvent: () -> EventReference) -> [HIObjectInstance] {
        var removed = after
        after = []
        _ = target.send(makeEvent(), toAllHandlers: true)
        removed += before
        before = []
        objectClass?.type.removeInstance()
        Self.lock.lock()
        Self.instances[address] = nil
        Self.lock.unlock()
        return removed
    }

    // MARK: Delegates

    /// The targets of its delegates, in the order they see its events.
    var delegateTargets: ([EventDispatchTarget], [EventDispatchTarget]) {
        (before.map(\.target), after.map(\.target))
    }

    /// The delegates at a position, in the order they see events.
    public func delegates(at position: DelegatePosition) -> [HIObjectInstance] {
        position == .before ? before : after
    }

    /// HIObjectAddDelegate. One added before goes ahead of those already
    /// before; one added after goes behind those already after. A delegate
    /// is at each position once at most.
    public func addDelegate(_ delegate: HIObjectInstance, at position: DelegatePosition) -> Int32 {
        guard delegate !== self else { return HIObjectStatus.parameter }
        switch position {
        case .before:
            guard !before.contains(where: { $0 === delegate }) else { return HIObjectStatus.delegateAlreadyExists }
            before.insert(delegate, at: 0)
        case .after:
            guard !after.contains(where: { $0 === delegate }) else { return HIObjectStatus.delegateAlreadyExists }
            after.append(delegate)
        }
        return 0
    }

    /// HIObjectRemoveDelegate, from one position or, with none, from both.
    /// Returns how many places it was removed from.
    public func removeDelegate(_ delegate: HIObjectInstance, at position: DelegatePosition?) -> Int {
        var count = 0
        if position != .after, let index = before.firstIndex(where: { $0 === delegate }) {
            before.remove(at: index)
            count += 1
        }
        if position != .before, let index = after.firstIndex(where: { $0 === delegate }) {
            after.remove(at: index)
            count += 1
        }
        return count
    }
}
