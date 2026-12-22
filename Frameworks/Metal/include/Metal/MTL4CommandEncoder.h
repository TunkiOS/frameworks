#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLFence.h>
#import <Metal/MTLCommandEncoder.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTL4VisibilityOptions : NSUInteger;
typedef enum MTL4VisibilityOptions MTL4VisibilityOptions;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4VisibilityOptions : NSUInteger {
    MTL4VisibilityOptionNone = 0,
    MTL4VisibilityOptionDevice = 1 << 0,
    MTL4VisibilityOptionResourceAlias = 1 << 1
};

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandEncoder <NSObject>
@property (copy, atomic, nullable) NSString *label;
@property (readonly, nonatomic, nullable) id<MTL4CommandBuffer> commandBuffer;
- (void)barrierAfterQueueStages:(MTLStages)afterQueueStages beforeStages:(MTLStages)beforeStages visibilityOptions:(MTL4VisibilityOptions)visibilityOptions;
- (void)barrierAfterStages:(MTLStages)afterStages beforeQueueStages:(MTLStages)beforeQueueStages visibilityOptions:(MTL4VisibilityOptions)visibilityOptions;
- (void)barrierAfterEncoderStages:(MTLStages)afterEncoderStages beforeEncoderStages:(MTLStages)beforeEncoderStages visibilityOptions:(MTL4VisibilityOptions)visibilityOptions;
- (void)updateFence:(nonnull id<MTLFence>)fence afterEncoderStages:(MTLStages)afterEncoderStages;
- (void)waitForFence:(nonnull id<MTLFence>)fence beforeEncoderStages:(MTLStages)beforeEncoderStages;
- (void)insertDebugSignpost:(nonnull NSString *)string;
- (void)pushDebugGroup:(nonnull NSString *)string;
- (void)popDebugGroup;
- (void)endEncoding;
@end

#ifdef __cplusplus
}
#endif
