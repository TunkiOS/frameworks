import CoreModel

/// A failure of a Core Data operation, with the error code a program sees
/// in the Cocoa error domain and what the failure concerns.
public struct CoreDataError: Error, CustomStringConvertible {
    /// The Cocoa error code, or one of the negative codes this module adds.
    public var code: Int
    /// A description of the failure.
    public var message: String
    /// The property the failure concerns, for validation failures.
    public var key: String?
    /// The object the failure concerns.
    public var object: ManagedObject?
    /// The individual failures, when several are reported together.
    public var details: [CoreDataError]
    /// The unresolved merge conflicts, when a save hit some.
    public var conflicts: [MergeConflict]

    /// Describes a failure.
    public init(code: Int, message: String, key: String? = nil, object: ManagedObject? = nil,
                details: [CoreDataError] = [], conflicts: [MergeConflict] = []) {
        self.code = code
        self.message = message
        self.key = key
        self.object = object
        self.details = details
        self.conflicts = conflicts
    }

    /// The code and message, for logs.
    public var description: String { "CoreDataError(\(code)): \(message)" }

    // Codes of the Cocoa error domain, as the SDK declares them.

    /// A generic validation failure.
    public static let validation = 1550
    /// Several validation failures, listed in `details`.
    public static let multipleValidationErrors = 1560
    /// A required property has no value.
    public static let missingMandatoryProperty = 1570
    /// A to-many relationship holds fewer objects than its minimum.
    public static let relationshipLacksMinimumCount = 1580
    /// A to-many relationship holds more objects than its maximum.
    public static let relationshipExceedsMaximumCount = 1590
    /// A deleted object still has objects in a relationship whose rule denies the delete.
    public static let relationshipDeniedDelete = 1600
    /// A fault points at an object its store no longer has.
    public static let referentialIntegrity = 133000
    /// A save met changes it could not merge.
    public static let merge = 133020
    /// The store type is not one this module knows.
    public static let invalidStoreType = 134000
    /// The store failed to write a save.
    public static let storeSave = 134030
    /// A general failure, such as saving with no store.
    public static let general = 134060
    /// The store could not be opened.
    public static let storeOpen = 134080
    /// The store cannot carry out this kind of request.
    public static let unsupportedRequest = 134091
    /// No file exists at the location given (the Cocoa file-not-found code).
    public static let fileNotFound = 260

    // Codes this module adds, for failures the Objective-C layer reports as exceptions.

    /// A key names no property of the object's entity.
    public static let undefinedKey = -1
    /// No entity of the model has the name given.
    public static let unknownEntity = -2
    /// An object was used in a context it does not belong to.
    public static let wrongContext = -3
    /// An object of an abstract entity was to be made.
    public static let abstractEntity = -4
    /// A value given for a property is not of a kind it can hold.
    public static let wrongValueKind = -5
}
