import Foundation
import CoreDataPrivate
import CoreModel

// Values between the two layers: the engine keeps attribute values as
// CoreModel's `AttributeValue`, programs see Foundation objects. Its errors
// become the NSErrors (or, for programming errors, the exceptions) the
// framework's API reports.

/// Raises an Objective-C exception with a reason, for misuse of the API.
func raiseException(_ name: NSExceptionName, _ reason: String) -> Never {
    NSException(name: name, reason: reason, userInfo: nil).raise()
    fatalError(reason)
}

/// Conversions between attribute values and the objects a program sees.
enum AttributeObjects {
    /// The object for a stored value of an attribute; nil for no value.
    static func object(_ value: AttributeValue, attribute: ModelAttribute? = nil) -> Any? {
        switch value {
        case .null: return nil
        case .string(let text): return text as NSString
        case .int16(let number): return NSNumber(value: number)
        case .int32(let number): return NSNumber(value: number)
        case .int64(let number): return NSNumber(value: number)
        case .bool(let flag): return NSNumber(value: flag)
        case .float(let number): return NSNumber(value: number)
        case .double(let number): return NSNumber(value: number)
        case .decimal(let number): return NSDecimalNumber(decimal: number)
        case .date(let date): return date as NSDate
        case .uuid(let uuid): return uuid as NSUUID
        case .url(let url): return url as NSURL
        case .data(let data):
            if let attribute, attribute.kind == .transformable { return unarchived(data, transformer: attribute.valueTransformerName) }
            return data as NSData
        case .composite(let values):
            let dictionary = NSMutableDictionary()
            for (key, item) in values { dictionary[key.rawValue] = object(item) }
            return dictionary
        }
    }

    /// The stored value for an object given to an attribute, or nil when the
    /// object is of a kind the attribute cannot hold.
    static func value(_ object: Any?, attribute: ModelAttribute) -> AttributeValue? {
        guard let object, !(object is NSNull) else { return .null }
        switch attribute.kind {
        case .integer16, .integer32, .integer64, .boolean, .double, .float:
            guard let number = object as? NSNumber else { return nil }
            switch attribute.kind {
            case .integer16: return .int16(number.int16Value)
            case .integer32: return .int32(number.int32Value)
            case .integer64: return .int64(number.int64Value)
            case .boolean: return .bool(number.boolValue)
            case .double: return .double(number.doubleValue)
            default: return .float(number.floatValue)
            }
        case .decimal:
            if let decimal = object as? Decimal { return .decimal(decimal) }
            guard let number = object as? NSNumber else { return nil }
            return .decimal(number.decimalValue)
        case .string:
            return (object as? String).map(AttributeValue.string)
        case .date:
            return (object as? Date).map(AttributeValue.date)
        case .binaryData:
            return (object as? Data).map(AttributeValue.data)
        case .uuid:
            return (object as? UUID).map(AttributeValue.uuid)
        case .uri:
            return (object as? URL).map(AttributeValue.url)
        case .transformable:
            return archived(object, transformer: attribute.valueTransformerName).map(AttributeValue.data)
        case .objectID:
            return ((object as? NSManagedObjectID)?.uriRepresentation().absoluteString).map(AttributeValue.string)
        case .undefined, .composite:
            return nil
        }
    }

    /// A transformer named by the model, unless it is one of the keyed-archive
    /// transformers this module applies itself.
    private static func customTransformer(_ name: String?) -> ValueTransformer? {
        guard let name, !name.isEmpty, !keyedArchiveTransformers.contains(name) else { return nil }
        return ValueTransformer(forName: NSValueTransformerName(name))
    }

    private static let keyedArchiveTransformers: Set<String> = [
        "NSSecureUnarchiveFromData", "NSSecureUnarchiveFromDataTransformerName", "NSKeyedUnarchiveFromData",
        "NSSecureUnarchiveFromDataTransformer",
    ]

    /// A transformable value as the bytes stored for it: what the model's own
    /// transformer makes of it, or its keyed archive.
    static func archived(_ object: Any, transformer: String?) -> Data? {
        if let custom = customTransformer(transformer) { return custom.transformedValue(object) as? Data }
        return try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false)
    }

    /// The value stored bytes of a transformable attribute stand for.
    static func unarchived(_ data: Data, transformer: String?) -> Any? {
        if let custom = customTransformer(transformer) { return custom.reverseTransformedValue(data) }
        guard let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else { return data as NSData }
        unarchiver.requiresSecureCoding = false
        defer { unarchiver.finishDecoding() }
        return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) ?? (data as NSData)
    }

    /// A dictionary result's value as an object.
    static func object(_ value: ResultValue, coordinator: NSPersistentStoreCoordinator?) -> Any? {
        switch value {
        case .attribute(let attribute): return object(attribute)
        case .objectID(let id): return coordinator?.objectID(for: id)
        }
    }

    /// A value as the constant of a predicate the engine evaluates, made the
    /// attribute's kind; nil when it cannot be.
    static func constant(_ object: Any?, attribute: ModelAttribute) -> AttributeValue? {
        guard let object, !(object is NSNull) else { return .null }
        if attribute.kind == .transformable || attribute.kind == .objectID { return nil }
        if let value = value(object, attribute: attribute) { return value }
        // A number compared with a number of another kind keeps its value.
        if let number = object as? NSNumber {
            let coerced = attribute.kind.coerce(.double(number.doubleValue))
            return coerced == .null ? nil : coerced
        }
        return nil
    }
}

// MARK: - Errors

extension CoreDataError {
    /// Whether the failure is a misuse the framework reports by raising.
    var isProgrammingError: Bool { code < 0 }

    /// Raises the exception Core Data raises for this misuse.
    func raise() -> Never {
        switch code {
        case CoreDataError.undefinedKey: raiseException(.undefinedKeyException, message)
        case CoreDataError.unknownEntity: raiseException(.internalInconsistencyException, message)
        default: raiseException(.invalidArgumentException, message)
        }
    }

    /// The error in the Cocoa domain, with the userInfo keys Core Data documents.
    var cocoaError: NSError {
        var info: [String: Any] = [NSLocalizedDescriptionKey: message]
        if let key { info[NSValidationKeyErrorKey] = key }
        if let owner = object?.owner as? NSManagedObject {
            info[NSValidationObjectErrorKey] = owner
            if let key, let value = owner.primitiveValue(forKey: key) { info[NSValidationValueErrorKey] = value }
        }
        if !details.isEmpty { info[NSDetailedErrorsKey] = details.map(\.cocoaError) }
        if !conflicts.isEmpty {
            info[NSPersistentStoreSaveConflictsErrorKey] = conflicts.compactMap { conflict -> NSMergeConflict? in
                guard let source = conflict.object.owner as? NSManagedObject else { return nil }
                return NSMergeConflict(source: source, newVersion: 0, oldVersion: 0,
                                       cachedSnapshot: conflict.committedValues.compactMapValues { AttributeObjects.object($0) },
                                       persistedSnapshot: conflict.persistedValues?.compactMapValues { AttributeObjects.object($0) })
            }
        }
        return NSError(domain: NSCocoaErrorDomain, code: code, userInfo: info)
    }
}

/// Runs engine work, raising for misuse and turning other failures into Cocoa errors.
func translatingErrors<T>(_ work: () throws -> T) throws -> T {
    do {
        return try work()
    } catch let error as CoreDataError {
        if error.isProgrammingError { error.raise() }
        throw error.cocoaError
    }
}

/// Runs engine work that reports no errors to its caller, raising for misuse.
func raisingErrors<T>(_ work: () throws -> T) -> T? {
    do {
        return try work()
    } catch let error as CoreDataError {
        if error.isProgrammingError { error.raise() }
        return nil
    } catch {
        return nil
    }
}

/// A new object of a class made with its plain initializer, for classes whose initializer the
/// compiler cannot pick by name.
func blankInstance<T: NSObject>(of type: T.Type) -> T {
    (type as NSObject.Type).init() as! T
}
