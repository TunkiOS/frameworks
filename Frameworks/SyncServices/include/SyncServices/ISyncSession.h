#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

@class ISyncChange;
@class ISyncClient;
@class ISyncRecordSnapshot;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface ISyncSession : NSObject
+ (ISyncSession *)beginSessionWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames beforeDate:(NSDate *)date API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
+ (void)beginSessionInBackgroundWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames target:(id)target selector:(SEL)selector API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
+ (void)cancelPreviousBeginSessionWithClient:(ISyncClient *)client API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
+ (ISyncSession *)beginSessionWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames beforeDate:(NSDate *)date lastAnchors:(NSDictionary *)anchors API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
+ (void)beginSessionInBackgroundWithClient:(ISyncClient *)client entityNames:(NSArray *)entityNames target:(id)target selector:(SEL)selector lastAnchors:(NSDictionary *)anchors API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
- (void)clientDidResetEntityNames:(NSArray *)entityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientWantsToPushAllRecordsForEntityNames:(NSArray *)entityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)shouldPushChangesForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)shouldPushAllRecordsForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)shouldPullChangesForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)shouldReplaceAllRecordsOnClientForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)pushChange:(ISyncChange *)change API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)pushChangesFromRecord:(NSDictionary *)record withIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)deleteRecordWithIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientLostRecordWithIdentifier:(NSString *)recordId shouldReplaceOnNextSync:(BOOL)flag API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientFinishedPushingChangesWithNextAnchors:(NSDictionary *)anchors API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
- (BOOL)prepareToPullChangesForEntityNames:(NSArray *)entityNames beforeDate:(NSDate *)date API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)prepareToPullChangesInBackgroundForEntityNames:(NSArray *)entityNames target:(id)target selector:(SEL)selector API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSEnumerator *)changeEnumeratorForEntityNames:(NSArray *)entityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientAcceptedChangesForRecordWithIdentifier:(NSString *)recordId formattedRecord:(NSDictionary *)formattedRecord newRecordIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientRefusedChangesForRecordWithIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientCommittedAcceptedChanges API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientCommittedAcceptedChangesWithNextAnchors:(NSDictionary *)anchors API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
- (void)clientChangedRecordIdentifiers:(NSDictionary *)oldToNew API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)isCancelled API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)cancelSyncing API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)finishSyncing API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (id)clientInfoForRecordWithIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setClientInfo:(id<NSCoding>)clientInfo forRecordWithIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncRecordSnapshot *)snapshotOfRecordsInTruth API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)ping API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
@end

__attribute__((visibility("default"))) extern NSString *const ISyncSessionCancelledException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncSessionUnavailableException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidRecordException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidRecordIdentifiersKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidRecordReasonsKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidRecordsKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidEntityException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncUnsupportedEntityException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncRecordEntityNameKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
}
#endif
