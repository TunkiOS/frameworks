#pragma once
#include <os/availability.h>
#import <CoreML/MLComputeDeviceProtocol.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted))
@interface MLGPUComputeDevice : NSObject <MLComputeDeviceProtocol>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) id<MTLDevice> metalDevice;
@end

#ifdef __cplusplus
}
#endif
