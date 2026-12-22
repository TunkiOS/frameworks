#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

@protocol ISyncSessionDriverDataSource;

typedef enum {
    ISyncSessionDriverModeFast = 1,
    ISyncSessionDriverModeSlow,
    ISyncSessionDriverModeRefresh
} ISyncSessionDriverMode API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

typedef enum {
    ISyncSessionDriverChangeRefused = 0,
    ISyncSessionDriverChangeAccepted,
    ISyncSessionDriverChangeIgnored,
    ISyncSessionDriverChangeError
} ISyncSessionDriverChangeResult API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@class ISyncClient;
@class ISyncSession;
@class ISyncChange;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface ISyncSessionDriver : NSObject
+ (ISyncSessionDriver *)sessionDriverWithDataSource:(id<ISyncSessionDriverDataSource>)dataSource API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sync API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)startAsynchronousSync:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSError *)lastError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (id<ISyncSessionDriverDataSource>)dataSource API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setDelegate:(id)delegate API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (id)delegate API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setHandlesSyncAlerts:(BOOL)yesOrNo API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)handlesSyncAlerts API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncClient *)client API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncSession *)session API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)finishSyncing API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

@protocol ISyncSessionDriverDataSource
- (NSString *)clientIdentifier API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSURL *)clientDescriptionURL API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)schemaBundleURLs API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncSessionDriverMode)preferredSyncModeForEntityName:(NSString *)entity API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSDictionary *)recordsForEntityName:(NSString *)entity moreComing:(BOOL *)moreComing error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncSessionDriverChangeResult)applyChange:(ISyncChange *)change forEntityName:(NSString *)entityName remappedRecordIdentifier:(NSString * *)outRecordIdentifier formattedRecord:(NSDictionary * *)outRecord error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)deleteAllRecordsForEntityName:(NSString *)entityName error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@optional
- (NSArray *)entityNamesToSync API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)entityNamesToPull API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSTimeInterval)sessionBeginTimeout API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSTimeInterval)sessionPullChangesTimeout API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)lastAnchorForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)nextAnchorForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSDictionary *)changedRecordsForEntityName:(NSString *)entity moreComing:(BOOL *)moreComing error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)changesForEntityName:(NSString *)entity moreComing:(BOOL *)moreComing error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)identifiersForRecordsToDeleteForEntityName:(NSString *)entityName moreComing:(BOOL *)moreComing error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

@interface NSObject(ISyncSessionDriverDelegate)
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender didRegisterClientAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender willNegotiateAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender didNegotiateAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender willPushAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender didPushAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender willPullAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender didPullAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender willFinishSessionAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)sessionDriverDidFinishSession:(ISyncSessionDriver *)sender API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)sessionDriverWillCancelSession:(ISyncSessionDriver *)sender API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)sessionDriverDidCancelSession:(ISyncSessionDriver *)sender API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)sessionDriver:(ISyncSessionDriver *)sender didReceiveSyncAlertAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

#ifdef __cplusplus
}
#endif
