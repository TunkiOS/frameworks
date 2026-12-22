// Placeholder bodies for what CloudKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CloudKit/CloudKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CloudKit: %s is not implemented\n", name);
    abort();
}


@implementation CKAcceptSharesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithShareMetadatas:(nonnull NSArray<CKShareMetadata *> *)shareMetadatas { Stop(__func__); }
- (NSArray<CKShareMetadata *> *)shareMetadatas { Stop(__func__); }
- (void)setShareMetadatas:(NSArray<CKShareMetadata *> *)value { Stop(__func__); }
- (void (^)(CKShareMetadata * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable))perShareCompletionBlock { Stop(__func__); }
- (void)setPerShareCompletionBlock:(void (^)(CKShareMetadata * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))acceptSharesCompletionBlock { Stop(__func__); }
- (void)setAcceptSharesCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKAllowedSharingOptions
- (nonnull instancetype)initWithAllowedParticipantPermissionOptions:(CKSharingParticipantPermissionOption)allowedParticipantPermissionOptions allowedParticipantAccessOptions:(CKSharingParticipantAccessOption)allowedParticipantAccessOptions { Stop(__func__); }
- (CKSharingParticipantPermissionOption)allowedParticipantPermissionOptions { Stop(__func__); }
- (void)setAllowedParticipantPermissionOptions:(CKSharingParticipantPermissionOption)value { Stop(__func__); }
- (CKSharingParticipantAccessOption)allowedParticipantAccessOptions { Stop(__func__); }
- (void)setAllowedParticipantAccessOptions:(CKSharingParticipantAccessOption)value { Stop(__func__); }
- (BOOL)allowsParticipantsToInviteOthers { Stop(__func__); }
- (void)setAllowsParticipantsToInviteOthers:(BOOL)value { Stop(__func__); }
+ (CKAllowedSharingOptions *)standardOptions { Stop(__func__); }
- (BOOL)allowsAccessRequests { Stop(__func__); }
- (void)setAllowsAccessRequests:(BOOL)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKAsset
- (nonnull instancetype)initWithFileURL:(nonnull NSURL *)fileURL { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
@end

@implementation CKContainer
+ (nonnull CKContainer *)defaultContainer { Stop(__func__); }
+ (nonnull CKContainer *)containerWithIdentifier:(nonnull NSString *)containerIdentifier { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
- (void)addOperation:(nonnull CKOperation *)operation { Stop(__func__); }
- (CKDatabase *)privateCloudDatabase { Stop(__func__); }
- (CKDatabase *)publicCloudDatabase { Stop(__func__); }
- (CKDatabase *)sharedCloudDatabase { Stop(__func__); }
- (nonnull CKDatabase *)databaseWithDatabaseScope:(CKDatabaseScope)databaseScope { Stop(__func__); }
- (void)accountStatusWithCompletionHandler:(nonnull void (^)(CKAccountStatus, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)statusForApplicationPermission:(CKApplicationPermissions)applicationPermission completionHandler:(nonnull CKApplicationPermissionBlock)completionHandler { Stop(__func__); }
- (void)requestApplicationPermission:(CKApplicationPermissions)applicationPermission completionHandler:(nonnull CKApplicationPermissionBlock)completionHandler { Stop(__func__); }
- (void)fetchUserRecordIDWithCompletionHandler:(nonnull void (^)(CKRecordID * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)discoverAllIdentitiesWithCompletionHandler:(nonnull void (^)(NSArray<CKUserIdentity *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)discoverUserIdentityWithEmailAddress:(nonnull NSString *)email completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)discoverUserIdentityWithPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)discoverUserIdentityWithUserRecordID:(nonnull CKRecordID *)userRecordID completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchShareParticipantWithEmailAddress:(nonnull NSString *)emailAddress completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchShareParticipantWithPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchShareParticipantWithUserRecordID:(nonnull CKRecordID *)userRecordID completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchShareMetadataWithURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(CKShareMetadata * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)acceptShareMetadata:(nonnull CKShareMetadata *)metadata completionHandler:(nonnull void (^)(CKShare * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchAllLongLivedOperationIDsWithCompletionHandler:(nonnull void (^)(NSArray<CKOperationID> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchLongLivedOperationWithID:(nonnull CKOperationID)operationID completionHandler:(nonnull void (^)(CKOperation * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation CKDatabase
- (void)addOperation:(nonnull CKDatabaseOperation *)operation { Stop(__func__); }
- (CKDatabaseScope)databaseScope { Stop(__func__); }
- (void)fetchRecordWithID:(nonnull CKRecordID *)recordID completionHandler:(nonnull void (^)(CKRecord * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveRecord:(nonnull CKRecord *)record completionHandler:(nonnull void (^)(CKRecord * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteRecordWithID:(nonnull CKRecordID *)recordID completionHandler:(nonnull void (^)(CKRecordID * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)performQuery:(nonnull CKQuery *)query inZoneWithID:(nullable CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(NSArray<CKRecord *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchAllRecordZonesWithCompletionHandler:(nonnull void (^)(NSArray<CKRecordZone *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchRecordZoneWithID:(nonnull CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(CKRecordZone * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveRecordZone:(nonnull CKRecordZone *)zone completionHandler:(nonnull void (^)(CKRecordZone * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteRecordZoneWithID:(nonnull CKRecordZoneID *)zoneID completionHandler:(nonnull void (^)(CKRecordZoneID * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchSubscriptionWithID:(nonnull CKSubscriptionID)subscriptionID completionHandler:(nonnull void (^)(CKSubscription * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchAllSubscriptionsWithCompletionHandler:(nonnull void (^)(NSArray<CKSubscription *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveSubscription:(nonnull CKSubscription *)subscription completionHandler:(nonnull void (^)(CKSubscription * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteSubscriptionWithID:(nonnull CKSubscriptionID)subscriptionID completionHandler:(nonnull void (^)(CKSubscriptionID _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation CKDatabaseNotification
- (CKDatabaseScope)databaseScope { Stop(__func__); }
@end

@implementation CKDatabaseOperation
- (CKDatabase *)database { Stop(__func__); }
- (void)setDatabase:(CKDatabase *)value { Stop(__func__); }
@end

@implementation CKDatabaseSubscription
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull instancetype)initWithSubscriptionID:(nonnull CKSubscriptionID)subscriptionID { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (CKRecordType)recordType { Stop(__func__); }
- (void)setRecordType:(CKRecordType)value { Stop(__func__); }
@end

@implementation CKDiscoverAllUserIdentitiesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (void (^)(CKUserIdentity * _Nonnull))userIdentityDiscoveredBlock { Stop(__func__); }
- (void)setUserIdentityDiscoveredBlock:(void (^)(CKUserIdentity * _Nonnull))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))discoverAllUserIdentitiesCompletionBlock { Stop(__func__); }
- (void)setDiscoverAllUserIdentitiesCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKDiscoverUserIdentitiesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithUserIdentityLookupInfos:(nonnull NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos { Stop(__func__); }
- (NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos { Stop(__func__); }
- (void)setUserIdentityLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)value { Stop(__func__); }
- (void (^)(CKUserIdentity * _Nonnull __strong, CKUserIdentityLookupInfo * _Nonnull))userIdentityDiscoveredBlock { Stop(__func__); }
- (void)setUserIdentityDiscoveredBlock:(void (^)(CKUserIdentity * _Nonnull __strong, CKUserIdentityLookupInfo * _Nonnull))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))discoverUserIdentitiesCompletionBlock { Stop(__func__); }
- (void)setDiscoverUserIdentitiesCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchDatabaseChangesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithPreviousServerChangeToken:(nullable CKServerChangeToken *)previousServerChangeToken { Stop(__func__); }
- (CKServerChangeToken *)previousServerChangeToken { Stop(__func__); }
- (void)setPreviousServerChangeToken:(CKServerChangeToken *)value { Stop(__func__); }
- (NSUInteger)resultsLimit { Stop(__func__); }
- (void)setResultsLimit:(NSUInteger)value { Stop(__func__); }
- (BOOL)fetchAllChanges { Stop(__func__); }
- (void)setFetchAllChanges:(BOOL)value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull))recordZoneWithIDChangedBlock { Stop(__func__); }
- (void)setRecordZoneWithIDChangedBlock:(void (^)(CKRecordZoneID * _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull))recordZoneWithIDWasDeletedBlock { Stop(__func__); }
- (void)setRecordZoneWithIDWasDeletedBlock:(void (^)(CKRecordZoneID * _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull))recordZoneWithIDWasPurgedBlock { Stop(__func__); }
- (void)setRecordZoneWithIDWasPurgedBlock:(void (^)(CKRecordZoneID * _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull))recordZoneWithIDWasDeletedDueToUserEncryptedDataResetBlock { Stop(__func__); }
- (void)setRecordZoneWithIDWasDeletedDueToUserEncryptedDataResetBlock:(void (^)(CKRecordZoneID * _Nonnull))value { Stop(__func__); }
- (void (^)(CKServerChangeToken * _Nonnull))changeTokenUpdatedBlock { Stop(__func__); }
- (void)setChangeTokenUpdatedBlock:(void (^)(CKServerChangeToken * _Nonnull))value { Stop(__func__); }
- (void (^)(CKServerChangeToken * _Nullable __strong, BOOL, NSError * _Nullable))fetchDatabaseChangesCompletionBlock { Stop(__func__); }
- (void)setFetchDatabaseChangesCompletionBlock:(void (^)(CKServerChangeToken * _Nullable __strong, BOOL, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchNotificationChangesOperation
@end

@implementation CKFetchRecordChangesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithRecordZoneID:(nonnull CKRecordZoneID *)recordZoneID previousServerChangeToken:(nullable CKServerChangeToken *)previousServerChangeToken { Stop(__func__); }
- (CKRecordZoneID *)recordZoneID { Stop(__func__); }
- (void)setRecordZoneID:(CKRecordZoneID *)value { Stop(__func__); }
- (CKServerChangeToken *)previousServerChangeToken { Stop(__func__); }
- (void)setPreviousServerChangeToken:(CKServerChangeToken *)value { Stop(__func__); }
- (NSUInteger)resultsLimit { Stop(__func__); }
- (void)setResultsLimit:(NSUInteger)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)desiredKeys { Stop(__func__); }
- (void)setDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (void (^)(CKRecord * _Nonnull))recordChangedBlock { Stop(__func__); }
- (void)setRecordChangedBlock:(void (^)(CKRecord * _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull))recordWithIDWasDeletedBlock { Stop(__func__); }
- (void)setRecordWithIDWasDeletedBlock:(void (^)(CKRecordID * _Nonnull))value { Stop(__func__); }
- (BOOL)moreComing { Stop(__func__); }
- (void (^)(CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, NSError * _Nullable))fetchRecordChangesCompletionBlock { Stop(__func__); }
- (void)setFetchRecordChangesCompletionBlock:(void (^)(CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchRecordZoneChangesConfiguration
- (CKServerChangeToken *)previousServerChangeToken { Stop(__func__); }
- (void)setPreviousServerChangeToken:(CKServerChangeToken *)value { Stop(__func__); }
- (NSUInteger)resultsLimit { Stop(__func__); }
- (void)setResultsLimit:(NSUInteger)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)desiredKeys { Stop(__func__); }
- (void)setDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKFetchRecordZoneChangesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)recordZoneIDs configurationsByRecordZoneID:(nullable NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *)configurationsByRecordZoneID { Stop(__func__); }
- (NSArray<CKRecordZoneID *> *)recordZoneIDs { Stop(__func__); }
- (void)setRecordZoneIDs:(NSArray<CKRecordZoneID *> *)value { Stop(__func__); }
- (NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *)configurationsByRecordZoneID { Stop(__func__); }
- (void)setConfigurationsByRecordZoneID:(NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesConfiguration *> *)value { Stop(__func__); }
- (BOOL)fetchAllChanges { Stop(__func__); }
- (void)setFetchAllChanges:(BOOL)value { Stop(__func__); }
- (void (^)(CKRecord * _Nonnull))recordChangedBlock { Stop(__func__); }
- (void)setRecordChangedBlock:(void (^)(CKRecord * _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable))recordWasChangedBlock { Stop(__func__); }
- (void)setRecordWasChangedBlock:(void (^)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, CKRecordType _Nonnull))recordWithIDWasDeletedBlock { Stop(__func__); }
- (void)setRecordWithIDWasDeletedBlock:(void (^)(CKRecordID * _Nonnull __strong, CKRecordType _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable))recordZoneChangeTokensUpdatedBlock { Stop(__func__); }
- (void)setRecordZoneChangeTokensUpdatedBlock:(void (^)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable))value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, BOOL, NSError * _Nullable))recordZoneFetchCompletionBlock { Stop(__func__); }
- (void)setRecordZoneFetchCompletionBlock:(void (^)(CKRecordZoneID * _Nonnull __strong, CKServerChangeToken * _Nullable __strong, NSData * _Nullable __strong, BOOL, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))fetchRecordZoneChangesCompletionBlock { Stop(__func__); }
- (void)setFetchRecordZoneChangesCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)recordZoneIDs optionsByRecordZoneID:(nullable NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *)optionsByRecordZoneID { Stop(__func__); }
- (NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *)optionsByRecordZoneID { Stop(__func__); }
- (void)setOptionsByRecordZoneID:(NSDictionary<CKRecordZoneID *,CKFetchRecordZoneChangesOptions *> *)value { Stop(__func__); }
@end

@implementation CKFetchRecordZoneChangesOptions
- (CKServerChangeToken *)previousServerChangeToken { Stop(__func__); }
- (void)setPreviousServerChangeToken:(CKServerChangeToken *)value { Stop(__func__); }
- (NSUInteger)resultsLimit { Stop(__func__); }
- (void)setResultsLimit:(NSUInteger)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)desiredKeys { Stop(__func__); }
- (void)setDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKFetchRecordZonesOperation
+ (nonnull instancetype)fetchAllRecordZonesOperation { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithRecordZoneIDs:(nonnull NSArray<CKRecordZoneID *> *)zoneIDs { Stop(__func__); }
- (NSArray<CKRecordZoneID *> *)recordZoneIDs { Stop(__func__); }
- (void)setRecordZoneIDs:(NSArray<CKRecordZoneID *> *)value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable))perRecordZoneCompletionBlock { Stop(__func__); }
- (void)setPerRecordZoneCompletionBlock:(void (^)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSDictionary<CKRecordZoneID *,CKRecordZone *> * _Nullable __strong, NSError * _Nullable))fetchRecordZonesCompletionBlock { Stop(__func__); }
- (void)setFetchRecordZonesCompletionBlock:(void (^)(NSDictionary<CKRecordZoneID *,CKRecordZone *> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchRecordsOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithRecordIDs:(nonnull NSArray<CKRecordID *> *)recordIDs { Stop(__func__); }
+ (nonnull instancetype)fetchCurrentUserRecordOperation { Stop(__func__); }
- (NSArray<CKRecordID *> *)recordIDs { Stop(__func__); }
- (void)setRecordIDs:(NSArray<CKRecordID *> *)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)desiredKeys { Stop(__func__); }
- (void)setDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, double))perRecordProgressBlock { Stop(__func__); }
- (void)setPerRecordProgressBlock:(void (^)(CKRecordID * _Nonnull __strong, double))value { Stop(__func__); }
- (void (^)(CKRecord * _Nullable __strong, CKRecordID * _Nullable __strong, NSError * _Nullable))perRecordCompletionBlock { Stop(__func__); }
- (void)setPerRecordCompletionBlock:(void (^)(CKRecord * _Nullable __strong, CKRecordID * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSDictionary<CKRecordID *,CKRecord *> * _Nullable __strong, NSError * _Nullable))fetchRecordsCompletionBlock { Stop(__func__); }
- (void)setFetchRecordsCompletionBlock:(void (^)(NSDictionary<CKRecordID *,CKRecord *> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchShareMetadataOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithShareURLs:(nonnull NSArray<NSURL *> *)shareURLs { Stop(__func__); }
- (NSArray<NSURL *> *)shareURLs { Stop(__func__); }
- (void)setShareURLs:(NSArray<NSURL *> *)value { Stop(__func__); }
- (BOOL)shouldFetchRootRecord { Stop(__func__); }
- (void)setShouldFetchRootRecord:(BOOL)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)rootRecordDesiredKeys { Stop(__func__); }
- (void)setRootRecordDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (void (^)(NSURL * _Nonnull __strong, CKShareMetadata * _Nullable __strong, NSError * _Nullable))perShareMetadataBlock { Stop(__func__); }
- (void)setPerShareMetadataBlock:(void (^)(NSURL * _Nonnull __strong, CKShareMetadata * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))fetchShareMetadataCompletionBlock { Stop(__func__); }
- (void)setFetchShareMetadataCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchShareParticipantsOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithUserIdentityLookupInfos:(nonnull NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos { Stop(__func__); }
- (NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos { Stop(__func__); }
- (void)setUserIdentityLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)value { Stop(__func__); }
- (void (^)(CKShareParticipant * _Nonnull))shareParticipantFetchedBlock { Stop(__func__); }
- (void)setShareParticipantFetchedBlock:(void (^)(CKShareParticipant * _Nonnull))value { Stop(__func__); }
- (void (^)(CKUserIdentityLookupInfo * _Nonnull __strong, CKShareParticipant * _Nullable __strong, NSError * _Nullable))perShareParticipantCompletionBlock { Stop(__func__); }
- (void)setPerShareParticipantCompletionBlock:(void (^)(CKUserIdentityLookupInfo * _Nonnull __strong, CKShareParticipant * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))fetchShareParticipantsCompletionBlock { Stop(__func__); }
- (void)setFetchShareParticipantsCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchSubscriptionsOperation
+ (nonnull instancetype)fetchAllSubscriptionsOperation { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithSubscriptionIDs:(nonnull NSArray<CKSubscriptionID> *)subscriptionIDs { Stop(__func__); }
- (NSArray<CKSubscriptionID> *)subscriptionIDs { Stop(__func__); }
- (void)setSubscriptionIDs:(NSArray<CKSubscriptionID> *)value { Stop(__func__); }
- (void (^)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable))perSubscriptionCompletionBlock { Stop(__func__); }
- (void)setPerSubscriptionCompletionBlock:(void (^)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSDictionary<CKSubscriptionID,CKSubscription *> * _Nullable __strong, NSError * _Nullable))fetchSubscriptionCompletionBlock { Stop(__func__); }
- (void)setFetchSubscriptionCompletionBlock:(void (^)(NSDictionary<CKSubscriptionID,CKSubscription *> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKFetchWebAuthTokenOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithAPIToken:(nonnull NSString *)APIToken { Stop(__func__); }
- (NSString *)APIToken { Stop(__func__); }
- (void)setAPIToken:(NSString *)value { Stop(__func__); }
- (void (^)(NSString * _Nullable __strong, NSError * _Nullable))fetchWebAuthTokenCompletionBlock { Stop(__func__); }
- (void)setFetchWebAuthTokenCompletionBlock:(void (^)(NSString * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKLocationSortDescriptor
- (nonnull instancetype)initWithKey:(nonnull NSString *)key relativeLocation:(nonnull CLLocation *)relativeLocation { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (CLLocation *)relativeLocation { Stop(__func__); }
@end

@implementation CKMarkNotificationsReadOperation
@end

@implementation CKModifyBadgeOperation
@end

@implementation CKModifyRecordZonesOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithRecordZonesToSave:(nullable NSArray<CKRecordZone *> *)recordZonesToSave recordZoneIDsToDelete:(nullable NSArray<CKRecordZoneID *> *)recordZoneIDsToDelete { Stop(__func__); }
- (NSArray<CKRecordZone *> *)recordZonesToSave { Stop(__func__); }
- (void)setRecordZonesToSave:(NSArray<CKRecordZone *> *)value { Stop(__func__); }
- (NSArray<CKRecordZoneID *> *)recordZoneIDsToDelete { Stop(__func__); }
- (void)setRecordZoneIDsToDelete:(NSArray<CKRecordZoneID *> *)value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable))perRecordZoneSaveBlock { Stop(__func__); }
- (void)setPerRecordZoneSaveBlock:(void (^)(CKRecordZoneID * _Nonnull __strong, CKRecordZone * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKRecordZoneID * _Nonnull __strong, NSError * _Nullable))perRecordZoneDeleteBlock { Stop(__func__); }
- (void)setPerRecordZoneDeleteBlock:(void (^)(CKRecordZoneID * _Nonnull __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSArray<CKRecordZone *> * _Nullable __strong, NSArray<CKRecordZoneID *> * _Nullable __strong, NSError * _Nullable))modifyRecordZonesCompletionBlock { Stop(__func__); }
- (void)setModifyRecordZonesCompletionBlock:(void (^)(NSArray<CKRecordZone *> * _Nullable __strong, NSArray<CKRecordZoneID *> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKModifyRecordsOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithRecordsToSave:(nullable NSArray<CKRecord *> *)records recordIDsToDelete:(nullable NSArray<CKRecordID *> *)recordIDs { Stop(__func__); }
- (NSArray<CKRecord *> *)recordsToSave { Stop(__func__); }
- (void)setRecordsToSave:(NSArray<CKRecord *> *)value { Stop(__func__); }
- (NSArray<CKRecordID *> *)recordIDsToDelete { Stop(__func__); }
- (void)setRecordIDsToDelete:(NSArray<CKRecordID *> *)value { Stop(__func__); }
- (CKRecordSavePolicy)savePolicy { Stop(__func__); }
- (void)setSavePolicy:(CKRecordSavePolicy)value { Stop(__func__); }
- (NSData *)clientChangeTokenData { Stop(__func__); }
- (void)setClientChangeTokenData:(NSData *)value { Stop(__func__); }
- (BOOL)atomic { Stop(__func__); }
- (void)setAtomic:(BOOL)value { Stop(__func__); }
- (void (^)(CKRecord * _Nonnull __strong, double))perRecordProgressBlock { Stop(__func__); }
- (void)setPerRecordProgressBlock:(void (^)(CKRecord * _Nonnull __strong, double))value { Stop(__func__); }
- (void (^)(CKRecord * _Nonnull __strong, NSError * _Nullable))perRecordCompletionBlock { Stop(__func__); }
- (void)setPerRecordCompletionBlock:(void (^)(CKRecord * _Nonnull __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable))perRecordSaveBlock { Stop(__func__); }
- (void)setPerRecordSaveBlock:(void (^)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, NSError * _Nullable))perRecordDeleteBlock { Stop(__func__); }
- (void)setPerRecordDeleteBlock:(void (^)(CKRecordID * _Nonnull __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSArray<CKRecord *> * _Nullable __strong, NSArray<CKRecordID *> * _Nullable __strong, NSError * _Nullable))modifyRecordsCompletionBlock { Stop(__func__); }
- (void)setModifyRecordsCompletionBlock:(void (^)(NSArray<CKRecord *> * _Nullable __strong, NSArray<CKRecordID *> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKModifySubscriptionsOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithSubscriptionsToSave:(nullable NSArray<CKSubscription *> *)subscriptionsToSave subscriptionIDsToDelete:(nullable NSArray<CKSubscriptionID> *)subscriptionIDsToDelete { Stop(__func__); }
- (NSArray<CKSubscription *> *)subscriptionsToSave { Stop(__func__); }
- (void)setSubscriptionsToSave:(NSArray<CKSubscription *> *)value { Stop(__func__); }
- (NSArray<CKSubscriptionID> *)subscriptionIDsToDelete { Stop(__func__); }
- (void)setSubscriptionIDsToDelete:(NSArray<CKSubscriptionID> *)value { Stop(__func__); }
- (void (^)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable))perSubscriptionSaveBlock { Stop(__func__); }
- (void)setPerSubscriptionSaveBlock:(void (^)(CKSubscriptionID _Nonnull __strong, CKSubscription * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKSubscriptionID _Nonnull __strong, NSError * _Nullable))perSubscriptionDeleteBlock { Stop(__func__); }
- (void)setPerSubscriptionDeleteBlock:(void (^)(CKSubscriptionID _Nonnull __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSArray<CKSubscription *> * _Nullable __strong, NSArray<CKSubscriptionID> * _Nullable __strong, NSError * _Nullable))modifySubscriptionsCompletionBlock { Stop(__func__); }
- (void)setModifySubscriptionsCompletionBlock:(void (^)(NSArray<CKSubscription *> * _Nullable __strong, NSArray<CKSubscriptionID> * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKNotification
+ (nullable instancetype)notificationFromRemoteNotificationDictionary:(nonnull NSDictionary *)notificationDictionary { Stop(__func__); }
- (CKNotificationType)notificationType { Stop(__func__); }
- (CKNotificationID *)notificationID { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
- (CKRecordID *)subscriptionOwnerUserRecordID { Stop(__func__); }
- (BOOL)isPruned { Stop(__func__); }
- (CKSubscriptionID)subscriptionID { Stop(__func__); }
- (NSString *)alertBody { Stop(__func__); }
- (NSString *)alertLocalizationKey { Stop(__func__); }
- (NSArray<NSString *> *)alertLocalizationArgs { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)titleLocalizationKey { Stop(__func__); }
- (NSArray<NSString *> *)titleLocalizationArgs { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (NSString *)subtitleLocalizationKey { Stop(__func__); }
- (NSArray<NSString *> *)subtitleLocalizationArgs { Stop(__func__); }
- (NSString *)alertActionLocalizationKey { Stop(__func__); }
- (NSString *)alertLaunchImage { Stop(__func__); }
- (NSNumber *)badge { Stop(__func__); }
- (NSString *)soundName { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
@end

@implementation CKNotificationID
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CKNotificationInfo
- (NSString *)alertBody { Stop(__func__); }
- (void)setAlertBody:(NSString *)value { Stop(__func__); }
- (NSString *)alertLocalizationKey { Stop(__func__); }
- (void)setAlertLocalizationKey:(NSString *)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)alertLocalizationArgs { Stop(__func__); }
- (void)setAlertLocalizationArgs:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)titleLocalizationKey { Stop(__func__); }
- (void)setTitleLocalizationKey:(NSString *)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)titleLocalizationArgs { Stop(__func__); }
- (void)setTitleLocalizationArgs:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (NSString *)subtitleLocalizationKey { Stop(__func__); }
- (void)setSubtitleLocalizationKey:(NSString *)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)subtitleLocalizationArgs { Stop(__func__); }
- (void)setSubtitleLocalizationArgs:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (NSString *)alertActionLocalizationKey { Stop(__func__); }
- (void)setAlertActionLocalizationKey:(NSString *)value { Stop(__func__); }
- (NSString *)alertLaunchImage { Stop(__func__); }
- (void)setAlertLaunchImage:(NSString *)value { Stop(__func__); }
- (NSString *)soundName { Stop(__func__); }
- (void)setSoundName:(NSString *)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)desiredKeys { Stop(__func__); }
- (void)setDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (BOOL)shouldBadge { Stop(__func__); }
- (void)setShouldBadge:(BOOL)value { Stop(__func__); }
- (BOOL)shouldSendContentAvailable { Stop(__func__); }
- (void)setShouldSendContentAvailable:(BOOL)value { Stop(__func__); }
- (BOOL)shouldSendMutableContent { Stop(__func__); }
- (void)setShouldSendMutableContent:(BOOL)value { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (void)setCategory:(NSString *)value { Stop(__func__); }
- (NSString *)collapseIDKey { Stop(__func__); }
- (void)setCollapseIDKey:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKOperation
- (nonnull instancetype)init { Stop(__func__); }
- (CKOperationConfiguration *)configuration { Stop(__func__); }
- (void)setConfiguration:(CKOperationConfiguration *)value { Stop(__func__); }
- (CKOperationGroup *)group { Stop(__func__); }
- (void)setGroup:(CKOperationGroup *)value { Stop(__func__); }
- (CKOperationID)operationID { Stop(__func__); }
- (void (^)(void))longLivedOperationWasPersistedBlock { Stop(__func__); }
- (void)setLongLivedOperationWasPersistedBlock:(void (^)(void))value { Stop(__func__); }
- (CKContainer *)container { Stop(__func__); }
- (void)setContainer:(CKContainer *)value { Stop(__func__); }
- (BOOL)allowsCellularAccess { Stop(__func__); }
- (void)setAllowsCellularAccess:(BOOL)value { Stop(__func__); }
- (BOOL)isLongLived { Stop(__func__); }
- (void)setLongLived:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)timeoutIntervalForRequest { Stop(__func__); }
- (void)setTimeoutIntervalForRequest:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)timeoutIntervalForResource { Stop(__func__); }
- (void)setTimeoutIntervalForResource:(NSTimeInterval)value { Stop(__func__); }
@end

@implementation CKOperationConfiguration
- (CKContainer *)container { Stop(__func__); }
- (void)setContainer:(CKContainer *)value { Stop(__func__); }
- (NSQualityOfService)qualityOfService { Stop(__func__); }
- (void)setQualityOfService:(NSQualityOfService)value { Stop(__func__); }
- (BOOL)allowsCellularAccess { Stop(__func__); }
- (void)setAllowsCellularAccess:(BOOL)value { Stop(__func__); }
- (BOOL)isLongLived { Stop(__func__); }
- (void)setLongLived:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)timeoutIntervalForRequest { Stop(__func__); }
- (void)setTimeoutIntervalForRequest:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)timeoutIntervalForResource { Stop(__func__); }
- (void)setTimeoutIntervalForResource:(NSTimeInterval)value { Stop(__func__); }
@end

@implementation CKOperationGroup
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (NSString *)operationGroupID { Stop(__func__); }
- (CKOperationConfiguration *)defaultConfiguration { Stop(__func__); }
- (void)setDefaultConfiguration:(CKOperationConfiguration *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSUInteger)quantity { Stop(__func__); }
- (void)setQuantity:(NSUInteger)value { Stop(__func__); }
- (CKOperationGroupTransferSize)expectedSendSize { Stop(__func__); }
- (void)setExpectedSendSize:(CKOperationGroupTransferSize)value { Stop(__func__); }
- (CKOperationGroupTransferSize)expectedReceiveSize { Stop(__func__); }
- (void)setExpectedReceiveSize:(CKOperationGroupTransferSize)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKQuery
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate { Stop(__func__); }
- (CKRecordType)recordType { Stop(__func__); }
- (NSPredicate *)predicate { Stop(__func__); }
- (NSArray<NSSortDescriptor *> *)sortDescriptors { Stop(__func__); }
- (void)setSortDescriptors:(NSArray<NSSortDescriptor *> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKQueryCursor
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CKQueryNotification
- (CKQueryNotificationReason)queryNotificationReason { Stop(__func__); }
- (NSDictionary<NSString *,id> *)recordFields { Stop(__func__); }
- (CKRecordID *)recordID { Stop(__func__); }
- (CKDatabaseScope)databaseScope { Stop(__func__); }
@end

@implementation CKQueryOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithQuery:(nonnull CKQuery *)query { Stop(__func__); }
- (nonnull instancetype)initWithCursor:(nonnull CKQueryCursor *)cursor { Stop(__func__); }
- (CKQuery *)query { Stop(__func__); }
- (void)setQuery:(CKQuery *)value { Stop(__func__); }
- (CKQueryCursor *)cursor { Stop(__func__); }
- (void)setCursor:(CKQueryCursor *)value { Stop(__func__); }
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (void)setZoneID:(CKRecordZoneID *)value { Stop(__func__); }
- (NSUInteger)resultsLimit { Stop(__func__); }
- (void)setResultsLimit:(NSUInteger)value { Stop(__func__); }
- (NSArray<CKRecordFieldKey> *)desiredKeys { Stop(__func__); }
- (void)setDesiredKeys:(NSArray<CKRecordFieldKey> *)value { Stop(__func__); }
- (void (^)(CKRecord * _Nonnull))recordFetchedBlock { Stop(__func__); }
- (void)setRecordFetchedBlock:(void (^)(CKRecord * _Nonnull))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable))recordMatchedBlock { Stop(__func__); }
- (void)setRecordMatchedBlock:(void (^)(CKRecordID * _Nonnull __strong, CKRecord * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKQueryCursor * _Nullable __strong, NSError * _Nullable))queryCompletionBlock { Stop(__func__); }
- (void)setQueryCompletionBlock:(void (^)(CKQueryCursor * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKQuerySubscription
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate options:(CKQuerySubscriptionOptions)querySubscriptionOptions { Stop(__func__); }
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate subscriptionID:(nonnull CKSubscriptionID)subscriptionID options:(CKQuerySubscriptionOptions)querySubscriptionOptions { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (CKRecordType)recordType { Stop(__func__); }
- (NSPredicate *)predicate { Stop(__func__); }
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (void)setZoneID:(CKRecordZoneID *)value { Stop(__func__); }
- (CKQuerySubscriptionOptions)querySubscriptionOptions { Stop(__func__); }
@end

@implementation CKRecord
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType { Stop(__func__); }
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType recordID:(nonnull CKRecordID *)recordID { Stop(__func__); }
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType zoneID:(nonnull CKRecordZoneID *)zoneID { Stop(__func__); }
- (CKRecordType)recordType { Stop(__func__); }
- (CKRecordID *)recordID { Stop(__func__); }
- (NSString *)recordChangeTag { Stop(__func__); }
- (CKRecordID *)creatorUserRecordID { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (CKRecordID *)lastModifiedUserRecordID { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (nullable __kindof id<CKRecordValue>)objectForKey:(nonnull CKRecordFieldKey)key { Stop(__func__); }
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKey:(nonnull CKRecordFieldKey)key { Stop(__func__); }
- (nonnull NSArray<CKRecordFieldKey> *)allKeys { Stop(__func__); }
- (nonnull NSArray<NSString *> *)allTokens { Stop(__func__); }
- (nullable __kindof id<CKRecordValue>)objectForKeyedSubscript:(nonnull CKRecordFieldKey)key { Stop(__func__); }
- (void)setObject:(nullable __kindof id<CKRecordValue>)object forKeyedSubscript:(nonnull CKRecordFieldKey)key { Stop(__func__); }
- (nonnull NSArray<CKRecordFieldKey> *)changedKeys { Stop(__func__); }
- (void)encodeSystemFieldsWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (CKReference *)share { Stop(__func__); }
- (CKReference *)parent { Stop(__func__); }
- (void)setParent:(CKReference *)value { Stop(__func__); }
- (void)setParentReferenceFromRecord:(nullable CKRecord *)parentRecord { Stop(__func__); }
- (void)setParentReferenceFromRecordID:(nullable CKRecordID *)parentRecordID { Stop(__func__); }
- (id<CKRecordKeyValueSetting>)encryptedValues { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKRecordID
- (nonnull instancetype)initWithRecordName:(nonnull NSString *)recordName { Stop(__func__); }
- (nonnull instancetype)initWithRecordName:(nonnull NSString *)recordName zoneID:(nonnull CKRecordZoneID *)zoneID { Stop(__func__); }
- (NSString *)recordName { Stop(__func__); }
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKRecordZone
+ (nonnull CKRecordZone *)defaultRecordZone { Stop(__func__); }
- (nonnull instancetype)initWithZoneName:(nonnull NSString *)zoneName { Stop(__func__); }
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID { Stop(__func__); }
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (CKRecordZoneCapabilities)capabilities { Stop(__func__); }
- (CKReference *)share { Stop(__func__); }
- (CKRecordZoneEncryptionScope)encryptionScope { Stop(__func__); }
- (void)setEncryptionScope:(CKRecordZoneEncryptionScope)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKRecordZoneID
- (nonnull instancetype)initWithZoneName:(nonnull NSString *)zoneName ownerName:(nonnull NSString *)ownerName { Stop(__func__); }
- (NSString *)zoneName { Stop(__func__); }
- (NSString *)ownerName { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKRecordZoneNotification
- (CKRecordZoneID *)recordZoneID { Stop(__func__); }
- (CKDatabaseScope)databaseScope { Stop(__func__); }
@end

@implementation CKRecordZoneSubscription
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID { Stop(__func__); }
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID subscriptionID:(nonnull CKSubscriptionID)subscriptionID { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (CKRecordType)recordType { Stop(__func__); }
- (void)setRecordType:(CKRecordType)value { Stop(__func__); }
@end

@implementation CKReference
- (nonnull instancetype)initWithRecordID:(nonnull CKRecordID *)recordID action:(CKReferenceAction)action { Stop(__func__); }
- (nonnull instancetype)initWithRecord:(nonnull CKRecord *)record action:(CKReferenceAction)action { Stop(__func__); }
- (CKReferenceAction)referenceAction { Stop(__func__); }
- (CKRecordID *)recordID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKServerChangeToken
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CKShare
- (nonnull instancetype)initWithRootRecord:(nonnull CKRecord *)rootRecord { Stop(__func__); }
- (nonnull instancetype)initWithRootRecord:(nonnull CKRecord *)rootRecord shareID:(nonnull CKRecordID *)shareID { Stop(__func__); }
- (nonnull instancetype)initWithRecordZoneID:(nonnull CKRecordZoneID *)recordZoneID { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (CKShareParticipantPermission)publicPermission { Stop(__func__); }
- (void)setPublicPermission:(CKShareParticipantPermission)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSArray<CKShareParticipant *> *)participants { Stop(__func__); }
- (CKShareParticipant *)owner { Stop(__func__); }
- (CKShareParticipant *)currentUserParticipant { Stop(__func__); }
- (void)addParticipant:(nonnull CKShareParticipant *)participant { Stop(__func__); }
- (void)removeParticipant:(nonnull CKShareParticipant *)participant { Stop(__func__); }
- (nullable NSURL *)oneTimeURLForParticipantID:(nonnull NSString *)participantID { Stop(__func__); }
- (NSArray<CKShareAccessRequester *> *)requesters { Stop(__func__); }
- (NSArray<CKShareBlockedIdentity *> *)blockedIdentities { Stop(__func__); }
- (BOOL)allowsAccessRequests { Stop(__func__); }
- (void)setAllowsAccessRequests:(BOOL)value { Stop(__func__); }
- (void)denyRequesters:(nonnull NSArray<CKShareAccessRequester *> *)requesters { Stop(__func__); }
- (void)blockRequesters:(nonnull NSArray<CKShareAccessRequester *> *)requesters { Stop(__func__); }
- (void)unblockIdentities:(nonnull NSArray<CKShareBlockedIdentity *> *)blockedIdentities { Stop(__func__); }
@end

@implementation CKShareAccessRequester
- (CKUserIdentity *)userIdentity { Stop(__func__); }
- (CKUserIdentityLookupInfo *)participantLookupInfo { Stop(__func__); }
- (CNContact *)contact { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKShareBlockedIdentity
- (CKUserIdentity *)userIdentity { Stop(__func__); }
- (CNContact *)contact { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKShareMetadata
- (NSString *)containerIdentifier { Stop(__func__); }
- (CKShare *)share { Stop(__func__); }
- (CKRecordID *)hierarchicalRootRecordID { Stop(__func__); }
- (CKShareParticipantRole)participantRole { Stop(__func__); }
- (CKShareParticipantAcceptanceStatus)participantStatus { Stop(__func__); }
- (CKShareParticipantPermission)participantPermission { Stop(__func__); }
- (CKUserIdentity *)ownerIdentity { Stop(__func__); }
- (CKRecord *)rootRecord { Stop(__func__); }
- (CKShareParticipantType)participantType { Stop(__func__); }
- (CKRecordID *)rootRecordID { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CKShareParticipant
- (CKUserIdentity *)userIdentity { Stop(__func__); }
- (CKShareParticipantRole)role { Stop(__func__); }
- (void)setRole:(CKShareParticipantRole)value { Stop(__func__); }
- (CKShareParticipantType)type { Stop(__func__); }
- (void)setType:(CKShareParticipantType)value { Stop(__func__); }
- (CKShareParticipantAcceptanceStatus)acceptanceStatus { Stop(__func__); }
- (CKShareParticipantPermission)permission { Stop(__func__); }
- (void)setPermission:(CKShareParticipantPermission)value { Stop(__func__); }
- (NSString *)participantID { Stop(__func__); }
- (BOOL)isApprovedRequester { Stop(__func__); }
- (NSDate *)dateAddedToShare { Stop(__func__); }
+ (nonnull instancetype)oneTimeURLParticipant { Stop(__func__); }
- (BOOL)isEqual:(nonnull id)object { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKShareRequestAccessOperation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithShareURLs:(nonnull NSArray<NSURL *> *)shareURLs { Stop(__func__); }
- (NSArray<NSURL *> *)shareURLs { Stop(__func__); }
- (void)setShareURLs:(NSArray<NSURL *> *)value { Stop(__func__); }
- (void (^)(NSURL * _Nonnull __strong, NSError * _Nullable))perShareAccessRequestCompletionBlock { Stop(__func__); }
- (void)setPerShareAccessRequestCompletionBlock:(void (^)(NSURL * _Nonnull __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))shareRequestAccessCompletionBlock { Stop(__func__); }
- (void)setShareRequestAccessCompletionBlock:(void (^)(NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKSubscription
- (CKSubscriptionID)subscriptionID { Stop(__func__); }
- (CKSubscriptionType)subscriptionType { Stop(__func__); }
- (CKNotificationInfo *)notificationInfo { Stop(__func__); }
- (void)setNotificationInfo:(CKNotificationInfo *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKSyncEngine
- (nonnull instancetype)initWithConfiguration:(nonnull CKSyncEngineConfiguration *)configuration { Stop(__func__); }
- (CKDatabase *)database { Stop(__func__); }
- (CKSyncEngineState *)state { Stop(__func__); }
- (void)fetchChangesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchChangesWithOptions:(nonnull CKSyncEngineFetchChangesOptions *)options completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)sendChangesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)sendChangesWithOptions:(nonnull CKSyncEngineSendChangesOptions *)options completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancelOperationsWithCompletionHandler:(nullable void (^)(void))completionHandler { Stop(__func__); }
@end

@implementation CKSyncEngineAccountChangeEvent
- (CKSyncEngineAccountChangeType)changeType { Stop(__func__); }
- (CKRecordID *)previousUser { Stop(__func__); }
- (CKRecordID *)currentUser { Stop(__func__); }
@end

@implementation CKSyncEngineConfiguration
- (nonnull instancetype)initWithDatabase:(nonnull CKDatabase *)database stateSerialization:(nullable CKSyncEngineStateSerialization *)stateSerialization delegate:(nonnull id<CKSyncEngineDelegate>)delegate { Stop(__func__); }
- (CKDatabase *)database { Stop(__func__); }
- (void)setDatabase:(CKDatabase *)value { Stop(__func__); }
- (CKSyncEngineStateSerialization *)stateSerialization { Stop(__func__); }
- (void)setStateSerialization:(CKSyncEngineStateSerialization *)value { Stop(__func__); }
- (id<CKSyncEngineDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<CKSyncEngineDelegate>)value { Stop(__func__); }
- (BOOL)automaticallySync { Stop(__func__); }
- (void)setAutomaticallySync:(BOOL)value { Stop(__func__); }
- (CKSubscriptionID)subscriptionID { Stop(__func__); }
- (void)setSubscriptionID:(CKSubscriptionID)value { Stop(__func__); }
@end

@implementation CKSyncEngineDidFetchChangesEvent
- (CKSyncEngineFetchChangesContext *)context { Stop(__func__); }
@end

@implementation CKSyncEngineDidFetchRecordZoneChangesEvent
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation CKSyncEngineDidSendChangesEvent
- (CKSyncEngineSendChangesContext *)context { Stop(__func__); }
@end

@implementation CKSyncEngineEvent
- (CKSyncEngineEventType)type { Stop(__func__); }
- (CKSyncEngineStateUpdateEvent *)stateUpdateEvent { Stop(__func__); }
- (CKSyncEngineAccountChangeEvent *)accountChangeEvent { Stop(__func__); }
- (CKSyncEngineWillFetchChangesEvent *)willFetchChangesEvent { Stop(__func__); }
- (CKSyncEngineFetchedDatabaseChangesEvent *)fetchedDatabaseChangesEvent { Stop(__func__); }
- (CKSyncEngineDidFetchChangesEvent *)didFetchChangesEvent { Stop(__func__); }
- (CKSyncEngineWillFetchRecordZoneChangesEvent *)willFetchRecordZoneChangesEvent { Stop(__func__); }
- (CKSyncEngineFetchedRecordZoneChangesEvent *)fetchedRecordZoneChangesEvent { Stop(__func__); }
- (CKSyncEngineDidFetchRecordZoneChangesEvent *)didFetchRecordZoneChangesEvent { Stop(__func__); }
- (CKSyncEngineWillSendChangesEvent *)willSendChangesEvent { Stop(__func__); }
- (CKSyncEngineSentDatabaseChangesEvent *)sentDatabaseChangesEvent { Stop(__func__); }
- (CKSyncEngineSentRecordZoneChangesEvent *)sentRecordZoneChangesEvent { Stop(__func__); }
- (CKSyncEngineDidSendChangesEvent *)didSendChangesEvent { Stop(__func__); }
@end

@implementation CKSyncEngineFailedRecordSave
- (CKRecord *)record { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation CKSyncEngineFailedZoneSave
- (CKRecordZone *)recordZone { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation CKSyncEngineFetchChangesContext
- (CKSyncEngineSyncReason)reason { Stop(__func__); }
- (CKSyncEngineFetchChangesOptions *)options { Stop(__func__); }
@end

@implementation CKSyncEngineFetchChangesOptions
- (CKSyncEngineFetchChangesScope *)scope { Stop(__func__); }
- (void)setScope:(CKSyncEngineFetchChangesScope *)value { Stop(__func__); }
- (CKOperationGroup *)operationGroup { Stop(__func__); }
- (void)setOperationGroup:(CKOperationGroup *)value { Stop(__func__); }
- (NSArray<CKRecordZoneID *> *)prioritizedZoneIDs { Stop(__func__); }
- (void)setPrioritizedZoneIDs:(NSArray<CKRecordZoneID *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithScope:(nullable CKSyncEngineFetchChangesScope *)scope { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKSyncEngineFetchChangesScope
- (NSSet<CKRecordZoneID *> *)zoneIDs { Stop(__func__); }
- (NSSet<CKRecordZoneID *> *)excludedZoneIDs { Stop(__func__); }
- (nonnull instancetype)initWithZoneIDs:(nullable NSSet<CKRecordZoneID *> *)zoneIDs { Stop(__func__); }
- (nonnull instancetype)initWithExcludedZoneIDs:(nonnull NSSet<CKRecordZoneID *> *)zoneIDs { Stop(__func__); }
- (BOOL)containsZoneID:(nonnull CKRecordZoneID *)zoneID { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKSyncEngineFetchedDatabaseChangesEvent
- (NSArray<CKRecordZone *> *)modifications { Stop(__func__); }
- (NSArray<CKSyncEngineFetchedZoneDeletion *> *)deletions { Stop(__func__); }
@end

@implementation CKSyncEngineFetchedRecordDeletion
- (CKRecordID *)recordID { Stop(__func__); }
- (CKRecordType)recordType { Stop(__func__); }
@end

@implementation CKSyncEngineFetchedRecordZoneChangesEvent
- (NSArray<CKRecord *> *)modifications { Stop(__func__); }
- (NSArray<CKSyncEngineFetchedRecordDeletion *> *)deletions { Stop(__func__); }
@end

@implementation CKSyncEngineFetchedZoneDeletion
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (CKSyncEngineZoneDeletionReason)reason { Stop(__func__); }
@end

@implementation CKSyncEnginePendingDatabaseChange
- (CKRecordZoneID *)zoneID { Stop(__func__); }
- (CKSyncEnginePendingDatabaseChangeType)type { Stop(__func__); }
@end

@implementation CKSyncEnginePendingRecordZoneChange
- (nonnull instancetype)initWithRecordID:(nonnull CKRecordID *)recordID type:(CKSyncEnginePendingRecordZoneChangeType)type { Stop(__func__); }
- (CKRecordID *)recordID { Stop(__func__); }
- (CKSyncEnginePendingRecordZoneChangeType)type { Stop(__func__); }
@end

@implementation CKSyncEnginePendingZoneDelete
- (nonnull instancetype)initWithZoneID:(nonnull CKRecordZoneID *)zoneID { Stop(__func__); }
@end

@implementation CKSyncEnginePendingZoneSave
- (nonnull instancetype)initWithZone:(nonnull CKRecordZone *)zone { Stop(__func__); }
- (CKRecordZone *)zone { Stop(__func__); }
@end

@implementation CKSyncEngineRecordZoneChangeBatch
- (nullable instancetype)initWithPendingChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)pendingChanges recordProvider:(nonnull CKRecord * _Nullable (^)(CKRecordID * _Nonnull))recordProvider { Stop(__func__); }
- (nonnull instancetype)initWithRecordsToSave:(nullable NSArray<CKRecord *> *)recordsToSave recordIDsToDelete:(nullable NSArray<CKRecordID *> *)recordIDsToDelete atomicByZone:(BOOL)atomicByZone { Stop(__func__); }
- (NSArray<CKRecord *> *)recordsToSave { Stop(__func__); }
- (NSArray<CKRecordID *> *)recordIDsToDelete { Stop(__func__); }
- (BOOL)atomicByZone { Stop(__func__); }
- (void)setAtomicByZone:(BOOL)value { Stop(__func__); }
@end

@implementation CKSyncEngineSendChangesContext
- (CKSyncEngineSyncReason)reason { Stop(__func__); }
- (CKSyncEngineSendChangesOptions *)options { Stop(__func__); }
@end

@implementation CKSyncEngineSendChangesOptions
- (CKSyncEngineSendChangesScope *)scope { Stop(__func__); }
- (void)setScope:(CKSyncEngineSendChangesScope *)value { Stop(__func__); }
- (CKOperationGroup *)operationGroup { Stop(__func__); }
- (void)setOperationGroup:(CKOperationGroup *)value { Stop(__func__); }
- (nonnull instancetype)initWithScope:(nullable CKSyncEngineSendChangesScope *)scope { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKSyncEngineSendChangesScope
- (NSSet<CKRecordZoneID *> *)zoneIDs { Stop(__func__); }
- (NSSet<CKRecordZoneID *> *)excludedZoneIDs { Stop(__func__); }
- (NSSet<CKRecordID *> *)recordIDs { Stop(__func__); }
- (nonnull instancetype)initWithZoneIDs:(nullable NSSet<CKRecordZoneID *> *)zoneIDs { Stop(__func__); }
- (nonnull instancetype)initWithExcludedZoneIDs:(nonnull NSSet<CKRecordZoneID *> *)excludedZoneIDs { Stop(__func__); }
- (nonnull instancetype)initWithRecordIDs:(nullable NSSet<CKRecordID *> *)recordIDs { Stop(__func__); }
- (BOOL)containsRecordID:(nonnull CKRecordID *)recordID { Stop(__func__); }
- (BOOL)containsPendingRecordZoneChange:(nonnull CKSyncEnginePendingRecordZoneChange *)pendingRecordZoneChange { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKSyncEngineSentDatabaseChangesEvent
- (NSArray<CKRecordZone *> *)savedZones { Stop(__func__); }
- (NSArray<CKSyncEngineFailedZoneSave *> *)failedZoneSaves { Stop(__func__); }
- (NSArray<CKRecordZoneID *> *)deletedZoneIDs { Stop(__func__); }
- (NSDictionary<CKRecordZoneID *,NSError *> *)failedZoneDeletes { Stop(__func__); }
@end

@implementation CKSyncEngineSentRecordZoneChangesEvent
- (NSArray<CKRecord *> *)savedRecords { Stop(__func__); }
- (NSArray<CKSyncEngineFailedRecordSave *> *)failedRecordSaves { Stop(__func__); }
- (NSArray<CKRecordID *> *)deletedRecordIDs { Stop(__func__); }
- (NSDictionary<CKRecordID *,NSError *> *)failedRecordDeletes { Stop(__func__); }
@end

@implementation CKSyncEngineState
- (NSArray<CKSyncEnginePendingRecordZoneChange *> *)pendingRecordZoneChanges { Stop(__func__); }
- (NSArray<CKSyncEnginePendingDatabaseChange *> *)pendingDatabaseChanges { Stop(__func__); }
- (BOOL)hasPendingUntrackedChanges { Stop(__func__); }
- (void)setHasPendingUntrackedChanges:(BOOL)value { Stop(__func__); }
- (NSArray<CKRecordZoneID *> *)zoneIDsWithUnfetchedServerChanges { Stop(__func__); }
- (void)addPendingRecordZoneChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes { Stop(__func__); }
- (void)removePendingRecordZoneChanges:(nonnull NSArray<CKSyncEnginePendingRecordZoneChange *> *)changes { Stop(__func__); }
- (void)addPendingDatabaseChanges:(nonnull NSArray<CKSyncEnginePendingDatabaseChange *> *)changes { Stop(__func__); }
- (void)removePendingDatabaseChanges:(nonnull NSArray<CKSyncEnginePendingDatabaseChange *> *)changes { Stop(__func__); }
@end

@implementation CKSyncEngineStateSerialization
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CKSyncEngineStateUpdateEvent
- (CKSyncEngineStateSerialization *)stateSerialization { Stop(__func__); }
@end

@implementation CKSyncEngineWillFetchChangesEvent
- (CKSyncEngineFetchChangesContext *)context { Stop(__func__); }
@end

@implementation CKSyncEngineWillFetchRecordZoneChangesEvent
- (CKRecordZoneID *)zoneID { Stop(__func__); }
@end

@implementation CKSyncEngineWillSendChangesEvent
- (CKSyncEngineSendChangesContext *)context { Stop(__func__); }
@end

@implementation CKSystemSharingUIObserver
- (nonnull instancetype)initWithContainer:(nonnull CKContainer *)container { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable))systemSharingUIDidSaveShareBlock { Stop(__func__); }
- (void)setSystemSharingUIDidSaveShareBlock:(void (^)(CKRecordID * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(CKRecordID * _Nonnull __strong, NSError * _Nullable))systemSharingUIDidStopSharingBlock { Stop(__func__); }
- (void)setSystemSharingUIDidStopSharingBlock:(void (^)(CKRecordID * _Nonnull __strong, NSError * _Nullable))value { Stop(__func__); }
@end

@implementation CKUserIdentity
- (CKRecordID *)userRecordID { Stop(__func__); }
- (CKUserIdentityLookupInfo *)lookupInfo { Stop(__func__); }
- (NSPersonNameComponents *)nameComponents { Stop(__func__); }
- (BOOL)hasiCloudAccount { Stop(__func__); }
- (NSArray<NSString *> *)contactIdentifiers { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CKUserIdentityLookupInfo
- (nonnull instancetype)initWithEmailAddress:(nonnull NSString *)emailAddress { Stop(__func__); }
- (nonnull instancetype)initWithPhoneNumber:(nonnull NSString *)phoneNumber { Stop(__func__); }
- (nonnull instancetype)initWithUserRecordID:(nonnull CKRecordID *)userRecordID { Stop(__func__); }
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithEmails:(nonnull NSArray<NSString *> *)emails { Stop(__func__); }
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithPhoneNumbers:(nonnull NSArray<NSString *> *)phoneNumbers { Stop(__func__); }
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithRecordIDs:(nonnull NSArray<CKRecordID *> *)recordIDs { Stop(__func__); }
- (NSString *)emailAddress { Stop(__func__); }
- (NSString *)phoneNumber { Stop(__func__); }
- (CKRecordID *)userRecordID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NSItemProvider (CloudKitPlaceholders)
- (void)registerCKShareWithContainer:(nonnull CKContainer *)container allowedSharingOptions:(nonnull CKAllowedSharingOptions *)allowedOptions preparationHandler:(nonnull CKSharePreparationHandler)preparationHandler { Stop(__func__); }
- (void)registerCKShare:(nonnull CKShare *)share container:(nonnull CKContainer *)container allowedSharingOptions:(nonnull CKAllowedSharingOptions *)allowedOptions { Stop(__func__); }
@end
