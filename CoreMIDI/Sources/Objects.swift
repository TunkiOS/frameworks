import Foundation

// Properties of objects, and finding objects by unique identifier.

/// The value of a property, filling in what an object has without being told: the protocol of an endpoint, and the name to show for it.
private func propertyValue(_ node: Node, _ key: String) -> Any? {
    if let value = node.properties[key] { return value }
    switch key {
    case "protocol" where node.kind.isEndpoint:
        return NSNumber(value: node.protocolID)
    case "displayName" where node.kind.isEndpoint:
        return displayName(node)
    default:
        return nil
    }
}

/// The name people should see for an endpoint: its own, led by its device's when that tells them more.
private func displayName(_ node: Node) -> String {
    let hub = Hub.shared
    let own = node.name
    guard let entity = hub.node(node.parent), let device = hub.node(entity.parent) else { return own }
    let deviceName = device.name
    if deviceName.isEmpty || own.hasPrefix(deviceName) { return own }
    return own.isEmpty ? deviceName : deviceName + " " + own
}

private func retainedObject(_ value: AnyObject) -> UnsafeRawPointer {
    UnsafeRawPointer(Unmanaged.passRetained(value).toOpaque())
}

private func readProperty<T>(_ obj: UInt32, _ key: UnsafeRawPointer?, as type: T.Type) -> (status: Int32, value: T?) {
    guard let node = Hub.shared.node(obj), let key = text(key) else { return (MIDIStatus.paramError, nil) }
    guard let stored = Hub.shared.with({ propertyValue(node, key) }) else { return (MIDIStatus.unknownProperty, nil) }
    guard let value = stored as? T else { return (MIDIStatus.wrongPropertyType, nil) }
    return (MIDIStatus.ok, value)
}

private func writeProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ value: Any) -> Int32 {
    let hub = Hub.shared
    guard let node = hub.node(obj), let name = text(key) else { return MIDIStatus.paramError }
    if name == "uniqueID", let number = value as? NSNumber, hub.uniqueIDTaken(number.int32Value, besides: node) { return MIDIStatus.idNotUnique }
    hub.with { node.properties[name] = value }
    if name == "protocol", let number = value as? NSNumber, node.kind.isEndpoint { node.protocolID = number.int32Value }
    hub.post(.propertyChanged, object: node.ref, type: node.objectType, property: name)
    return MIDIStatus.ok
}

/// Reads an integer property.
@c(MIDIObjectGetIntegerProperty)
public func objectGetIntegerProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ out: UnsafeMutablePointer<Int32>?) -> Int32 {
    let (status, value) = readProperty(obj, key, as: NSNumber.self)
    if let value { out?.pointee = value.int32Value }
    return status
}

/// Sets an integer property.
@c(MIDIObjectSetIntegerProperty)
public func objectSetIntegerProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ value: Int32) -> Int32 {
    writeProperty(obj, key, NSNumber(value: value))
}

/// Reads a string property.
@c(MIDIObjectGetStringProperty)
public func objectGetStringProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    let (status, value) = readProperty(obj, key, as: String.self)
    if let value { out?.pointee = retainedString(value) }
    return status
}

/// Sets a string property.
@c(MIDIObjectSetStringProperty)
public func objectSetStringProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> Int32 {
    guard let value = text(value) else { return MIDIStatus.paramError }
    return writeProperty(obj, key, value)
}

/// Reads a data property.
@c(MIDIObjectGetDataProperty)
public func objectGetDataProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    let (status, value) = readProperty(obj, key, as: Data.self)
    if let value { out?.pointee = retainedObject(value as NSData) }
    return status
}

/// Sets a data property.
@c(MIDIObjectSetDataProperty)
public func objectSetDataProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> Int32 {
    guard let value else { return MIDIStatus.paramError }
    let data = Unmanaged<CFData>.fromOpaque(value).takeUnretainedValue() as Data
    return writeProperty(obj, key, data)
}

/// Reads a dictionary property.
@c(MIDIObjectGetDictionaryProperty)
public func objectGetDictionaryProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    let (status, value) = readProperty(obj, key, as: NSDictionary.self)
    if let value { out?.pointee = retainedObject(value) }
    return status
}

/// Sets a dictionary property.
@c(MIDIObjectSetDictionaryProperty)
public func objectSetDictionaryProperty(_ obj: UInt32, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> Int32 {
    guard let value else { return MIDIStatus.paramError }
    let dictionary = Unmanaged<CFDictionary>.fromOpaque(value).takeUnretainedValue() as NSDictionary
    return writeProperty(obj, key, dictionary)
}

/// Removes a property; removing one that is not there is not an error.
@c(MIDIObjectRemoveProperty)
public func objectRemoveProperty(_ obj: UInt32, _ key: UnsafeRawPointer?) -> Int32 {
    guard let node = Hub.shared.node(obj), let name = text(key) else { return MIDIStatus.paramError }
    let had = Hub.shared.with { node.properties.removeValue(forKey: name) != nil }
    if had { Hub.shared.post(.propertyChanged, object: node.ref, type: node.objectType, property: name) }
    return MIDIStatus.ok
}

private func snapshot(_ node: Node, deep: Bool) -> NSDictionary {
    let hub = Hub.shared
    var result: [String: Any] = hub.with { node.properties }
    if node.kind.isEndpoint && result["protocol"] == nil { result["protocol"] = NSNumber(value: node.protocolID) }
    if deep {
        let (entities, sources, destinations) = hub.with { (node.entities, node.sources, node.destinations) }
        if node.kind == .device { result["entities"] = entities.compactMap { hub.node($0) }.map { snapshot($0, deep: true) } }
        if node.kind == .entity {
            result["sources"] = sources.compactMap { hub.node($0) }.map { snapshot($0, deep: true) }
            result["destinations"] = destinations.compactMap { hub.node($0) }.map { snapshot($0, deep: true) }
        }
    }
    return result as NSDictionary
}

/// Reads all the properties of an object as a property list, with those of the objects inside it when `deep`.
@c(MIDIObjectGetProperties)
public func objectGetProperties(_ obj: UInt32, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?, _ deep: UInt8) -> Int32 {
    guard let node = Hub.shared.node(obj), let out else { return MIDIStatus.paramError }
    out.pointee = retainedObject(snapshot(node, deep: deep != 0))
    return MIDIStatus.ok
}

/// Finds an object by its unique identifier.
@c(MIDIObjectFindByUniqueID)
public func objectFindByUniqueID(_ uniqueID: Int32, _ outObject: UnsafeMutablePointer<UInt32>?, _ outType: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let node = Hub.shared.find(uniqueID: uniqueID) else {
        outObject?.pointee = 0
        outType?.pointee = -1
        return MIDIStatus.objectNotFound
    }
    outObject?.pointee = node.ref
    outType?.pointee = node.objectType
    return MIDIStatus.ok
}
