#pragma once
#include <os/availability.h>
#include <CoreML/MLExport.h>
#ifdef __OBJC__

@protocol MLComputeDeviceProtocol;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
__attribute__((visibility("default"))) extern NSArray<id<MLComputeDeviceProtocol>> * _Nonnull MLAllComputeDevices(void) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
#endif

#ifdef __cplusplus
}
#endif
