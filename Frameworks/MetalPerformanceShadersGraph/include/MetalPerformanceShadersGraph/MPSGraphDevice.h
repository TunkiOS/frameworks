#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraphCore.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphDeviceType : uint32_t;
typedef enum MPSGraphDeviceType MPSGraphDeviceType;

enum MPSGraphDeviceType : uint32_t {
    MPSGraphDeviceTypeMetal API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("metal"))) = 0L
};

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphDevice : MPSGraphObject
@property (readonly, nonatomic) MPSGraphDeviceType type;
@property (readonly, nonatomic, nullable) id<MTLDevice> metalDevice;
+ (nonnull instancetype)deviceWithMTLDevice:(nonnull id<MTLDevice>)metalDevice;
@end

#ifdef __cplusplus
}
#endif
