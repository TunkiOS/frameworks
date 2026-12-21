#pragma once
#import <CoreData/NSPersistentContainer.h>

NS_ASSUME_NONNULL_BEGIN

/// Choices for setting up a container's CloudKit schema.
typedef NS_OPTIONS(NSUInteger, NSPersistentCloudKitContainerSchemaInitializationOptions) {
    /// Create the schema in CloudKit.
    NSPersistentCloudKitContainerSchemaInitializationOptionsNone = 0,

    /// Check that the schema can be made, without sending it to CloudKit.
    NSPersistentCloudKitContainerSchemaInitializationOptionsDryRun = 1 << 1,

    /// Log the schema that would be made.
    NSPersistentCloudKitContainerSchemaInitializationOptionsPrintSchema = 1 << 2
};

#if (!defined(__swift__) && (__has_include(<CloudKit/CKDatabase.h>)))
@class CKRecord;
@class CKRecordID;
#endif

/// A persistent container that mirrors its stores to a CloudKit database.
API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0)) NS_SWIFT_SENDABLE
@interface NSPersistentCloudKitContainer : NSPersistentContainer

/// Creates the CloudKit record types the model needs; returns NO and sets the error on failure.
- (BOOL)initializeCloudKitSchemaWithOptions:(NSPersistentCloudKitContainerSchemaInitializationOptions)options
                                      error:(NSError **)error;

#if (!defined(__swift__) && (__has_include(<CloudKit/CKDatabase.h>)))

/// The CloudKit record that mirrors the object, or nil.
- (nullable CKRecord *)recordForManagedObjectID:(NSManagedObjectID *)managedObjectID;
/// The CloudKit records that mirror the objects, keyed by object identifier.
- (NSDictionary<NSManagedObjectID *, CKRecord *> *)recordsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs;
/// The identifier of the CloudKit record that mirrors the object, or nil.
- (nullable CKRecordID *)recordIDForManagedObjectID:(NSManagedObjectID *)managedObjectID;
/// The identifiers of the CloudKit records that mirror the objects, keyed by object identifier.
- (NSDictionary<NSManagedObjectID *, CKRecordID *> *)recordIDsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs;

#endif

/// Whether the current user may change the record that mirrors the object.
- (BOOL)canUpdateRecordForManagedObjectWithID:(NSManagedObjectID *)objectID NS_SWIFT_NAME(canUpdateRecord(forManagedObjectWith:)) API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));
/// Whether the current user may delete the record that mirrors the object.
- (BOOL)canDeleteRecordForManagedObjectWithID:(NSManagedObjectID *)objectID NS_SWIFT_NAME(canDeleteRecord(forManagedObjectWith:)) API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));

/// Whether objects in the store may be changed by the current user.
- (BOOL)canModifyManagedObjectsInStore:(NSPersistentStore *)store API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));

@end

NS_ASSUME_NONNULL_END
