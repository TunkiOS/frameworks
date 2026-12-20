// CloudKit's Swift API for records: record types and field keys as
// strings, record values as Swift values, records as sequences of their
// fields, and the identifiers' Swift initializers, over the Objective-C
// API the headers keep for Swift (the __ names).

import CoreLocation
import Foundation

// MARK: - Assets

@available(macOS 14.0, macCatalyst 17.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension CKAsset: @unchecked Sendable {}

extension CKAsset {
    /// The identifier of an asset another service (iCloud Photos) stores
    /// in CloudKit, to make an asset of without copying its data. No such
    /// service exists here, so one can only be decoded.
    @available(macOS 27.0, macCatalyst 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public struct ExportedAssetID: Codable, Sendable {
        let identifier: String

        /// Decodes the value from its single stored form.
        public init(from decoder: any Decoder) throws {
            identifier = try decoder.singleValueContainer().decode(String.self)
        }

        /// Encodes the value as its single stored form.
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(identifier)
        }
    }

    /// An asset of an exported one. Its data can't be reached here, so the
    /// asset is of an empty file named by the identifier.
    @available(macOS 27.0, macCatalyst 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    convenience public init(importing exportedAssetID: ExportedAssetID) {
        let name = exportedAssetID.identifier.map { $0.isLetter || $0.isNumber ? $0 : "_" }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("CKAsset-" + String(name))
        if !FileManager.default.fileExists(atPath: url.path) {
            FileManager.default.createFile(atPath: url.path, contents: Data())
        }
        self.init(fileURL: url)
    }
}

@available(macOS 13.3, macCatalyst 16.4, iOS 16.4, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension CKAllowedSharingOptions: @unchecked Sendable {}

// MARK: - Records

/// Iterates a record's keys and values.
public struct CKRecordKeyValueIterator: IteratorProtocol {
    private let record: CKRecord
    private var keys: IndexingIterator<[CKRecord.FieldKey]>

    init(_ record: CKRecord) {
        self.record = record
        keys = record.allKeys().makeIterator()
    }

    /// Returns the next key and value, or nil at the end.
    public mutating func next() -> (CKRecord.FieldKey, any CKRecordValueProtocol)? {
        while let key = keys.next() {
            if let value = record[key] as? any CKRecordValueProtocol {
                return (key, value)
            }
        }
        return nil
    }

    /// The element type, a key and its value.
    public typealias Element = (CKRecord.FieldKey, any CKRecordValueProtocol)
}

extension CKRecord: @unchecked Sendable {}

extension CKRecordKeyValueIterator: @unchecked Sendable {}

extension CKRecord: Sequence {
    /// Makes an iterator over the record's keys and values.
    public func makeIterator() -> CKRecordKeyValueIterator {
        CKRecordKeyValueIterator(self)
    }

    /// The element type, a key and its value.
    public typealias Element = (CKRecord.FieldKey, any CKRecordValueProtocol)
    /// The iterator type.
    public typealias Iterator = CKRecordKeyValueIterator
}

extension CKRecord {
    /// The name of a record type.
    public typealias RecordType = String
    /// The name of a record field.
    public typealias FieldKey = String

    /// Names of the record types CloudKit itself uses.
    public enum SystemType {
        /// The record type of user records.
        public static let userRecord: CKRecord.RecordType = CKRecordTypeUserRecord
        /// The record type of shares.
        public static let share: CKRecord.RecordType = CKRecordTypeShare
    }

    /// Keys of the fields CloudKit itself maintains.
    public enum SystemFieldKey {
        /// The key of the record's identifier.
        public static var recordID: CKRecord.FieldKey { __CKRecordRecordIDKey as CKRecord.FieldKey }
        /// The key of the creating user's record identifier.
        public static var creatorUserRecordID: CKRecord.FieldKey { __CKRecordCreatorUserRecordIDKey as CKRecord.FieldKey }
        /// The key of the creation date.
        public static var creationDate: CKRecord.FieldKey { __CKRecordCreationDateKey as CKRecord.FieldKey }
        /// The key of the last modifying user's record identifier.
        public static var lastModifiedUserRecordID: CKRecord.FieldKey { __CKRecordLastModifiedUserRecordIDKey as CKRecord.FieldKey }
        /// The key of the modification date.
        public static var modificationDate: CKRecord.FieldKey { __CKRecordModificationDateKey as CKRecord.FieldKey }
        /// The key of the parent reference field.
        public static let parent: CKRecord.FieldKey = CKRecordParentKey
        /// The key of the share reference field.
        public static let share: CKRecord.FieldKey = CKRecordShareKey
    }

    /// Creates a record of a type with a new identifier in a zone.
    convenience public init(recordType: CKRecord.RecordType, zoneID: CKRecordZone.ID) {
        self.init(__recordType: recordType, recordID: CKRecord.ID(recordName: UUID().uuidString, zoneID: zoneID))
    }

    /// Creates a record of a type, with a new identifier unless one is given.
    convenience public init(recordType: CKRecord.RecordType, recordID: CKRecord.ID = CKRecord.ID()) {
        self.init(__recordType: recordType, recordID: recordID)
    }

    /// The record type.
    public var recordType: CKRecord.RecordType {
        __recordType
    }

    /// Reads a field's value.
    public func object(forKey key: CKRecord.FieldKey) -> (any __CKRecordObjCValue)? {
        __object(forKey: key)
    }

    /// Sets or clears a field's value.
    public func setObject(_ object: (any __CKRecordObjCValue)?, forKey key: CKRecord.FieldKey) {
        __setObject(object, forKey: key)
    }

    /// Reads or sets a field's value by key.
    public subscript(key: CKRecord.FieldKey) -> (any __CKRecordObjCValue)? {
        get { __object(forKey: key) }
        set { __setObject(newValue, forKey: key) }
    }

    /// The keys of the fields that are set.
    public func allKeys() -> [CKRecord.FieldKey] {
        __allKeys()
    }

    /// The keys of the fields changed since the record was last saved or fetched.
    public func changedKeys() -> [CKRecord.FieldKey] {
        __changedKeys()
    }
}

extension CKRecord.SystemType: Sendable {}

extension CKRecord.SystemFieldKey: Sendable {}

/// The record type of user records.
public let CKRecordTypeUserRecord: String = __CKRecordTypeUserRecord
/// The key of a record's parent reference field.
public let CKRecordParentKey: String = __CKRecordParentKey
/// The key of a record's share reference field.
public let CKRecordShareKey: String = __CKRecordShareKey

extension CKRecord.ID {
    /// Creates a record identifier, with a new unique name in the default zone unless given.
    convenience public init(recordName: String = UUID().uuidString, zoneID: CKRecordZone.ID = CKRecordZone.ID.default) {
        self.init(__recordName: recordName, zoneID: zoneID)
    }
}

extension CKRecord.Reference {
    /// Another name for `CKRecord.ReferenceAction`.
    public typealias Action = CKRecord.ReferenceAction
}

/// The older, underscore-separated name for `CKRecord.ReferenceAction`.
public typealias CKRecord_Reference_Action = CKRecord.ReferenceAction

// MARK: - Record values

/// A value a record's field can hold.
public protocol CKRecordValueProtocol {}

/// Another name for `__CKRecordObjCValue`.
public typealias CKRecordValue = __CKRecordObjCValue

/// The Objective-C value of a Swift record value.
private func objectValue(_ value: (any CKRecordValueProtocol)?) -> (any __CKRecordObjCValue)? {
    guard let value else { return nil }
    return (value as AnyObject) as? any __CKRecordObjCValue
}

extension CKRecordKeyValueSetting {
    /// Reads or sets a field's value by key.
    public subscript<T>(key: CKRecord.FieldKey) -> T? where T: CKRecordValueProtocol {
        get { object(forKey: key).flatMap { $0 as? T } }
        set { setObject(objectValue(newValue), forKey: key) }
    }

    /// Reads or sets a field's value by key.
    public subscript(key: CKRecord.FieldKey) -> (any CKRecordValueProtocol)? {
        get { object(forKey: key).flatMap { $0 as? any CKRecordValueProtocol } }
        set { setObject(objectValue(newValue), forKey: key) }
    }
}

extension String: CKRecordValueProtocol {}
extension Date: CKRecordValueProtocol {}
extension Data: CKRecordValueProtocol {}
extension Bool: CKRecordValueProtocol {}
extension Double: CKRecordValueProtocol {}
extension Int: CKRecordValueProtocol {}
extension UInt: CKRecordValueProtocol {}
extension Int8: CKRecordValueProtocol {}
extension UInt8: CKRecordValueProtocol {}
extension Int16: CKRecordValueProtocol {}
extension UInt16: CKRecordValueProtocol {}
extension Int32: CKRecordValueProtocol {}
extension UInt32: CKRecordValueProtocol {}
extension Int64: CKRecordValueProtocol {}
extension UInt64: CKRecordValueProtocol {}
extension Float: CKRecordValueProtocol {}
extension Array: CKRecordValueProtocol where Element: CKRecordValueProtocol {}
extension NSString: CKRecordValueProtocol {}
extension NSDate: CKRecordValueProtocol {}
extension NSData: CKRecordValueProtocol {}
extension NSNumber: CKRecordValueProtocol {}
extension NSArray: CKRecordValueProtocol {}
extension CKRecord.Reference: CKRecordValueProtocol {}
extension CKAsset: CKRecordValueProtocol {}
extension CLLocation: CKRecordValueProtocol {}

// MARK: - Zones

extension CKRecordZone: @unchecked Sendable {}

extension CKRecordZone.ID {
    /// Creates a zone identifier, naming the default zone and current user unless given.
    convenience public init(zoneName: String = CKRecordZone.ID.defaultZoneName, ownerName: String = CKCurrentUserDefaultName) {
        self.init(__zoneName: zoneName, ownerName: ownerName)
    }

    /// The default zone.
    public static let `default` = CKRecordZone.ID(zoneName: CKRecordZone.ID.defaultZoneName, ownerName: CKCurrentUserDefaultName)
    /// The name of the default zone.
    public static let defaultZoneName: String = CKRecordZoneDefaultName
}

extension CKRecordZone.ID: @unchecked Sendable {}

/// The name of the default record zone.
public let CKRecordZoneDefaultName: String = __CKRecordZoneDefaultName

// MARK: - Queries

extension CKQuery {
    /// Creates a query for a record type that selects records with a predicate.
    convenience public init(recordType: CKRecord.RecordType, predicate: NSPredicate) {
        self.init(__recordType: recordType, predicate: predicate)
    }

    /// The record type.
    public var recordType: CKRecord.RecordType {
        __recordType
    }
}

extension CKQuery: @unchecked Sendable {}

extension CKQueryOperation.Cursor: @unchecked Sendable {}

// MARK: - Errors

extension CKError {
    /// The errors of the individual items of a failed batch, by item identifier.
    public var partialErrorsByItemID: [AnyHashable: any Error]? {
        (userInfo[CKPartialErrorsByItemIDKey] as? NSDictionary).map { dictionary in
            var errors: [AnyHashable: any Error] = [:]
            for (key, value) in dictionary {
                if let key = key as? AnyHashable, let error = value as? any Error {
                    errors[key] = error
                }
            }
            return errors
        }
    }

    /// The version of the record both sides last agreed on, for a conflict.
    public var ancestorRecord: CKRecord? {
        userInfo[CKRecordChangedErrorAncestorRecordKey] as? CKRecord
    }

    /// The record as the server has it, for a conflict.
    public var serverRecord: CKRecord? {
        userInfo[CKRecordChangedErrorServerRecordKey] as? CKRecord
    }

    /// The record as the client tried to save it, for a conflict.
    public var clientRecord: CKRecord? {
        userInfo[CKRecordChangedErrorClientRecordKey] as? CKRecord
    }

    /// How many seconds to wait before retrying, when the server says so.
    public var retryAfterSeconds: Double? {
        (userInfo[CKErrorRetryAfterKey] as? NSNumber)?.doubleValue
    }
}

// MARK: - Operations

extension CKOperation {
    /// The type of this object's identifier.
    public typealias ID = String

    /// The identifier of the operation, when the error concerns one.
    public var operationID: CKOperation.ID {
        __operationID
    }
}

extension CKOperation.Configuration: @unchecked Sendable {}

extension CKOperationGroup: @unchecked Sendable {}

extension CKNotification {
    /// The subscription's identifier.
    public var subscriptionID: CKSubscription.ID? {
        __subscriptionID
    }
}

extension CKNotification.ID: @unchecked Sendable {}

extension CKUserIdentity: @unchecked Sendable {}

extension CKUserIdentity.LookupInfo: @unchecked Sendable {}
