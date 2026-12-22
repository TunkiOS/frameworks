#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

@class ISyncClient;
typedef int ISyncChangeType API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.7)) __ISyncChangeType {
    ISyncChangeTypeNone = 0,
    ISyncChangeTypeAdd = 1,
    ISyncChangeTypeModify,
    ISyncChangeTypeDelete
};

__attribute__((visibility("default")))
@interface ISyncChange : NSObject
+ (id)changeWithType:(ISyncChangeType)type recordIdentifier:(NSString *)recordIdentifier changes:(NSArray *)changes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (id)initWithChangeType:(ISyncChangeType)type recordIdentifier:(NSString *)recordIdentifier changes:(NSArray *)changes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (ISyncChangeType)type API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)recordIdentifier API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSDictionary *)record API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)changes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

__attribute__((visibility("default"))) extern NSString *const ISyncChangePropertyActionKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncChangePropertySet API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncChangePropertyClear API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncChangePropertyNameKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncChangePropertyValueKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncChangePropertyValueIsDefaultKey API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
}
#endif
