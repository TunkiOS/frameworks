// Placeholder bodies for what SyncServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SyncServices/SyncServices.h>
#import <SyncServices/ISyncChange.h>
#import <SyncServices/ISyncClient.h>
#import <SyncServices/ISyncCommon.h>
#import <SyncServices/ISyncConflictPropertyType.h>
#import <SyncServices/ISyncCoreData.h>
#import <SyncServices/ISyncFilter.h>
#import <SyncServices/ISyncManager.h>
#import <SyncServices/ISyncRecordReference.h>
#import <SyncServices/ISyncRecordSnapshot.h>
#import <SyncServices/ISyncSession.h>
#import <SyncServices/ISyncSessionDriver.h>
#import <SyncServices/ISyncUIHelper.h>
#import <SyncServices/SyncServicesErrors.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreData\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SyncServices: %s is not implemented\n", name);
    abort();
}


@implementation ISyncChange
+ (id)changeWithType:(ISyncChangeType)type recordIdentifier:(NSString *)recordIdentifier changes:(NSArray *)changes { Stop(__func__); }
- (id)initWithChangeType:(ISyncChangeType)type recordIdentifier:(NSString *)recordIdentifier changes:(NSArray *)changes { Stop(__func__); }
- (ISyncChangeType)type { Stop(__func__); }
- (NSString *)recordIdentifier { Stop(__func__); }
- (NSDictionary *)record { Stop(__func__); }
- (NSArray *)changes { Stop(__func__); }
@end

@implementation ISyncClient
- (NSString *)clientIdentifier { Stop(__func__); }
- (NSString *)clientType { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (void)setDisplayName:(NSString *)displayName { Stop(__func__); }
- (NSString *)imagePath { Stop(__func__); }
- (void)setImagePath:(NSString *)path { Stop(__func__); }
- (NSArray *)supportedEntityNames { Stop(__func__); }
- (BOOL)canPushChangesForEntityName:(NSString *)entityName { Stop(__func__); }
- (BOOL)canPullChangesForEntityName:(NSString *)entityName { Stop(__func__); }
- (NSDate *)lastSyncDateForEntityName:(NSString *)entityName { Stop(__func__); }
- (ISyncStatus)lastSyncStatusForEntityName:(NSString *)entityName { Stop(__func__); }
- (NSArray *)enabledEntityNames { Stop(__func__); }
- (BOOL)isEnabledForEntityName:(NSString *)entityName { Stop(__func__); }
- (void)setEnabled:(BOOL)flag forEntityNames:(NSArray *)entityNames { Stop(__func__); }
- (BOOL)formatsRelationships { Stop(__func__); }
- (void)setFormatsRelationships:(BOOL)flag { Stop(__func__); }
- (BOOL)shouldReplaceClientRecordsForEntityName:(NSString *)entityName { Stop(__func__); }
- (void)setShouldReplaceClientRecords:(BOOL)flag forEntityNames:(NSArray *)entityNames { Stop(__func__); }
- (id)objectForKey:(NSString *)key { Stop(__func__); }
- (void)setObject:(id<NSCoding>)value forKey:(NSString *)key { Stop(__func__); }
- (NSArray *)filters { Stop(__func__); }
- (void)setFilters:(NSArray *)filters { Stop(__func__); }
- (BOOL)shouldSynchronizeWithClientsOfType:(NSString *)clientType { Stop(__func__); }
- (void)setShouldSynchronize:(BOOL)flag withClientsOfType:(NSString *)clientType { Stop(__func__); }
- (NSString *)syncAlertToolPath { Stop(__func__); }
- (void)setSyncAlertToolPath:(NSString *)path { Stop(__func__); }
- (void)setSyncAlertHandler:(id)handler selector:(SEL)selector { Stop(__func__); }
@end

@implementation ISyncFilter
+ (id<ISyncFiltering>)filterMatchingAllFilters:(NSArray *)filters { Stop(__func__); }
+ (id<ISyncFiltering>)filterMatchingAtLeastOneFilter:(NSArray *)filters { Stop(__func__); }
@end

@implementation ISyncManager
+ (ISyncManager *)sharedManager { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (NSError *)syncDisabledReason { Stop(__func__); }
- (ISyncClient *)clientWithIdentifier:(NSString *)clientId { Stop(__func__); }
- (ISyncClient *)registerClientWithIdentifier:(NSString *)clientId descriptionFilePath:(NSString *)descriptionFilePath { Stop(__func__); }
- (void)unregisterClient:(ISyncClient *)client { Stop(__func__); }
- (BOOL)registerSchemaWithBundlePath:(NSString *)bundlePath { Stop(__func__); }
- (void)unregisterSchemaWithName:(NSString *)schemaName { Stop(__func__); }
- (void)clientWithIdentifier:(NSString *)clientId needsSyncing:(BOOL)flag { Stop(__func__); }
- (ISyncRecordSnapshot *)snapshotOfRecordsInTruthWithEntityNames:(NSArray *)entityNames usingIdentifiersForClient:(ISyncClient *)client { Stop(__func__); }
- (void)addRequestMode:(NSString *)mode { Stop(__func__); }
- (void)removeRequestMode:(NSString *)mode { Stop(__func__); }
- (NSArray *)requestModes { Stop(__func__); }
@end

@implementation ISyncRecordReference
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation ISyncRecordSnapshot
- (NSDictionary *)recordsWithIdentifiers:(NSArray *)recordIds { Stop(__func__); }
- (NSArray *)targetIdentifiersForRelationshipName:(NSString *)relationshipName withSourceIdentifier:(NSString *)sourceId { Stop(__func__); }
- (NSArray *)sourceIdentifiersForRelationshipName:(NSString *)relationshipName withTargetIdentifier:(NSString *)sourceId { Stop(__func__); }
- (NSDictionary *)recordsWithMatchingAttributes:(NSDictionary *)attributes { Stop(__func__); }
- (ISyncRecordReference *)recordReferenceForRecordWithIdentifier:(NSString *)identifier { Stop(__func__); }
- (NSString *)recordIdentifierForReference:(ISyncRecordReference *)reference isModified:(BOOL *)pModified { Stop(__func__); }
@end

@implementation ISyncSession
+ (ISyncSession *)beginSessionWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames beforeDate:(NSDate *)date { Stop(__func__); }
+ (void)beginSessionInBackgroundWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames target:(id)target selector:(SEL)selector { Stop(__func__); }
+ (void)cancelPreviousBeginSessionWithClient:(ISyncClient *)client { Stop(__func__); }
+ (ISyncSession *)beginSessionWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames beforeDate:(NSDate *)date lastAnchors:(NSDictionary *)anchors { Stop(__func__); }
+ (void)beginSessionInBackgroundWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames target:(id)target selector:(SEL)selector lastAnchors:(NSDictionary *)anchors { Stop(__func__); }
- (void)clientDidResetEntityNames:(NSArray *)entityNames { Stop(__func__); }
- (void)clientWantsToPushAllRecordsForEntityNames:(NSArray *)entityNames { Stop(__func__); }
- (BOOL)shouldPushChangesForEntityName:(NSString *)entityName { Stop(__func__); }
- (BOOL)shouldPushAllRecordsForEntityName:(NSString *)entityName { Stop(__func__); }
- (BOOL)shouldPullChangesForEntityName:(NSString *)entityName { Stop(__func__); }
- (BOOL)shouldReplaceAllRecordsOnClientForEntityName:(NSString *)entityName { Stop(__func__); }
- (void)pushChange:(ISyncChange *)change { Stop(__func__); }
- (void)pushChangesFromRecord:(NSDictionary *)record withIdentifier:(NSString *)recordId { Stop(__func__); }
- (void)deleteRecordWithIdentifier:(NSString *)recordId { Stop(__func__); }
- (void)clientLostRecordWithIdentifier:(NSString *)recordId shouldReplaceOnNextSync:(BOOL)flag { Stop(__func__); }
- (void)clientFinishedPushingChangesWithNextAnchors:(NSDictionary *)anchors { Stop(__func__); }
- (BOOL)prepareToPullChangesForEntityNames:(NSArray *)entityNames beforeDate:(NSDate *)date { Stop(__func__); }
- (void)prepareToPullChangesInBackgroundForEntityNames:(NSArray *)entityNames target:(id)target selector:(SEL)selector { Stop(__func__); }
- (NSEnumerator *)changeEnumeratorForEntityNames:(NSArray *)entityNames { Stop(__func__); }
- (void)clientAcceptedChangesForRecordWithIdentifier:(NSString *)recordId formattedRecord:(NSDictionary *)formattedRecord newRecordIdentifier:(NSString *)recordId { Stop(__func__); }
- (void)clientRefusedChangesForRecordWithIdentifier:(NSString *)recordId { Stop(__func__); }
- (void)clientCommittedAcceptedChanges { Stop(__func__); }
- (void)clientCommittedAcceptedChangesWithNextAnchors:(NSDictionary *)anchors { Stop(__func__); }
- (void)clientChangedRecordIdentifiers:(NSDictionary *)oldToNew { Stop(__func__); }
- (BOOL)isCancelled { Stop(__func__); }
- (void)cancelSyncing { Stop(__func__); }
- (void)finishSyncing { Stop(__func__); }
- (id)clientInfoForRecordWithIdentifier:(NSString *)recordId { Stop(__func__); }
- (void)setClientInfo:(id<NSCoding>)clientInfo forRecordWithIdentifier:(NSString *)recordId { Stop(__func__); }
- (ISyncRecordSnapshot *)snapshotOfRecordsInTruth { Stop(__func__); }
- (void)ping { Stop(__func__); }
@end

@implementation ISyncSessionDriver
+ (ISyncSessionDriver *)sessionDriverWithDataSource:(id<ISyncSessionDriverDataSource>)dataSource { Stop(__func__); }
- (BOOL)sync { Stop(__func__); }
- (BOOL)startAsynchronousSync:(NSError * *)outError { Stop(__func__); }
- (NSError *)lastError { Stop(__func__); }
- (id<ISyncSessionDriverDataSource>)dataSource { Stop(__func__); }
- (void)setDelegate:(id)delegate { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (void)setHandlesSyncAlerts:(BOOL)yesOrNo { Stop(__func__); }
- (BOOL)handlesSyncAlerts { Stop(__func__); }
- (ISyncClient *)client { Stop(__func__); }
- (ISyncSession *)session { Stop(__func__); }
- (void)finishSyncing { Stop(__func__); }
@end

@implementation NSPersistentStoreCoordinator (SyncServicesPlaceholders)
- (BOOL)syncWithClient:(ISyncClient *)client inBackground:(BOOL)flag handler:(id<NSPersistentStoreCoordinatorSyncing>)syncHandler error:(NSError * *)rError { Stop(__func__); }
- (void)setStoresFastSyncDetailsAtURL:(NSURL *)url forPersistentStore:(NSPersistentStore *)store { Stop(__func__); }
@end
