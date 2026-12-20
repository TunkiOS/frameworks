import Foundation

// Core Data's error codes as CocoaError.Code values, under their current
// names, the deprecated ones ending in Error and (on CocoaError) the
// capitalized Swift 3 ones, and the userInfo of Core Data's errors as
// properties.

/// A Core Data error code of CoreDataErrors.h.
private func coreDataCode(_ value: Int) -> CocoaError.Code {
    CocoaError.Code(rawValue: value)
}

extension CocoaError.Code {
    /// Error code reported for core data failures.
    public static var coreData: CocoaError.Code { coreDataCode(NSCoreDataError) }

    /// Deprecated spelling of the core data error code.
    @available(*, deprecated, renamed: "coreData")
    public static var coreDataError: CocoaError.Code { coreDataCode(NSCoreDataError) }

    /// Error code reported for entity migration policy failures.
    public static var entityMigrationPolicy: CocoaError.Code { coreDataCode(NSEntityMigrationPolicyError) }

    /// Deprecated spelling of the entity migration policy error code.
    @available(*, deprecated, renamed: "entityMigrationPolicy")
    public static var entityMigrationPolicyError: CocoaError.Code { coreDataCode(NSEntityMigrationPolicyError) }

    /// Error code reported for external record import failures.
    public static var externalRecordImport: CocoaError.Code { coreDataCode(NSExternalRecordImportError) }

    /// Deprecated spelling of the external record import error code.
    @available(*, deprecated, renamed: "externalRecordImport")
    public static var externalRecordImportError: CocoaError.Code { coreDataCode(NSExternalRecordImportError) }

    /// Error code reported for inferred mapping model failures.
    public static var inferredMappingModel: CocoaError.Code { coreDataCode(NSInferredMappingModelError) }

    /// Deprecated spelling of the inferred mapping model error code.
    @available(*, deprecated, renamed: "inferredMappingModel")
    public static var inferredMappingModelError: CocoaError.Code { coreDataCode(NSInferredMappingModelError) }

    /// Error code reported for managed object constraint merge failures.
    public static var managedObjectConstraintMerge: CocoaError.Code { coreDataCode(NSManagedObjectConstraintMergeError) }

    /// Deprecated spelling of the managed object constraint merge error code.
    @available(*, deprecated, renamed: "managedObjectConstraintMerge")
    public static var managedObjectConstraintMergeError: CocoaError.Code { coreDataCode(NSManagedObjectConstraintMergeError) }

    /// Error code reported for managed object context locking failures.
    public static var managedObjectContextLocking: CocoaError.Code { coreDataCode(NSManagedObjectContextLockingError) }

    /// Deprecated spelling of the managed object context locking error code.
    @available(*, deprecated, renamed: "managedObjectContextLocking")
    public static var managedObjectContextLockingError: CocoaError.Code { coreDataCode(NSManagedObjectContextLockingError) }

    /// Error code reported for managed object external relationship failures.
    public static var managedObjectExternalRelationship: CocoaError.Code { coreDataCode(NSManagedObjectExternalRelationshipError) }

    /// Deprecated spelling of the managed object external relationship error code.
    @available(*, deprecated, renamed: "managedObjectExternalRelationship")
    public static var managedObjectExternalRelationshipError: CocoaError.Code { coreDataCode(NSManagedObjectExternalRelationshipError) }

    /// Error code reported for managed object merge failures.
    public static var managedObjectMerge: CocoaError.Code { coreDataCode(NSManagedObjectMergeError) }

    /// Deprecated spelling of the managed object merge error code.
    @available(*, deprecated, renamed: "managedObjectMerge")
    public static var managedObjectMergeError: CocoaError.Code { coreDataCode(NSManagedObjectMergeError) }

    /// Error code reported for managed object referential integrity failures.
    public static var managedObjectReferentialIntegrity: CocoaError.Code { coreDataCode(NSManagedObjectReferentialIntegrityError) }

    /// Deprecated spelling of the managed object referential integrity error code.
    @available(*, deprecated, renamed: "managedObjectReferentialIntegrity")
    public static var managedObjectReferentialIntegrityError: CocoaError.Code { coreDataCode(NSManagedObjectReferentialIntegrityError) }

    /// Error code reported for managed object validation failures.
    public static var managedObjectValidation: CocoaError.Code { coreDataCode(NSManagedObjectValidationError) }

    /// Deprecated spelling of the managed object validation error code.
    @available(*, deprecated, renamed: "managedObjectValidation")
    public static var managedObjectValidationError: CocoaError.Code { coreDataCode(NSManagedObjectValidationError) }

    /// Error code reported for migration failures.
    public static var migration: CocoaError.Code { coreDataCode(NSMigrationError) }

    /// Error code reported for migration cancelled failures.
    public static var migrationCancelled: CocoaError.Code { coreDataCode(NSMigrationCancelledError) }

    /// Deprecated spelling of the migration cancelled error code.
    @available(*, deprecated, renamed: "migrationCancelled")
    public static var migrationCancelledError: CocoaError.Code { coreDataCode(NSMigrationCancelledError) }

    /// Deprecated spelling of the migration error code.
    @available(*, deprecated, renamed: "migration")
    public static var migrationError: CocoaError.Code { coreDataCode(NSMigrationError) }

    /// Error code reported for migration manager destination store failures.
    public static var migrationManagerDestinationStore: CocoaError.Code { coreDataCode(NSMigrationManagerDestinationStoreError) }

    /// Deprecated spelling of the migration manager destination store error code.
    @available(*, deprecated, renamed: "migrationManagerDestinationStore")
    public static var migrationManagerDestinationStoreError: CocoaError.Code { coreDataCode(NSMigrationManagerDestinationStoreError) }

    /// Error code reported for migration manager source store failures.
    public static var migrationManagerSourceStore: CocoaError.Code { coreDataCode(NSMigrationManagerSourceStoreError) }

    /// Deprecated spelling of the migration manager source store error code.
    @available(*, deprecated, renamed: "migrationManagerSourceStore")
    public static var migrationManagerSourceStoreError: CocoaError.Code { coreDataCode(NSMigrationManagerSourceStoreError) }

    /// Error code reported for migration missing mapping model failures.
    public static var migrationMissingMappingModel: CocoaError.Code { coreDataCode(NSMigrationMissingMappingModelError) }

    /// Deprecated spelling of the migration missing mapping model error code.
    @available(*, deprecated, renamed: "migrationMissingMappingModel")
    public static var migrationMissingMappingModelError: CocoaError.Code { coreDataCode(NSMigrationMissingMappingModelError) }

    /// Error code reported for migration missing source model failures.
    public static var migrationMissingSourceModel: CocoaError.Code { coreDataCode(NSMigrationMissingSourceModelError) }

    /// Deprecated spelling of the migration missing source model error code.
    @available(*, deprecated, renamed: "migrationMissingSourceModel")
    public static var migrationMissingSourceModelError: CocoaError.Code { coreDataCode(NSMigrationMissingSourceModelError) }

    /// Error code reported for persistent store coordinator locking failures.
    public static var persistentStoreCoordinatorLocking: CocoaError.Code { coreDataCode(NSPersistentStoreCoordinatorLockingError) }

    /// Deprecated spelling of the persistent store coordinator locking error code.
    @available(*, deprecated, renamed: "persistentStoreCoordinatorLocking")
    public static var persistentStoreCoordinatorLockingError: CocoaError.Code { coreDataCode(NSPersistentStoreCoordinatorLockingError) }

    /// Error code reported for persistent store incompatible schema failures.
    public static var persistentStoreIncompatibleSchema: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleSchemaError) }

    /// Deprecated spelling of the persistent store incompatible schema error code.
    @available(*, deprecated, renamed: "persistentStoreIncompatibleSchema")
    public static var persistentStoreIncompatibleSchemaError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleSchemaError) }

    /// Error code reported for persistent store incompatible version hash failures.
    public static var persistentStoreIncompatibleVersionHash: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleVersionHashError) }

    /// Deprecated spelling of the persistent store incompatible version hash error code.
    @available(*, deprecated, renamed: "persistentStoreIncompatibleVersionHash")
    public static var persistentStoreIncompatibleVersionHashError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleVersionHashError) }

    /// Error code reported for persistent store incomplete save failures.
    public static var persistentStoreIncompleteSave: CocoaError.Code { coreDataCode(NSPersistentStoreIncompleteSaveError) }

    /// Deprecated spelling of the persistent store incomplete save error code.
    @available(*, deprecated, renamed: "persistentStoreIncompleteSave")
    public static var persistentStoreIncompleteSaveError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompleteSaveError) }

    /// Error code reported for persistent store invalid type failures.
    public static var persistentStoreInvalidType: CocoaError.Code { coreDataCode(NSPersistentStoreInvalidTypeError) }

    /// Deprecated spelling of the persistent store invalid type error code.
    @available(*, deprecated, renamed: "persistentStoreInvalidType")
    public static var persistentStoreInvalidTypeError: CocoaError.Code { coreDataCode(NSPersistentStoreInvalidTypeError) }

    /// Error code reported for persistent store open failures.
    public static var persistentStoreOpen: CocoaError.Code { coreDataCode(NSPersistentStoreOpenError) }

    /// Deprecated spelling of the persistent store open error code.
    @available(*, deprecated, renamed: "persistentStoreOpen")
    public static var persistentStoreOpenError: CocoaError.Code { coreDataCode(NSPersistentStoreOpenError) }

    /// Error code reported for persistent store operation failures.
    public static var persistentStoreOperation: CocoaError.Code { coreDataCode(NSPersistentStoreOperationError) }

    /// Deprecated spelling of the persistent store operation error code.
    @available(*, deprecated, renamed: "persistentStoreOperation")
    public static var persistentStoreOperationError: CocoaError.Code { coreDataCode(NSPersistentStoreOperationError) }

    /// Error code reported for persistent store save failures.
    public static var persistentStoreSave: CocoaError.Code { coreDataCode(NSPersistentStoreSaveError) }

    /// Error code reported for persistent store save conflicts failures.
    public static var persistentStoreSaveConflicts: CocoaError.Code { coreDataCode(NSPersistentStoreSaveConflictsError) }

    /// Deprecated spelling of the persistent store save conflicts error code.
    @available(*, deprecated, renamed: "persistentStoreSaveConflicts")
    public static var persistentStoreSaveConflictsError: CocoaError.Code { coreDataCode(NSPersistentStoreSaveConflictsError) }

    /// Deprecated spelling of the persistent store save error code.
    @available(*, deprecated, renamed: "persistentStoreSave")
    public static var persistentStoreSaveError: CocoaError.Code { coreDataCode(NSPersistentStoreSaveError) }

    /// Error code reported for persistent store timeout failures.
    public static var persistentStoreTimeout: CocoaError.Code { coreDataCode(NSPersistentStoreTimeoutError) }

    /// Deprecated spelling of the persistent store timeout error code.
    @available(*, deprecated, renamed: "persistentStoreTimeout")
    public static var persistentStoreTimeoutError: CocoaError.Code { coreDataCode(NSPersistentStoreTimeoutError) }

    /// Error code reported for persistent store type mismatch failures.
    public static var persistentStoreTypeMismatch: CocoaError.Code { coreDataCode(NSPersistentStoreTypeMismatchError) }

    /// Deprecated spelling of the persistent store type mismatch error code.
    @available(*, deprecated, renamed: "persistentStoreTypeMismatch")
    public static var persistentStoreTypeMismatchError: CocoaError.Code { coreDataCode(NSPersistentStoreTypeMismatchError) }

    /// Error code reported for persistent store unsupported request type failures.
    public static var persistentStoreUnsupportedRequestType: CocoaError.Code { coreDataCode(NSPersistentStoreUnsupportedRequestTypeError) }

    /// Deprecated spelling of the persistent store unsupported request type error code.
    @available(*, deprecated, renamed: "persistentStoreUnsupportedRequestType")
    public static var persistentStoreUnsupportedRequestTypeError: CocoaError.Code { coreDataCode(NSPersistentStoreUnsupportedRequestTypeError) }

    /// Error code reported for sqlite failures.
    public static var sqlite: CocoaError.Code { coreDataCode(NSSQLiteError) }

    /// Deprecated spelling of the sqlite error code.
    @available(*, deprecated, renamed: "sqlite")
    public static var sqliteError: CocoaError.Code { coreDataCode(NSSQLiteError) }

    /// Error code reported for validation date too late failures.
    public static var validationDateTooLate: CocoaError.Code { coreDataCode(NSValidationDateTooLateError) }

    /// Deprecated spelling of the validation date too late error code.
    @available(*, deprecated, renamed: "validationDateTooLate")
    public static var validationDateTooLateError: CocoaError.Code { coreDataCode(NSValidationDateTooLateError) }

    /// Error code reported for validation date too soon failures.
    public static var validationDateTooSoon: CocoaError.Code { coreDataCode(NSValidationDateTooSoonError) }

    /// Deprecated spelling of the validation date too soon error code.
    @available(*, deprecated, renamed: "validationDateTooSoon")
    public static var validationDateTooSoonError: CocoaError.Code { coreDataCode(NSValidationDateTooSoonError) }

    /// Error code reported for validation invalid date failures.
    public static var validationInvalidDate: CocoaError.Code { coreDataCode(NSValidationInvalidDateError) }

    /// Deprecated spelling of the validation invalid date error code.
    @available(*, deprecated, renamed: "validationInvalidDate")
    public static var validationInvalidDateError: CocoaError.Code { coreDataCode(NSValidationInvalidDateError) }

    /// Error code reported for validation missing mandatory property failures.
    public static var validationMissingMandatoryProperty: CocoaError.Code { coreDataCode(NSValidationMissingMandatoryPropertyError) }

    /// Deprecated spelling of the validation missing mandatory property error code.
    @available(*, deprecated, renamed: "validationMissingMandatoryProperty")
    public static var validationMissingMandatoryPropertyError: CocoaError.Code { coreDataCode(NSValidationMissingMandatoryPropertyError) }

    /// Error code reported for validation multiple errors failures.
    public static var validationMultipleErrors: CocoaError.Code { coreDataCode(NSValidationMultipleErrorsError) }

    /// Deprecated spelling of the validation multiple errors error code.
    @available(*, deprecated, renamed: "validationMultipleErrors")
    public static var validationMultipleErrorsError: CocoaError.Code { coreDataCode(NSValidationMultipleErrorsError) }

    /// Error code reported for validation number too large failures.
    public static var validationNumberTooLarge: CocoaError.Code { coreDataCode(NSValidationNumberTooLargeError) }

    /// Deprecated spelling of the validation number too large error code.
    @available(*, deprecated, renamed: "validationNumberTooLarge")
    public static var validationNumberTooLargeError: CocoaError.Code { coreDataCode(NSValidationNumberTooLargeError) }

    /// Error code reported for validation number too small failures.
    public static var validationNumberTooSmall: CocoaError.Code { coreDataCode(NSValidationNumberTooSmallError) }

    /// Deprecated spelling of the validation number too small error code.
    @available(*, deprecated, renamed: "validationNumberTooSmall")
    public static var validationNumberTooSmallError: CocoaError.Code { coreDataCode(NSValidationNumberTooSmallError) }

    /// Error code reported for validation relationship denied delete failures.
    public static var validationRelationshipDeniedDelete: CocoaError.Code { coreDataCode(NSValidationRelationshipDeniedDeleteError) }

    /// Deprecated spelling of the validation relationship denied delete error code.
    @available(*, deprecated, renamed: "validationRelationshipDeniedDelete")
    public static var validationRelationshipDeniedDeleteError: CocoaError.Code { coreDataCode(NSValidationRelationshipDeniedDeleteError) }

    /// Error code reported for validation relationship exceeds maximum count failures.
    public static var validationRelationshipExceedsMaximumCount: CocoaError.Code { coreDataCode(NSValidationRelationshipExceedsMaximumCountError) }

    /// Deprecated spelling of the validation relationship exceeds maximum count error code.
    @available(*, deprecated, renamed: "validationRelationshipExceedsMaximumCount")
    public static var validationRelationshipExceedsMaximumCountError: CocoaError.Code { coreDataCode(NSValidationRelationshipExceedsMaximumCountError) }

    /// Error code reported for validation relationship lacks minimum count failures.
    public static var validationRelationshipLacksMinimumCount: CocoaError.Code { coreDataCode(NSValidationRelationshipLacksMinimumCountError) }

    /// Deprecated spelling of the validation relationship lacks minimum count error code.
    @available(*, deprecated, renamed: "validationRelationshipLacksMinimumCount")
    public static var validationRelationshipLacksMinimumCountError: CocoaError.Code { coreDataCode(NSValidationRelationshipLacksMinimumCountError) }

    /// Error code reported for validation string pattern matching failures.
    public static var validationStringPatternMatching: CocoaError.Code { coreDataCode(NSValidationStringPatternMatchingError) }

    /// Deprecated spelling of the validation string pattern matching error code.
    @available(*, deprecated, renamed: "validationStringPatternMatching")
    public static var validationStringPatternMatchingError: CocoaError.Code { coreDataCode(NSValidationStringPatternMatchingError) }

    /// Error code reported for validation string too long failures.
    public static var validationStringTooLong: CocoaError.Code { coreDataCode(NSValidationStringTooLongError) }

    /// Deprecated spelling of the validation string too long error code.
    @available(*, deprecated, renamed: "validationStringTooLong")
    public static var validationStringTooLongError: CocoaError.Code { coreDataCode(NSValidationStringTooLongError) }

    /// Error code reported for validation string too short failures.
    public static var validationStringTooShort: CocoaError.Code { coreDataCode(NSValidationStringTooShortError) }

    /// Deprecated spelling of the validation string too short error code.
    @available(*, deprecated, renamed: "validationStringTooShort")
    public static var validationStringTooShortError: CocoaError.Code { coreDataCode(NSValidationStringTooShortError) }
}

extension CocoaError {
    /// Unavailable capitalized Swift 3 spelling of the entity migration policy error code.
    @available(*, unavailable, renamed: "entityMigrationPolicy")
    public static var EntityMigrationPolicyError: CocoaError.Code { coreDataCode(NSEntityMigrationPolicyError) }

    /// Unavailable capitalized Swift 3 spelling of the external record import error code.
    @available(*, unavailable, renamed: "externalRecordImport")
    public static var ExternalRecordImportError: CocoaError.Code { coreDataCode(NSExternalRecordImportError) }

    /// Unavailable capitalized Swift 3 spelling of the inferred mapping model error code.
    @available(*, unavailable, renamed: "inferredMappingModel")
    public static var InferredMappingModelError: CocoaError.Code { coreDataCode(NSInferredMappingModelError) }

    /// Unavailable capitalized Swift 3 spelling of the managed object constraint merge error code.
    @available(*, unavailable, renamed: "managedObjectConstraintMerge")
    public static var ManagedObjectConstraintMergeError: CocoaError.Code { coreDataCode(NSManagedObjectConstraintMergeError) }

    /// Unavailable capitalized Swift 3 spelling of the managed object context locking error code.
    @available(*, unavailable, renamed: "managedObjectContextLocking")
    public static var ManagedObjectContextLockingError: CocoaError.Code { coreDataCode(NSManagedObjectContextLockingError) }

    /// Unavailable capitalized Swift 3 spelling of the managed object external relationship error code.
    @available(*, unavailable, renamed: "managedObjectExternalRelationship")
    public static var ManagedObjectExternalRelationshipError: CocoaError.Code { coreDataCode(NSManagedObjectExternalRelationshipError) }

    /// Unavailable capitalized Swift 3 spelling of the managed object merge error code.
    @available(*, unavailable, renamed: "managedObjectMerge")
    public static var ManagedObjectMergeError: CocoaError.Code { coreDataCode(NSManagedObjectMergeError) }

    /// Unavailable capitalized Swift 3 spelling of the managed object referential integrity error code.
    @available(*, unavailable, renamed: "managedObjectReferentialIntegrity")
    public static var ManagedObjectReferentialIntegrityError: CocoaError.Code { coreDataCode(NSManagedObjectReferentialIntegrityError) }

    /// Unavailable capitalized Swift 3 spelling of the managed object validation error code.
    @available(*, unavailable, renamed: "managedObjectValidation")
    public static var ManagedObjectValidationError: CocoaError.Code { coreDataCode(NSManagedObjectValidationError) }

    /// Unavailable capitalized Swift 3 spelling of the migration cancelled error code.
    @available(*, unavailable, renamed: "migrationCancelled")
    public static var MigrationCancelledError: CocoaError.Code { coreDataCode(NSMigrationCancelledError) }

    /// Unavailable capitalized Swift 3 spelling of the migration error code.
    @available(*, unavailable, renamed: "migration")
    public static var MigrationError: CocoaError.Code { coreDataCode(NSMigrationError) }

    /// Unavailable capitalized Swift 3 spelling of the migration manager destination store error code.
    @available(*, unavailable, renamed: "migrationManagerDestinationStore")
    public static var MigrationManagerDestinationStoreError: CocoaError.Code { coreDataCode(NSMigrationManagerDestinationStoreError) }

    /// Unavailable capitalized Swift 3 spelling of the migration manager source store error code.
    @available(*, unavailable, renamed: "migrationManagerSourceStore")
    public static var MigrationManagerSourceStoreError: CocoaError.Code { coreDataCode(NSMigrationManagerSourceStoreError) }

    /// Unavailable capitalized Swift 3 spelling of the migration missing mapping model error code.
    @available(*, unavailable, renamed: "migrationMissingMappingModel")
    public static var MigrationMissingMappingModelError: CocoaError.Code { coreDataCode(NSMigrationMissingMappingModelError) }

    /// Unavailable capitalized Swift 3 spelling of the migration missing source model error code.
    @available(*, unavailable, renamed: "migrationMissingSourceModel")
    public static var MigrationMissingSourceModelError: CocoaError.Code { coreDataCode(NSMigrationMissingSourceModelError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store coordinator locking error code.
    @available(*, unavailable, renamed: "persistentStoreCoordinatorLocking")
    public static var PersistentStoreCoordinatorLockingError: CocoaError.Code { coreDataCode(NSPersistentStoreCoordinatorLockingError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store incompatible schema error code.
    @available(*, unavailable, renamed: "persistentStoreIncompatibleSchema")
    public static var PersistentStoreIncompatibleSchemaError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleSchemaError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store incompatible version hash error code.
    @available(*, unavailable, renamed: "persistentStoreIncompatibleVersionHash")
    public static var PersistentStoreIncompatibleVersionHashError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleVersionHashError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store incomplete save error code.
    @available(*, unavailable, renamed: "persistentStoreIncompleteSave")
    public static var PersistentStoreIncompleteSaveError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompleteSaveError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store invalid type error code.
    @available(*, unavailable, renamed: "persistentStoreInvalidType")
    public static var PersistentStoreInvalidTypeError: CocoaError.Code { coreDataCode(NSPersistentStoreInvalidTypeError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store open error code.
    @available(*, unavailable, renamed: "persistentStoreOpen")
    public static var PersistentStoreOpenError: CocoaError.Code { coreDataCode(NSPersistentStoreOpenError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store operation error code.
    @available(*, unavailable, renamed: "persistentStoreOperation")
    public static var PersistentStoreOperationError: CocoaError.Code { coreDataCode(NSPersistentStoreOperationError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store save conflicts error code.
    @available(*, unavailable, renamed: "persistentStoreSaveConflicts")
    public static var PersistentStoreSaveConflictsError: CocoaError.Code { coreDataCode(NSPersistentStoreSaveConflictsError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store save error code.
    @available(*, unavailable, renamed: "persistentStoreSave")
    public static var PersistentStoreSaveError: CocoaError.Code { coreDataCode(NSPersistentStoreSaveError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store timeout error code.
    @available(*, unavailable, renamed: "persistentStoreTimeout")
    public static var PersistentStoreTimeoutError: CocoaError.Code { coreDataCode(NSPersistentStoreTimeoutError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store type mismatch error code.
    @available(*, unavailable, renamed: "persistentStoreTypeMismatch")
    public static var PersistentStoreTypeMismatchError: CocoaError.Code { coreDataCode(NSPersistentStoreTypeMismatchError) }

    /// Unavailable capitalized Swift 3 spelling of the persistent store unsupported request type error code.
    @available(*, unavailable, renamed: "persistentStoreUnsupportedRequestType")
    public static var PersistentStoreUnsupportedRequestTypeError: CocoaError.Code { coreDataCode(NSPersistentStoreUnsupportedRequestTypeError) }

    /// Unavailable capitalized Swift 3 spelling of the sqlite error code.
    @available(*, unavailable, renamed: "sqlite")
    public static var SQLiteError: CocoaError.Code { coreDataCode(NSSQLiteError) }

    /// Unavailable capitalized Swift 3 spelling of the validation date too late error code.
    @available(*, unavailable, renamed: "validationDateTooLate")
    public static var ValidationDateTooLateError: CocoaError.Code { coreDataCode(NSValidationDateTooLateError) }

    /// Unavailable capitalized Swift 3 spelling of the validation date too soon error code.
    @available(*, unavailable, renamed: "validationDateTooSoon")
    public static var ValidationDateTooSoonError: CocoaError.Code { coreDataCode(NSValidationDateTooSoonError) }

    /// Unavailable capitalized Swift 3 spelling of the validation invalid date error code.
    @available(*, unavailable, renamed: "validationInvalidDate")
    public static var ValidationInvalidDateError: CocoaError.Code { coreDataCode(NSValidationInvalidDateError) }

    /// Unavailable capitalized Swift 3 spelling of the validation missing mandatory property error code.
    @available(*, unavailable, renamed: "validationMissingMandatoryProperty")
    public static var ValidationMissingMandatoryPropertyError: CocoaError.Code { coreDataCode(NSValidationMissingMandatoryPropertyError) }

    /// Unavailable capitalized Swift 3 spelling of the validation multiple errors error code.
    @available(*, unavailable, renamed: "validationMultipleErrors")
    public static var ValidationMultipleErrorsError: CocoaError.Code { coreDataCode(NSValidationMultipleErrorsError) }

    /// Unavailable capitalized Swift 3 spelling of the validation number too large error code.
    @available(*, unavailable, renamed: "validationNumberTooLarge")
    public static var ValidationNumberTooLargeError: CocoaError.Code { coreDataCode(NSValidationNumberTooLargeError) }

    /// Unavailable capitalized Swift 3 spelling of the validation number too small error code.
    @available(*, unavailable, renamed: "validationNumberTooSmall")
    public static var ValidationNumberTooSmallError: CocoaError.Code { coreDataCode(NSValidationNumberTooSmallError) }

    /// Unavailable capitalized Swift 3 spelling of the validation relationship denied delete error code.
    @available(*, unavailable, renamed: "validationRelationshipDeniedDelete")
    public static var ValidationRelationshipDeniedDeleteError: CocoaError.Code { coreDataCode(NSValidationRelationshipDeniedDeleteError) }

    /// Unavailable capitalized Swift 3 spelling of the validation relationship exceeds maximum count error code.
    @available(*, unavailable, renamed: "validationRelationshipExceedsMaximumCount")
    public static var ValidationRelationshipExceedsMaximumCountError: CocoaError.Code { coreDataCode(NSValidationRelationshipExceedsMaximumCountError) }

    /// Unavailable capitalized Swift 3 spelling of the validation relationship lacks minimum count error code.
    @available(*, unavailable, renamed: "validationRelationshipLacksMinimumCount")
    public static var ValidationRelationshipLacksMinimumCountError: CocoaError.Code { coreDataCode(NSValidationRelationshipLacksMinimumCountError) }

    /// Unavailable capitalized Swift 3 spelling of the validation string pattern matching error code.
    @available(*, unavailable, renamed: "validationStringPatternMatching")
    public static var ValidationStringPatternMatchingError: CocoaError.Code { coreDataCode(NSValidationStringPatternMatchingError) }

    /// Unavailable capitalized Swift 3 spelling of the validation string too long error code.
    @available(*, unavailable, renamed: "validationStringTooLong")
    public static var ValidationStringTooLongError: CocoaError.Code { coreDataCode(NSValidationStringTooLongError) }

    /// Unavailable capitalized Swift 3 spelling of the validation string too short error code.
    @available(*, unavailable, renamed: "validationStringTooShort")
    public static var ValidationStringTooShortError: CocoaError.Code { coreDataCode(NSValidationStringTooShortError) }

    /// Error code reported for core data failures.
    public static var coreData: CocoaError.Code { coreDataCode(NSCoreDataError) }

    /// Deprecated spelling of the core data error code.
    @available(*, deprecated, renamed: "coreData")
    public static var coreDataError: CocoaError.Code { coreDataCode(NSCoreDataError) }

    /// Error code reported for entity migration policy failures.
    public static var entityMigrationPolicy: CocoaError.Code { coreDataCode(NSEntityMigrationPolicyError) }

    /// Deprecated spelling of the entity migration policy error code.
    @available(*, deprecated, renamed: "entityMigrationPolicy")
    public static var entityMigrationPolicyError: CocoaError.Code { coreDataCode(NSEntityMigrationPolicyError) }

    /// Error code reported for external record import failures.
    public static var externalRecordImport: CocoaError.Code { coreDataCode(NSExternalRecordImportError) }

    /// Deprecated spelling of the external record import error code.
    @available(*, deprecated, renamed: "externalRecordImport")
    public static var externalRecordImportError: CocoaError.Code { coreDataCode(NSExternalRecordImportError) }

    /// Error code reported for inferred mapping model failures.
    public static var inferredMappingModel: CocoaError.Code { coreDataCode(NSInferredMappingModelError) }

    /// Deprecated spelling of the inferred mapping model error code.
    @available(*, deprecated, renamed: "inferredMappingModel")
    public static var inferredMappingModelError: CocoaError.Code { coreDataCode(NSInferredMappingModelError) }

    /// Error code reported for managed object constraint merge failures.
    public static var managedObjectConstraintMerge: CocoaError.Code { coreDataCode(NSManagedObjectConstraintMergeError) }

    /// Deprecated spelling of the managed object constraint merge error code.
    @available(*, deprecated, renamed: "managedObjectConstraintMerge")
    public static var managedObjectConstraintMergeError: CocoaError.Code { coreDataCode(NSManagedObjectConstraintMergeError) }

    /// Error code reported for managed object context locking failures.
    public static var managedObjectContextLocking: CocoaError.Code { coreDataCode(NSManagedObjectContextLockingError) }

    /// Deprecated spelling of the managed object context locking error code.
    @available(*, deprecated, renamed: "managedObjectContextLocking")
    public static var managedObjectContextLockingError: CocoaError.Code { coreDataCode(NSManagedObjectContextLockingError) }

    /// Error code reported for managed object external relationship failures.
    public static var managedObjectExternalRelationship: CocoaError.Code { coreDataCode(NSManagedObjectExternalRelationshipError) }

    /// Deprecated spelling of the managed object external relationship error code.
    @available(*, deprecated, renamed: "managedObjectExternalRelationship")
    public static var managedObjectExternalRelationshipError: CocoaError.Code { coreDataCode(NSManagedObjectExternalRelationshipError) }

    /// Error code reported for managed object merge failures.
    public static var managedObjectMerge: CocoaError.Code { coreDataCode(NSManagedObjectMergeError) }

    /// Deprecated spelling of the managed object merge error code.
    @available(*, deprecated, renamed: "managedObjectMerge")
    public static var managedObjectMergeError: CocoaError.Code { coreDataCode(NSManagedObjectMergeError) }

    /// Error code reported for managed object referential integrity failures.
    public static var managedObjectReferentialIntegrity: CocoaError.Code { coreDataCode(NSManagedObjectReferentialIntegrityError) }

    /// Deprecated spelling of the managed object referential integrity error code.
    @available(*, deprecated, renamed: "managedObjectReferentialIntegrity")
    public static var managedObjectReferentialIntegrityError: CocoaError.Code { coreDataCode(NSManagedObjectReferentialIntegrityError) }

    /// Error code reported for managed object validation failures.
    public static var managedObjectValidation: CocoaError.Code { coreDataCode(NSManagedObjectValidationError) }

    /// Deprecated spelling of the managed object validation error code.
    @available(*, deprecated, renamed: "managedObjectValidation")
    public static var managedObjectValidationError: CocoaError.Code { coreDataCode(NSManagedObjectValidationError) }

    /// Error code reported for migration failures.
    public static var migration: CocoaError.Code { coreDataCode(NSMigrationError) }

    /// Error code reported for migration cancelled failures.
    public static var migrationCancelled: CocoaError.Code { coreDataCode(NSMigrationCancelledError) }

    /// Deprecated spelling of the migration cancelled error code.
    @available(*, deprecated, renamed: "migrationCancelled")
    public static var migrationCancelledError: CocoaError.Code { coreDataCode(NSMigrationCancelledError) }

    /// Deprecated spelling of the migration error code.
    @available(*, deprecated, renamed: "migration")
    public static var migrationError: CocoaError.Code { coreDataCode(NSMigrationError) }

    /// Error code reported for migration manager destination store failures.
    public static var migrationManagerDestinationStore: CocoaError.Code { coreDataCode(NSMigrationManagerDestinationStoreError) }

    /// Deprecated spelling of the migration manager destination store error code.
    @available(*, deprecated, renamed: "migrationManagerDestinationStore")
    public static var migrationManagerDestinationStoreError: CocoaError.Code { coreDataCode(NSMigrationManagerDestinationStoreError) }

    /// Error code reported for migration manager source store failures.
    public static var migrationManagerSourceStore: CocoaError.Code { coreDataCode(NSMigrationManagerSourceStoreError) }

    /// Deprecated spelling of the migration manager source store error code.
    @available(*, deprecated, renamed: "migrationManagerSourceStore")
    public static var migrationManagerSourceStoreError: CocoaError.Code { coreDataCode(NSMigrationManagerSourceStoreError) }

    /// Error code reported for migration missing mapping model failures.
    public static var migrationMissingMappingModel: CocoaError.Code { coreDataCode(NSMigrationMissingMappingModelError) }

    /// Deprecated spelling of the migration missing mapping model error code.
    @available(*, deprecated, renamed: "migrationMissingMappingModel")
    public static var migrationMissingMappingModelError: CocoaError.Code { coreDataCode(NSMigrationMissingMappingModelError) }

    /// Error code reported for migration missing source model failures.
    public static var migrationMissingSourceModel: CocoaError.Code { coreDataCode(NSMigrationMissingSourceModelError) }

    /// Deprecated spelling of the migration missing source model error code.
    @available(*, deprecated, renamed: "migrationMissingSourceModel")
    public static var migrationMissingSourceModelError: CocoaError.Code { coreDataCode(NSMigrationMissingSourceModelError) }

    /// Error code reported for persistent store coordinator locking failures.
    public static var persistentStoreCoordinatorLocking: CocoaError.Code { coreDataCode(NSPersistentStoreCoordinatorLockingError) }

    /// Deprecated spelling of the persistent store coordinator locking error code.
    @available(*, deprecated, renamed: "persistentStoreCoordinatorLocking")
    public static var persistentStoreCoordinatorLockingError: CocoaError.Code { coreDataCode(NSPersistentStoreCoordinatorLockingError) }

    /// Error code reported for persistent store incompatible schema failures.
    public static var persistentStoreIncompatibleSchema: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleSchemaError) }

    /// Deprecated spelling of the persistent store incompatible schema error code.
    @available(*, deprecated, renamed: "persistentStoreIncompatibleSchema")
    public static var persistentStoreIncompatibleSchemaError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleSchemaError) }

    /// Error code reported for persistent store incompatible version hash failures.
    public static var persistentStoreIncompatibleVersionHash: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleVersionHashError) }

    /// Deprecated spelling of the persistent store incompatible version hash error code.
    @available(*, deprecated, renamed: "persistentStoreIncompatibleVersionHash")
    public static var persistentStoreIncompatibleVersionHashError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompatibleVersionHashError) }

    /// Error code reported for persistent store incomplete save failures.
    public static var persistentStoreIncompleteSave: CocoaError.Code { coreDataCode(NSPersistentStoreIncompleteSaveError) }

    /// Deprecated spelling of the persistent store incomplete save error code.
    @available(*, deprecated, renamed: "persistentStoreIncompleteSave")
    public static var persistentStoreIncompleteSaveError: CocoaError.Code { coreDataCode(NSPersistentStoreIncompleteSaveError) }

    /// Error code reported for persistent store invalid type failures.
    public static var persistentStoreInvalidType: CocoaError.Code { coreDataCode(NSPersistentStoreInvalidTypeError) }

    /// Deprecated spelling of the persistent store invalid type error code.
    @available(*, deprecated, renamed: "persistentStoreInvalidType")
    public static var persistentStoreInvalidTypeError: CocoaError.Code { coreDataCode(NSPersistentStoreInvalidTypeError) }

    /// Error code reported for persistent store open failures.
    public static var persistentStoreOpen: CocoaError.Code { coreDataCode(NSPersistentStoreOpenError) }

    /// Deprecated spelling of the persistent store open error code.
    @available(*, deprecated, renamed: "persistentStoreOpen")
    public static var persistentStoreOpenError: CocoaError.Code { coreDataCode(NSPersistentStoreOpenError) }

    /// Error code reported for persistent store operation failures.
    public static var persistentStoreOperation: CocoaError.Code { coreDataCode(NSPersistentStoreOperationError) }

    /// Deprecated spelling of the persistent store operation error code.
    @available(*, deprecated, renamed: "persistentStoreOperation")
    public static var persistentStoreOperationError: CocoaError.Code { coreDataCode(NSPersistentStoreOperationError) }

    /// Error code reported for persistent store save failures.
    public static var persistentStoreSave: CocoaError.Code { coreDataCode(NSPersistentStoreSaveError) }

    /// Error code reported for persistent store save conflicts failures.
    public static var persistentStoreSaveConflicts: CocoaError.Code { coreDataCode(NSPersistentStoreSaveConflictsError) }

    /// Deprecated spelling of the persistent store save conflicts error code.
    @available(*, deprecated, renamed: "persistentStoreSaveConflicts")
    public static var persistentStoreSaveConflictsError: CocoaError.Code { coreDataCode(NSPersistentStoreSaveConflictsError) }

    /// Deprecated spelling of the persistent store save error code.
    @available(*, deprecated, renamed: "persistentStoreSave")
    public static var persistentStoreSaveError: CocoaError.Code { coreDataCode(NSPersistentStoreSaveError) }

    /// Error code reported for persistent store timeout failures.
    public static var persistentStoreTimeout: CocoaError.Code { coreDataCode(NSPersistentStoreTimeoutError) }

    /// Deprecated spelling of the persistent store timeout error code.
    @available(*, deprecated, renamed: "persistentStoreTimeout")
    public static var persistentStoreTimeoutError: CocoaError.Code { coreDataCode(NSPersistentStoreTimeoutError) }

    /// Error code reported for persistent store type mismatch failures.
    public static var persistentStoreTypeMismatch: CocoaError.Code { coreDataCode(NSPersistentStoreTypeMismatchError) }

    /// Deprecated spelling of the persistent store type mismatch error code.
    @available(*, deprecated, renamed: "persistentStoreTypeMismatch")
    public static var persistentStoreTypeMismatchError: CocoaError.Code { coreDataCode(NSPersistentStoreTypeMismatchError) }

    /// Error code reported for persistent store unsupported request type failures.
    public static var persistentStoreUnsupportedRequestType: CocoaError.Code { coreDataCode(NSPersistentStoreUnsupportedRequestTypeError) }

    /// Deprecated spelling of the persistent store unsupported request type error code.
    @available(*, deprecated, renamed: "persistentStoreUnsupportedRequestType")
    public static var persistentStoreUnsupportedRequestTypeError: CocoaError.Code { coreDataCode(NSPersistentStoreUnsupportedRequestTypeError) }

    /// Error code reported for sqlite failures.
    public static var sqlite: CocoaError.Code { coreDataCode(NSSQLiteError) }

    /// Deprecated spelling of the sqlite error code.
    @available(*, deprecated, renamed: "sqlite")
    public static var sqliteError: CocoaError.Code { coreDataCode(NSSQLiteError) }

    /// Error code reported for validation date too late failures.
    public static var validationDateTooLate: CocoaError.Code { coreDataCode(NSValidationDateTooLateError) }

    /// Deprecated spelling of the validation date too late error code.
    @available(*, deprecated, renamed: "validationDateTooLate")
    public static var validationDateTooLateError: CocoaError.Code { coreDataCode(NSValidationDateTooLateError) }

    /// Error code reported for validation date too soon failures.
    public static var validationDateTooSoon: CocoaError.Code { coreDataCode(NSValidationDateTooSoonError) }

    /// Deprecated spelling of the validation date too soon error code.
    @available(*, deprecated, renamed: "validationDateTooSoon")
    public static var validationDateTooSoonError: CocoaError.Code { coreDataCode(NSValidationDateTooSoonError) }

    /// Error code reported for validation invalid date failures.
    public static var validationInvalidDate: CocoaError.Code { coreDataCode(NSValidationInvalidDateError) }

    /// Deprecated spelling of the validation invalid date error code.
    @available(*, deprecated, renamed: "validationInvalidDate")
    public static var validationInvalidDateError: CocoaError.Code { coreDataCode(NSValidationInvalidDateError) }

    /// Error code reported for validation missing mandatory property failures.
    public static var validationMissingMandatoryProperty: CocoaError.Code { coreDataCode(NSValidationMissingMandatoryPropertyError) }

    /// Deprecated spelling of the validation missing mandatory property error code.
    @available(*, deprecated, renamed: "validationMissingMandatoryProperty")
    public static var validationMissingMandatoryPropertyError: CocoaError.Code { coreDataCode(NSValidationMissingMandatoryPropertyError) }

    /// Error code reported for validation multiple errors failures.
    public static var validationMultipleErrors: CocoaError.Code { coreDataCode(NSValidationMultipleErrorsError) }

    /// Deprecated spelling of the validation multiple errors error code.
    @available(*, deprecated, renamed: "validationMultipleErrors")
    public static var validationMultipleErrorsError: CocoaError.Code { coreDataCode(NSValidationMultipleErrorsError) }

    /// Error code reported for validation number too large failures.
    public static var validationNumberTooLarge: CocoaError.Code { coreDataCode(NSValidationNumberTooLargeError) }

    /// Deprecated spelling of the validation number too large error code.
    @available(*, deprecated, renamed: "validationNumberTooLarge")
    public static var validationNumberTooLargeError: CocoaError.Code { coreDataCode(NSValidationNumberTooLargeError) }

    /// Error code reported for validation number too small failures.
    public static var validationNumberTooSmall: CocoaError.Code { coreDataCode(NSValidationNumberTooSmallError) }

    /// Deprecated spelling of the validation number too small error code.
    @available(*, deprecated, renamed: "validationNumberTooSmall")
    public static var validationNumberTooSmallError: CocoaError.Code { coreDataCode(NSValidationNumberTooSmallError) }

    /// Error code reported for validation relationship denied delete failures.
    public static var validationRelationshipDeniedDelete: CocoaError.Code { coreDataCode(NSValidationRelationshipDeniedDeleteError) }

    /// Deprecated spelling of the validation relationship denied delete error code.
    @available(*, deprecated, renamed: "validationRelationshipDeniedDelete")
    public static var validationRelationshipDeniedDeleteError: CocoaError.Code { coreDataCode(NSValidationRelationshipDeniedDeleteError) }

    /// Error code reported for validation relationship exceeds maximum count failures.
    public static var validationRelationshipExceedsMaximumCount: CocoaError.Code { coreDataCode(NSValidationRelationshipExceedsMaximumCountError) }

    /// Deprecated spelling of the validation relationship exceeds maximum count error code.
    @available(*, deprecated, renamed: "validationRelationshipExceedsMaximumCount")
    public static var validationRelationshipExceedsMaximumCountError: CocoaError.Code { coreDataCode(NSValidationRelationshipExceedsMaximumCountError) }

    /// Error code reported for validation relationship lacks minimum count failures.
    public static var validationRelationshipLacksMinimumCount: CocoaError.Code { coreDataCode(NSValidationRelationshipLacksMinimumCountError) }

    /// Deprecated spelling of the validation relationship lacks minimum count error code.
    @available(*, deprecated, renamed: "validationRelationshipLacksMinimumCount")
    public static var validationRelationshipLacksMinimumCountError: CocoaError.Code { coreDataCode(NSValidationRelationshipLacksMinimumCountError) }

    /// Error code reported for validation string pattern matching failures.
    public static var validationStringPatternMatching: CocoaError.Code { coreDataCode(NSValidationStringPatternMatchingError) }

    /// Deprecated spelling of the validation string pattern matching error code.
    @available(*, deprecated, renamed: "validationStringPatternMatching")
    public static var validationStringPatternMatchingError: CocoaError.Code { coreDataCode(NSValidationStringPatternMatchingError) }

    /// Error code reported for validation string too long failures.
    public static var validationStringTooLong: CocoaError.Code { coreDataCode(NSValidationStringTooLongError) }

    /// Deprecated spelling of the validation string too long error code.
    @available(*, deprecated, renamed: "validationStringTooLong")
    public static var validationStringTooLongError: CocoaError.Code { coreDataCode(NSValidationStringTooLongError) }

    /// Error code reported for validation string too short failures.
    public static var validationStringTooShort: CocoaError.Code { coreDataCode(NSValidationStringTooShortError) }

    /// Deprecated spelling of the validation string too short error code.
    @available(*, deprecated, renamed: "validationStringTooShort")
    public static var validationStringTooShortError: CocoaError.Code { coreDataCode(NSValidationStringTooShortError) }

    /// Unavailable capitalized Swift 3 spelling of the core data error code.
    @available(*, unavailable, renamed: "coreData")
    public static var CoreDataError: CocoaError.Code { coreDataCode(NSCoreDataError) }
}

extension CocoaError {
    /// The object that failed validation, if the error records one.
    public var validationObject: Any? {
        userInfo[NSValidationObjectErrorKey]
    }

    /// The key of the property that failed validation.
    public var validationKey: String? {
        userInfo[NSValidationKeyErrorKey] as? String
    }

    /// The predicate that a validated value did not satisfy.
    public var validationPredicate: NSPredicate? {
        userInfo[NSValidationPredicateErrorKey] as? NSPredicate
    }

    /// The value that failed validation.
    public var validationValue: Any? {
        userInfo[NSValidationValueErrorKey]
    }

    /// The persistent stores involved in the failed operation.
    public var affectedStores: [AnyObject]? {
        userInfo[NSAffectedStoresErrorKey] as? [AnyObject]
    }

    /// The managed objects involved in the failed operation.
    public var affectedObjects: [AnyObject]? {
        userInfo[NSAffectedObjectsErrorKey] as? [AnyObject]
    }

    /// The merge conflicts that made a save fail.
    public var persistentStoreSaveConflicts: [NSMergeConflict]? {
        userInfo[NSPersistentStoreSaveConflictsErrorKey] as? [NSMergeConflict]
    }
}
