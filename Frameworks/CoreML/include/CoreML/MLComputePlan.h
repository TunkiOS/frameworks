#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

@class MLComputePlanCost;
@class MLComputePlanDeviceUsage;
@class MLModelAsset;
@class MLModelConfiguration;
@class MLModelStructure;
@class MLModelStructureNeuralNetworkLayer;
@class MLModelStructureProgramOperation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((objc_subclassing_restricted)) __attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4))
@interface MLComputePlan : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (void)loadContentsOfURL:(nonnull NSURL *)url configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLComputePlan * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_async_name("load(contentsOf:configuration:)")));
+ (void)loadModelAsset:(nonnull MLModelAsset *)asset configuration:(nonnull MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLComputePlan * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_async_name("load(asset:configuration:)")));
- (nullable MLComputePlanCost *)estimatedCostOfMLProgramOperation:(nonnull MLModelStructureProgramOperation *)operation __attribute__((swift_name("cost(of:)")));
- (nullable MLComputePlanDeviceUsage *)computeDeviceUsageForNeuralNetworkLayer:(nonnull MLModelStructureNeuralNetworkLayer *)layer __attribute__((swift_name("computeDeviceUsage(for:)")));
- (nullable MLComputePlanDeviceUsage *)computeDeviceUsageForMLProgramOperation:(nonnull MLModelStructureProgramOperation *)operation __attribute__((swift_name("computeDeviceUsage(for:)")));
@property (readonly, nonatomic, strong) MLModelStructure * _Nonnull modelStructure;
@end

#ifdef __cplusplus
}
#endif
