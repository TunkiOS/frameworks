#pragma once
#import <Foundation/NSObject.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// userInfo key of an error that groups several: the array of the underlying errors.
COREDATA_EXTERN NSString * const NSDetailedErrorsKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// userInfo key of a validation error: the managed object that failed validation.
COREDATA_EXTERN NSString * const NSValidationObjectErrorKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// userInfo key of a validation error: the name of the property that failed validation.
COREDATA_EXTERN NSString * const NSValidationKeyErrorKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// userInfo key of a validation error: the predicate the value did not satisfy.
COREDATA_EXTERN NSString * const NSValidationPredicateErrorKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// userInfo key of a validation error: the value that was rejected.
COREDATA_EXTERN NSString * const NSValidationValueErrorKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// userInfo key: the persistent stores involved in the error.
COREDATA_EXTERN NSString * const NSAffectedStoresErrorKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// userInfo key: the managed objects involved in the error.
COREDATA_EXTERN NSString * const NSAffectedObjectsErrorKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// userInfo key of a save-conflict error: the array of merge conflicts found.
COREDATA_EXTERN NSString * const NSPersistentStoreSaveConflictsErrorKey API_AVAILABLE(macosx(10.7),ios(5.0));

/// Error domain of errors passed up from the SQLite library, whose codes are SQLite's own.
COREDATA_EXTERN NSString * const NSSQLiteErrorDomain API_AVAILABLE(macosx(10.5),ios(3.0));

/// Codes of the framework's errors in the Cocoa error domain.
enum : NSInteger {
    /// A managed object failed validation, for an unspecified reason.
    NSManagedObjectValidationError                   = 1550,
    /// A managed object broke a uniqueness constraint.
    NSManagedObjectConstraintValidationError         = 1551,
    /// More than one validation failure; the detailed errors key lists them.
    NSValidationMultipleErrorsError                  = 1560,
    /// A required property has no value.
    NSValidationMissingMandatoryPropertyError        = 1570,
    /// A to-many relationship holds fewer objects than its minimum.
    NSValidationRelationshipLacksMinimumCountError   = 1580,
    /// A to-many relationship holds more objects than its maximum.
    NSValidationRelationshipExceedsMaximumCountError = 1590,
    /// Deleting the object was refused by a deny delete rule.
    NSValidationRelationshipDeniedDeleteError        = 1600,
    /// A number is above its allowed maximum.
    NSValidationNumberTooLargeError                  = 1610,
    /// A number is below its allowed minimum.
    NSValidationNumberTooSmallError                  = 1620,
    /// A date is after its allowed maximum.
    NSValidationDateTooLateError                     = 1630,
    /// A date is before its allowed minimum.
    NSValidationDateTooSoonError                     = 1640,
    /// A date value is not valid.
    NSValidationInvalidDateError                     = 1650,
    /// A string is longer than its allowed maximum.
    NSValidationStringTooLongError                   = 1660,
    /// A string is shorter than its allowed minimum.
    NSValidationStringTooShortError                  = 1670,
    /// A string does not match its required pattern.
    NSValidationStringPatternMatchingError           = 1680,
    /// A URI value is not valid.
    NSValidationInvalidURIError                      = 1690,

    /// A managed object context could not be locked.
    NSManagedObjectContextLockingError               = 132000,
    /// A persistent store coordinator could not be locked.
    NSPersistentStoreCoordinatorLockingError         = 132010,

    /// An object refers to another that does not exist.
    NSManagedObjectReferentialIntegrityError         = 133000,
    /// An object relates to one in a store it cannot be saved to.
    NSManagedObjectExternalRelationshipError         = 133010,
    /// Changes could not be merged during a save.
    NSManagedObjectMergeError                        = 133020,
    /// Changes could not be merged because of a uniqueness constraint.
    NSManagedObjectConstraintMergeError              = 133021,

    /// The store type is not known.
    NSPersistentStoreInvalidTypeError                = 134000,
    /// The store's contents do not match the type it was opened with.
    NSPersistentStoreTypeMismatchError               = 134010,
    /// The store's schema does not fit the model.
    NSPersistentStoreIncompatibleSchemaError         = 134020,
    /// The store failed to save.
    NSPersistentStoreSaveError                       = 134030,
    /// Some of the stores failed to save.
    NSPersistentStoreIncompleteSaveError             = 134040,
    /// Saving found conflicts with the store's contents.
    NSPersistentStoreSaveConflictsError              = 134050,

    /// A general framework error.
    NSCoreDataError                                  = 134060,
    /// An operation on the store failed.
    NSPersistentStoreOperationError                  = 134070,
    /// The store could not be opened.
    NSPersistentStoreOpenError                       = 134080,
    /// The store did not answer in time.
    NSPersistentStoreTimeoutError                    = 134090,
    /// The store does not handle this kind of request.
    NSPersistentStoreUnsupportedRequestTypeError     = 134091,

    /// The store's entity version hashes do not match the model.
    NSPersistentStoreIncompatibleVersionHashError    = 134100,
    /// A migration failed.
    NSMigrationError                                 = 134110,
    /// A migration would break a uniqueness constraint.
    NSMigrationConstraintViolationError              = 134111,
    /// A migration was cancelled.
    NSMigrationCancelledError                        = 134120,
    /// The model the store was made with could not be found.
    NSMigrationMissingSourceModelError               = 134130,
    /// No mapping model for the migration could be found.
    NSMigrationMissingMappingModelError              = 134140,
    /// The source store of a migration failed.
    NSMigrationManagerSourceStoreError               = 134150,
    /// The destination store of a migration failed.
    NSMigrationManagerDestinationStoreError          = 134160,
    /// An entity migration policy reported a failure.
    NSEntityMigrationPolicyError                     = 134170,

    /// The SQLite library reported a failure.
    NSSQLiteError                                    = 134180,

    /// A mapping model could not be inferred.
    NSInferredMappingModelError                      = 134190,
    /// Importing external records failed.
    NSExternalRecordImportError                      = 134200,

    /// A persistent history token no longer refers to retained history.
    NSPersistentHistoryTokenExpiredError             = 134301,
    /// A referenced managed object model could not be found.
    NSManagedObjectModelReferenceNotFoundError       = 134504,
    /// A staged migration was built for another framework version.
    NSStagedMigrationFrameworkVersionMismatchError   = 134505,
    /// A staged migration would move a store to an older model.
    NSStagedMigrationBackwardMigrationError          = 134506
};

NS_ASSUME_NONNULL_END
