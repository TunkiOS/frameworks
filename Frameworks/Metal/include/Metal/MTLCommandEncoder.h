#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLResourceUsage : NSUInteger;
typedef enum MTLResourceUsage MTLResourceUsage;

enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLResourceUsage : NSUInteger {
    MTLResourceUsageRead = 1 << 0,
    MTLResourceUsageWrite = 1 << 1,
    MTLResourceUsageSample API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0)) = 1 << 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLBarrierScope : NSUInteger;
typedef enum MTLBarrierScope MTLBarrierScope;

enum API_AVAILABLE(macos(10.14), ios(12.0)) MTLBarrierScope : NSUInteger {
    MTLBarrierScopeBuffers = 1 << 0,
    MTLBarrierScopeTextures = 1 << 1,
    MTLBarrierScopeRenderTargets API_AVAILABLE(macos(10.14), macCatalyst(13.0)) API_UNAVAILABLE(ios) = 1 << 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLStages : NSUInteger;
typedef enum MTLStages MTLStages;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLStages : NSUInteger {
    MTLStageVertex = 1 << 0,
    MTLStageFragment = 1 << 1,
    MTLStageTile = 1 << 2,
    MTLStageObject = 1 << 3,
    MTLStageMesh = 1 << 4,
    MTLStageResourceState = 1 << 26,
    MTLStageDispatch = 1 << 27,
    MTLStageBlit = 1 << 28,
    MTLStageAccelerationStructure = 1 << 29,
    MTLStageMachineLearning = 1 << 30,
    MTLStageAll = 9223372036854775807L
};

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLCommandEncoder <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (copy, atomic, nullable) NSString *label;
- (void)endEncoding;
- (void)barrierAfterQueueStages:(MTLStages)afterQueueStages beforeStages:(MTLStages)beforeStages API_AVAILABLE(macos(26.0), ios(26.0));
- (void)insertDebugSignpost:(nonnull NSString *)string;
- (void)pushDebugGroup:(nonnull NSString *)string;
- (void)popDebugGroup;
@end

#ifdef __cplusplus
}
#endif
