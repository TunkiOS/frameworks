#pragma once
#include <os/availability.h>
#import <Virtualization/VZCustomVirtioDeviceProvider.h>

@protocol VZCustomVirtioDeviceConfigurationDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZCustomVirtioDeviceDelegateProvider : VZCustomVirtioDeviceProvider
- (nonnull instancetype)initWithDeviceQueue:(nonnull dispatch_queue_t)deviceQueue delegate:(nonnull id<VZCustomVirtioDeviceConfigurationDelegate>)delegate __attribute__((objc_designated_initializer));
@property (readonly) dispatch_queue_t _Nonnull deviceQueue;
@property (readonly, weak) id<VZCustomVirtioDeviceConfigurationDelegate> _Nullable delegate;
@end

#ifdef __cplusplus
}
#endif
