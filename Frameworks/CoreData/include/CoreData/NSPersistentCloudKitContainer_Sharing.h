#pragma once
#import <CoreData/NSPersistentCloudKitContainer.h>

NS_ASSUME_NONNULL_BEGIN

@class CKContainer;
@class CKRecordZoneID;
@class CKShare;
@class CKRecordZone;
@class CKShareMetadata;
@class CKShareParticipant;
@class CKUserIdentityLookupInfo;

/// Sharing of mirrored objects with other CloudKit users.
@interface NSPersistentCloudKitContainer (Sharing)

#pragma mark - Sharing

/// Accepts the share invitations and imports the shared objects into the store.
- (void)acceptShareInvitationsFromMetadata:(NSArray<CKShareMetadata *> *)metadata
                       intoPersistentStore:(NSPersistentStore *)persistentStore
                                completion:(void(^_Nullable)(NSArray<CKShareMetadata *> * _Nullable acceptedShareMetadatas, NSError * _Nullable acceptOperationError))completion NS_SWIFT_NAME(acceptShareInvitations(from:into:completion:)) API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

/// Deletes the record zone and every local object mirrored from it.
- (void)purgeObjectsAndRecordsInZoneWithID:(CKRecordZoneID *)zoneID
                         inPersistentStore:(nullable NSPersistentStore *)persistentStore
                                completion:(void(^_Nullable)(CKRecordZoneID * _Nullable purgedZoneID, NSError * _Nullable purgeError))completion API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

/// Saves a changed share to CloudKit and to the store.
- (void)persistUpdatedShare:(CKShare *)share
          inPersistentStore:(NSPersistentStore *)persistentStore
                 completion:(void(^ _Nullable)(CKShare * _Nullable persistedShare, NSError * _Nullable persistedShareError))completion API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

/// Looks up share participants for the identity lookups.
- (void)fetchParticipantsMatchingLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)lookupInfos
                         intoPersistentStore:(NSPersistentStore *)persistentStore
                                  completion:(void(^)(NSArray<CKShareParticipant *> * _Nullable fetchedParticipants, NSError * _Nullable fetchError))completion API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

/// The shares that the objects belong to, keyed by object identifier, or nil with an error.
- (nullable NSDictionary<NSManagedObjectID *, CKShare *> *)fetchSharesMatchingObjectIDs:(NSArray<NSManagedObjectID *> *)objectIDs
                                                                                  error:(NSError **)error API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

/// Every share in the store (in every store when nil), or nil with an error.
- (nullable NSArray<CKShare *> *)fetchSharesInPersistentStore:(nullable NSPersistentStore *)persistentStore
                                                        error:(NSError **)error API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

/// Shares the objects, adding them to the given share or to a new one when it is nil.
- (void)shareManagedObjects:(NSArray<NSManagedObject *> *)managedObjects
                    toShare:(nullable CKShare *)share
                 completion:(void(^)(NSSet<NSManagedObjectID *> * _Nullable sharedObjectIDs, CKShare * _Nullable share, CKContainer * _Nullable cloudKitContainer, NSError * _Nullable sharingError))completion API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

@end

NS_ASSUME_NONNULL_END
