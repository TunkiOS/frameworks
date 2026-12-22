#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((objc_subclassing_restricted)) __attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4))
@interface MLComputePlanDeviceUsage : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSArray<id<MLComputeDeviceProtocol>> *supportedComputeDevices NS_SWIFT_NAME(supported) __attribute__((swift_name("supported")));
@property (readonly, nonatomic, strong) id<MLComputeDeviceProtocol> preferredComputeDevice NS_SWIFT_NAME(preferred) __attribute__((swift_name("preferred")));
@end

#ifdef __cplusplus
}
#endif
