#pragma once
#include <os/availability.h>

#define MetalPerformanceShaders_h 1

#import <MPSCore/MPSCore.h>
#import <MPSImage/MPSImage.h>
#import <MPSMatrix/MPSMatrix.h>
#import <MPSNeuralNetwork/MPSNeuralNetwork.h>
#import <MPSNDArray/MPSNDArray.h>
#import <MPSFunctions/MPSFunctions.h>
#import <MPSRayIntersector/MPSRayIntersector.h>

#ifdef __cplusplus
extern "C" {
#endif

BOOL MPSSupportsMTLDevice(id<MTLDevice> _Nullable device) API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0));
void MPSHintTemporaryMemoryHighWaterMark(id<MTLCommandBuffer> _Nonnull cmdBuf, NSUInteger bytes);
void MPSSetHeapCacheDuration(id<MTLCommandBuffer> _Nonnull cmdBuf, double seconds);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSDeviceOptions : NSUInteger;
typedef enum MPSDeviceOptions MPSDeviceOptions;

enum MPSDeviceOptions : NSUInteger {
    MPSDeviceOptionsDefault API_AVAILABLE(macos(10.14.4), ios(12.2), macCatalyst(13.0), tvos(12.2)) __attribute__((swift_name("Default"))) = 0UL,
    MPSDeviceOptionsLowPower API_AVAILABLE(macos(10.14.4), ios(12.2), macCatalyst(13.0), tvos(12.2)) = 1,
    MPSDeviceOptionsSkipRemovable API_AVAILABLE(macos(10.14.4), ios(12.2), macCatalyst(13.0), tvos(12.2)) = 2
};
id<MTLDevice> _Nullable MPSGetPreferredDevice(MPSDeviceOptions options) API_AVAILABLE(macos(10.14.4), ios(12.2), macCatalyst(13.0), tvos(12.2));

#ifdef __cplusplus
}
#endif
