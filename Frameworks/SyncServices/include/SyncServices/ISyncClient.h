#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

typedef SInt32 ISyncStatus API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.7)) __ISyncStatus {
    ISyncStatusRunning = 1,
    ISyncStatusSuccess,
    ISyncStatusWarnings,
    ISyncStatusErrors,
    ISyncStatusCancelled,
    ISyncStatusFailed,
    ISyncStatusNever
};

__attribute__((visibility("default")))
@interface ISyncClient : NSObject
- (NSString *)clientIdentifier API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)clientType API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)displayName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setDisplayName:(NSString *)displayName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)imagePath API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setImagePath:(NSString *)path API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)supportedEntityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)canPushChangesForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)canPullChangesForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSDate *)lastSyncDateForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncStatus)lastSyncStatusForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)enabledEntityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)isEnabledForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setEnabled:(BOOL)flag forEntityNames:(NSArray *)entityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)formatsRelationships API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
- (void)setFormatsRelationships:(BOOL)flag API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
- (BOOL)shouldReplaceClientRecordsForEntityName:(NSString *)entityName API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setShouldReplaceClientRecords:(BOOL)flag forEntityNames:(NSArray *)entityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (id)objectForKey:(NSString *)key API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setObject:(id<NSCoding>)value forKey:(NSString *)key API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)filters API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setFilters:(NSArray *)filters API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)shouldSynchronizeWithClientsOfType:(NSString *)clientType API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setShouldSynchronize:(BOOL)flag withClientsOfType:(NSString *)clientType API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)syncAlertToolPath API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setSyncAlertToolPath:(NSString *)path API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (void)setSyncAlertHandler:(id)handler selector:(SEL)selector API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

__attribute__((visibility("default"))) extern NSString *const ISyncClientTypeApplication API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncClientTypeDevice API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncClientTypeServer API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncClientTypePeer API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
}
#endif
