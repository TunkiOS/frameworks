#pragma once
#include <os/availability.h>
#import <Virtualization/VZSocketDevice.h>

@class VZVirtioSocketConnection;
@class VZVirtioSocketListener;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtioSocketDevice : VZSocketDevice
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)setSocketListener:(nonnull VZVirtioSocketListener *)listener forPort:(uint32_t)port;
- (void)removeSocketListenerForPort:(uint32_t)port;
- (void)connectToPort:(uint32_t)port completionHandler:(nonnull void (^)(VZVirtioSocketConnection * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("connect(toPort:)")));
@end

#ifdef __cplusplus
}
#endif
