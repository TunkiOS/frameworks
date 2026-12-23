import Foundation
import SystemConfigurationPrivate

/// Something in preferences that has an identifier. It has nothing else of its own, so that two objects for the same thing always agree.
class ConfigurationPart: ConfigurationObject {
    let preferences: Preferences, identifier: NSString
    var key: String { identifier as String }
    fileprivate init(_ preferences: Preferences, _ identifier: String) { (self.preferences, self.identifier) = (preferences, identifier as NSString) }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? ConfigurationPart, Swift.type(of: self) == Swift.type(of: other) else { return false }
        return preferences === other.preferences && identifier == other.identifier
    }
    override var hash: Int { identifier.hash }
    override var description: String { "<\(Self.type == ObjectType.set ? "SCNetworkSet" : Self.type == ObjectType.service ? "SCNetworkService" : "SCNetworkProtocol") \(Unmanaged.passUnretained(self).toOpaque())> {id = \(identifier)}" }

    /// Gives out a string that the preferences keep.
    fileprivate func lend(_ name: String, _ value: StoreValue?) -> Unmanaged<AnyObject>? { value.flatMap { preferences.lend($0, as: "\(Self.type) \(identifier) \(name)") } }
}

final class SetObject: ConfigurationPart {
    override class var type: CFTypeID { ObjectType.set }
}

final class ServiceObject: ConfigurationPart {
    override class var type: CFTypeID { ObjectType.service }
    /// The interface, which the object keeps even if the service is removed.
    lazy var interface: InterfaceObject? = {
        guard let remembered = preferences.read({ $0.interface(ofService: key) }) else { return nil }
        // The machine knows more of it than the preferences, if it has it.
        return InterfaceObject.all().first { $0.device?.device == remembered.device } ?? InterfaceObject(remembered)
    }()
}

final class ProtocolObject: ConfigurationPart {
    override class var type: CFTypeID { ObjectType.networkProtocol }
    let service: ServiceObject
    fileprivate init(_ service: ServiceObject, _ kind: String) {
        self.service = service
        super.init(service.preferences, kind)
    }
    override func isEqual(_ object: Any?) -> Bool { super.isEqual(object) && service == (object as? ProtocolObject)?.service }
}

private func part<Part: ConfigurationPart>(_ reference: AnyObject?, as _: Part.Type = Part.self) throws -> Part {
    guard let part = reference as? Part else { throw Failure(.invalidArgument) }
    return part
}
private func required<Value>(_ value: Value?) throws -> Value {
    guard let value else { throw Failure(.noKey) }
    return value
}

// MARK: Sets

@_cdecl("SCNetworkSetCopyAll")
public func setCopyAll(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let preferences = try preferences(reference)
        return preferences.read(\.sets).map { SetObject(preferences, $0) } as NSArray
    })
}

@_cdecl("SCNetworkSetCopyCurrent")
public func setCopyCurrent(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let preferences = try preferences(reference)
        return SetObject(preferences, try required(preferences.read(\.currentSet)))
    })
}

@_cdecl("SCNetworkSetCopy")
public func setCopy(_ reference: AnyObject?, _ identifier: CFString) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let preferences = try preferences(reference), identifier = identifier as String
        guard preferences.read({ $0.hasSet(identifier) }) else { throw Failure(.noKey) }
        return SetObject(preferences, identifier)
    })
}

@_cdecl("SCNetworkSetCreate")
public func setCreate(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let preferences = try preferences(reference), identifier = UUID().uuidString
        try preferences.change { try $0.addSet(identifier) }
        return SetObject(preferences, identifier)
    })
}

private func change(set reference: AnyObject?, _ body: (inout PreferenceTree, String) throws -> Void) -> Bool {
    succeeds {
        let set: SetObject = try part(reference)
        try set.preferences.change { try body(&$0, set.key) }
    }
}
private func read<Result>(set reference: AnyObject?, _ body: (SetObject, PreferenceTree) throws -> Result) -> Result? {
    attempt {
        let set: SetObject = try part(reference)
        return try set.preferences.read { try body(set, $0) }
    }
}

@_cdecl("SCNetworkSetGetSetID") public func setIdentifier(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { borrowed(attempt { try part(reference, as: SetObject.self) }?.identifier) }
@_cdecl("SCNetworkSetGetName") public func setName(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { read(set: reference) { $0.lend("name", $1.name(ofSet: $0.key).map(StoreValue.string)) } ?? nil }
@_cdecl("SCNetworkSetGetServiceOrder")
public func setOrder(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { read(set: reference) { $0.lend("order", $1.serviceOrder(ofSet: $0.key).map(StoreValue.strings)) } ?? nil }
@_cdecl("SCNetworkSetCopyServices")
public func setCopyServices(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(read(set: reference) { set, tree in tree.services(ofSet: set.key).map { ServiceObject(set.preferences, $0) } as NSArray })
}
@_cdecl("SCNetworkSetContainsInterface")
public func setContains(_ reference: AnyObject?, _ interface: AnyObject?) -> Bool {
    read(set: reference) { set, tree in ((interface as? InterfaceObject)?.device?.device).map { tree.set(set.key, containsDevice: $0) } ?? false } ?? false
}

@_cdecl("SCNetworkSetSetName") public func setSetName(_ reference: AnyObject?, _ name: CFString?) -> Bool { change(set: reference) { try $0.setName(name as String?, ofSet: $1) } }
@_cdecl("SCNetworkSetSetCurrent") public func setSetCurrent(_ reference: AnyObject?) -> Bool { change(set: reference) { try $0.makeCurrent(set: $1) } }
@_cdecl("SCNetworkSetSetServiceOrder")
public func setSetOrder(_ reference: AnyObject?, _ order: CFArray) -> Bool { change(set: reference) { try $0.setServiceOrder((order as NSArray).compactMap { $0 as? String }, ofSet: $1) } }
@_cdecl("SCNetworkSetRemove") public func setRemove(_ reference: AnyObject?) -> Bool { change(set: reference) { try $0.remove(set: $1) } }
@_cdecl("SCNetworkSetAddService")
public func setAdd(_ reference: AnyObject?, _ service: AnyObject?) -> Bool { change(set: reference) { try $0.add(service: try part(service, as: ServiceObject.self).key, toSet: $1) } }
@_cdecl("SCNetworkSetRemoveService")
public func setRemove(_ reference: AnyObject?, _ service: AnyObject?) -> Bool { change(set: reference) { try $0.remove(service: try part(service, as: ServiceObject.self).key, fromSet: $1) } }

// MARK: Services

@_cdecl("SCNetworkServiceCopyAll")
public func serviceCopyAll(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let preferences = try preferences(reference)
        return preferences.read(\.services).map { ServiceObject(preferences, $0) } as NSArray
    })
}

@_cdecl("SCNetworkServiceCopy")
public func serviceCopy(_ reference: AnyObject?, _ identifier: CFString) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let preferences = try preferences(reference), identifier = identifier as String
        guard preferences.read({ $0.hasService(identifier) }) else { throw Failure(.noKey) }
        return ServiceObject(preferences, identifier)
    })
}

@_cdecl("SCNetworkServiceCreate")
public func serviceCreate(_ reference: AnyObject?, _ interface: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        // A service of a layer would need the layer's own configuration.
        guard let device = (interface as? InterfaceObject)?.device else { throw Failure(.invalidArgument) }
        let preferences = try preferences(reference), identifier = UUID().uuidString
        try preferences.change { try $0.addService(identifier, on: device) }
        let service = ServiceObject(preferences, identifier)
        _ = service.interface
        return service
    })
}

private func change(service reference: AnyObject?, _ body: (inout PreferenceTree, String) throws -> Void) -> Bool {
    succeeds {
        let service: ServiceObject = try part(reference)
        // It is read before it could be gone.
        _ = service.interface
        try service.preferences.change { try body(&$0, service.key) }
    }
}

@_cdecl("SCNetworkServiceGetServiceID") public func serviceIdentifier(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { borrowed(attempt { try part(reference, as: ServiceObject.self) }?.identifier) }
@_cdecl("SCNetworkServiceGetInterface") public func serviceInterface(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { borrowed(attempt { try part(reference, as: ServiceObject.self) }?.interface) }

@_cdecl("SCNetworkServiceGetName")
public func serviceName(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let service = attempt({ try part(reference, as: ServiceObject.self) }) else { return nil }
    return service.lend("name", (service.preferences.read { $0.name(ofService: service.key) } ?? service.interface?.displayName as String?).map(StoreValue.string))
}

@_cdecl("SCNetworkServiceGetEnabled")
public func serviceIsEnabled(_ reference: AnyObject?) -> Bool {
    attempt { try part(reference, as: ServiceObject.self) }.map { service in service.preferences.read { $0.isEnabled(service: service.key) } } ?? false
}

@_cdecl("SCNetworkServiceSetName") public func serviceSetName(_ reference: AnyObject?, _ name: CFString?) -> Bool { change(service: reference) { try $0.setName(name as String?, ofService: $1) } }
@_cdecl("SCNetworkServiceSetEnabled") public func serviceSetEnabled(_ reference: AnyObject?, _ isEnabled: Bool) -> Bool { change(service: reference) { try $0.setEnabled(isEnabled, service: $1) } }
@_cdecl("SCNetworkServiceRemove") public func serviceRemove(_ reference: AnyObject?) -> Bool { change(service: reference) { try $0.remove(service: $1) } }
@_cdecl("SCNetworkServiceEstablishDefaultConfiguration")
public func serviceEstablishDefaults(_ reference: AnyObject?) -> Bool { change(service: reference) { try $0.addDefaultProtocols(toService: $1) } }
@_cdecl("SCNetworkServiceAddProtocolType")
public func serviceAddProtocol(_ reference: AnyObject?, _ type: CFString) -> Bool { change(service: reference) { try $0.addProtocol(type as String, toService: $1) } }
@_cdecl("SCNetworkServiceRemoveProtocolType")
public func serviceRemoveProtocol(_ reference: AnyObject?, _ type: CFString) -> Bool { change(service: reference) { try $0.removeProtocol(type as String, fromService: $1) } }

@_cdecl("SCNetworkServiceCopyProtocols")
public func serviceCopyProtocols(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let service: ServiceObject = try part(reference)
        guard let types = service.preferences.read({ $0.protocols(ofService: service.key) }) else { throw Failure(.failed) }
        return types.map { ProtocolObject(service, $0) } as NSArray
    })
}

@_cdecl("SCNetworkServiceCopyProtocol")
public func serviceCopyProtocol(_ reference: AnyObject?, _ type: CFString) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let service: ServiceObject = try part(reference), type = type as String
        guard service.preferences.read({ $0.protocols(ofService: service.key) })?.contains(type) == true else { throw Failure(.noKey) }
        return ProtocolObject(service, type)
    })
}

// MARK: Protocols

private func change(protocol reference: AnyObject?, _ body: (inout PreferenceTree, String, String) throws -> Void) -> Bool {
    succeeds {
        let found: ProtocolObject = try part(reference)
        try found.preferences.change { try body(&$0, found.key, found.service.key) }
    }
}

@_cdecl("SCNetworkProtocolGetProtocolType") public func protocolKind(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { borrowed(attempt { try part(reference, as: ProtocolObject.self) }?.identifier) }

@_cdecl("SCNetworkProtocolGetConfiguration")
public func protocolConfiguration(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let found = attempt({ try part(reference, as: ProtocolObject.self) }) else { return nil }
    return found.lend("configuration of \(found.service.key)", found.preferences.read { $0.configuration(of: found.key, inService: found.service.key) }.map(StoreValue.dictionary))
}

@_cdecl("SCNetworkProtocolGetEnabled")
public func protocolIsEnabled(_ reference: AnyObject?) -> Bool {
    attempt { try part(reference, as: ProtocolObject.self) }.map { found in found.preferences.read { $0.isEnabled(found.key, inService: found.service.key) } } ?? false
}

@_cdecl("SCNetworkProtocolSetConfiguration")
public func protocolSetConfiguration(_ reference: AnyObject?, _ configuration: CFDictionary?) -> Bool {
    change(protocol: reference) { try $0.configure($1, inService: $2, with: (configuration as NSDictionary?).map(StoreDictionary.init) ?? [:]) }
}

@_cdecl("SCNetworkProtocolSetEnabled")
public func protocolSetEnabled(_ reference: AnyObject?, _ isEnabled: Bool) -> Bool { change(protocol: reference) { try $0.setEnabled(isEnabled, $1, inService: $2) } }
