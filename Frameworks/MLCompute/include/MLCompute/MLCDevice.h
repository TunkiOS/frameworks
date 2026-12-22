#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCDevice : NSObject <NSCopying>
@property (readonly, nonatomic) MLCDeviceType type;
@property (readonly, nonatomic) MLCDeviceType actualDeviceType API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, nonatomic) NSArray<id<MTLDevice>> * _Nonnull gpuDevices;
+ (nonnull instancetype)cpuDevice;
+ (instancetype _Nullable)gpuDevice;
+ (instancetype _Nullable)aneDevice API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
+ (instancetype _Nullable)deviceWithType:(MLCDeviceType)type;
+ (instancetype _Nullable)deviceWithType:(MLCDeviceType)type selectsMultipleComputeDevices:(BOOL)selectsMultipleComputeDevices API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
+ (instancetype _Nullable)deviceWithGPUDevices:(nonnull NSArray<id<MTLDevice>> *)gpus;
@end

#ifdef __cplusplus
}
#endif
