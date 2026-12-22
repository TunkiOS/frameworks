#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0))
@interface STScreenTimeConfiguration : NSObject
@property (readonly) BOOL enforcesChildRestrictions;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(11.0), ios(14.0))
@interface STScreenTimeConfigurationObserver : NSObject
- (nonnull instancetype)initWithUpdateQueue:(nonnull dispatch_queue_t)updateQueue __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(updateQueue:)")));
- (void)startObserving;
- (void)stopObserving;
@property (readonly, strong, nullable) STScreenTimeConfiguration *configuration;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
