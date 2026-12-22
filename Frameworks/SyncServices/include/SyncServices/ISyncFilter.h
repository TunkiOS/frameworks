#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

@protocol ISyncFiltering <NSCoding>
- (BOOL)isEqual:(id)anotherFilter API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)supportedEntityNames API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)shouldApplyRecord:(NSDictionary *)record withRecordIdentifier:(NSString *)recordId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface ISyncFilter : NSObject
+ (id<ISyncFiltering>)filterMatchingAllFilters:(NSArray *)filters API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
+ (id<ISyncFiltering>)filterMatchingAtLeastOneFilter:(NSArray *)filters API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

#ifdef __cplusplus
}
#endif
