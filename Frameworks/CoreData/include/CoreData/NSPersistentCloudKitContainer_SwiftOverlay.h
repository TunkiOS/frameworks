#pragma once
#import <CoreData/NSPersistentCloudKitContainer.h>

#if __swift__

NS_ASSUME_NONNULL_BEGIN

@class CKRecord;
@class CKRecordID;

/// CloudKit record lookups of the container, as seen from Swift.
API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0))
@interface NSPersistentCloudKitContainer (SwiftOverlay)

/// The CloudKit record that mirrors the object, or nil.
- (nullable CKRecord *)recordForManagedObjectID:(NSManagedObjectID *)managedObjectID;
/// The CloudKit records that mirror the objects, keyed by object identifier.
- (NSDictionary<NSManagedObjectID *, CKRecord *> *)recordsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs;
/// The identifier of the CloudKit record that mirrors the object, or nil.
- (nullable CKRecordID *)recordIDForManagedObjectID:(NSManagedObjectID *)managedObjectID;
/// The identifiers of the CloudKit records that mirror the objects, keyed by object identifier.
- (NSDictionary<NSManagedObjectID *, CKRecordID *> *)recordIDsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs;

@end

NS_ASSUME_NONNULL_END

#endif
