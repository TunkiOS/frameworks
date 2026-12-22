#pragma once
#include <os/availability.h>
#import <AccessoryAccess/AAUSBAccessoryListener.h>

@class AAUSBAccessoryMatchingCriteria;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface AAUSBAccessoryManager : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, strong, class) AAUSBAccessoryManager * _Nonnull sharedManager;
- (void)registerListener:(nonnull id<AAUSBAccessoryListener>)listener withMatchingCriteria:(nonnull NSArray<AAUSBAccessoryMatchingCriteria *> *)matchingCriteria completionHandler:(nonnull void (^)(NSArray<AAUSBAccessory *> * _Nonnull __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("registerListener(_:matchingCriteria:completionHandler:)")));
- (void)unregisterListener:(nonnull id<AAUSBAccessoryListener>)listener completionHandler:(nonnull void (^)(void))completionHandler __attribute__((swift_name("unregisterListener(_:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
