#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLModel.h>

@protocol MLComputeDeviceProtocol;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0))
@interface MLModel(MLComputeDevice)
@property (readonly, copy, nonatomic, class) NSArray<id<MLComputeDeviceProtocol>> *availableComputeDevices __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

#ifdef __cplusplus
}
#endif
