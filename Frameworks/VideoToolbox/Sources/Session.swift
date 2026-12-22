import CoreFoundation
import Foundation
import VideoToolboxPrivate

extension PropertyDescription {
    /// The dictionary a session describes the property with.
    var dictionary: [String: Any] {
        var result: [String: Any] = [
            kVTPropertyReadWriteStatusKey as String: isReadOnly ? kVTPropertyReadWriteStatus_ReadOnly : kVTPropertyReadWriteStatus_ReadWrite,
        ]
        if isSerialized { result[kVTPropertyShouldBeSerializedKey as String] = true }
        switch kind {
        case .boolean: result[kVTPropertyTypeKey as String] = kVTPropertyType_Boolean
        case .number: result[kVTPropertyTypeKey as String] = kVTPropertyType_Number
        case .enumeration(let values):
            result[kVTPropertyTypeKey as String] = kVTPropertyType_Enumeration
            result[kVTPropertySupportedValueListKey as String] = values
        case nil: break
        @unknown default: break
        }
        return result
    }
}

private func propertySession(_ session: UnsafeRawPointer?) throws(Status) -> any PropertySession {
    guard let session = cfValue(session) as? any PropertySession else { throw .parameter }
    return session
}

/// Copies a description of each property the session has.
@c(VTSessionCopySupportedPropertyDictionary)
public func sessionCopySupportedPropertyDictionary(_ session: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        let properties = try propertySession(session).supportedProperties()
        out.pointee = retained(properties.mapValues(\.dictionary) as NSDictionary)
    }
}

/// Sets a property, or with no value returns it to its default.
@c(VTSessionSetProperty)
public func sessionSetProperty(_ session: UnsafeRawPointer?, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in
        guard let key = cfValue(key) as? String else { throw .parameter }
        try propertySession(session).setProperty(key, to: cfValue(value))
    }
}

/// Copies a property's value into `out`, which the caller releases.
@c(VTSessionCopyProperty)
public func sessionCopyProperty(
    _ session: UnsafeRawPointer?, _ key: UnsafeRawPointer?, _ allocator: UnsafeRawPointer?, _ out: UnsafeMutableRawPointer?
) -> OSStatus {
    status { () throws(Status) in
        guard let key = cfValue(key) as? String, let out else { throw .parameter }
        out.storeBytes(of: retained(try propertySession(session).property(key)), as: UnsafeRawPointer?.self)
    }
}

/// Sets several properties, and gives the first failure after trying them all.
@c(VTSessionSetProperties)
public func sessionSetProperties(_ session: UnsafeRawPointer?, _ values: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in
        guard let values = cfValue(values) as? [String: AnyObject] else { throw .parameter }
        let session = try propertySession(session)
        var failure: Status?
        for (key, value) in values {
            do throws(Status) { try session.setProperty(key, to: value) } catch { failure = failure ?? error }
        }
        if let failure { throw failure }
    }
}

/// Copies the values that set up another session the same way.
@c(VTSessionCopySerializableProperties)
public func sessionCopySerializableProperties(
    _ session: UnsafeRawPointer?, _ allocator: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        let session = try propertySession(session)
        var values: [String: AnyObject] = [:]
        for (key, description) in try session.supportedProperties() where description.isSerialized {
            values[key] = try session.property(key)
        }
        out.pointee = values.isEmpty ? nil : retained(values as NSDictionary)
    }
}
