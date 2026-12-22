#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

@class ISyncClient;
@class ISyncRecordSnapshot;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface ISyncManager : NSObject
+ (ISyncManager *)sharedManager API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)isEnabled API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSError *)syncDisabledReason API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncClient *)clientWithIdentifier:(NSString *)clientId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncClient *)registerClientWithIdentifier:(NSString *)clientId descriptionFilePath:(NSString *)descriptionFilePath API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)unregisterClient:(ISyncClient *)client API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)registerSchemaWithBundlePath:(NSString *)bundlePath API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)unregisterSchemaWithName:(NSString *)schemaName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)clientWithIdentifier:(NSString *)clientId needsSyncing:(BOOL)flag API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
- (ISyncRecordSnapshot *)snapshotOfRecordsInTruthWithEntityNames:(NSArray *)entityNames usingIdentifiersForClient:(ISyncClient *)client API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)addRequestMode:(NSString *)mode API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)removeRequestMode:(NSString *)mode API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)requestModes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

__attribute__((visibility("default"))) extern NSString *const ISyncAvailabilityChangedNotification API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncServerUnavailableException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
}
#endif
