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

/// For the newer commands: how to make a visibility.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4VisibilityOptions : NSUInteger {
    /// Nothing.
    MTL4VisibilityOptionNone = 0,
    /// Device.
    MTL4VisibilityOptionDevice = 1 << 0,
    /// Resource alias.
    MTL4VisibilityOptionResourceAlias = 1 << 1
};

/// For the newer commands: command encoder.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandEncoder <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The command buffer.
@property (readonly, nonatomic, nullable) id<MTL4CommandBuffer> commandBuffer;
/// Makes later stages wait for earlier ones.
- (void)barrierAfterQueueStages:(MTLStages)afterQueueStages beforeStages:(MTLStages)beforeStages visibilityOptions:(MTL4VisibilityOptions)visibilityOptions;
/// Makes later stages wait for earlier ones.
- (void)barrierAfterStages:(MTLStages)afterStages beforeQueueStages:(MTLStages)beforeQueueStages visibilityOptions:(MTL4VisibilityOptions)visibilityOptions;
/// Makes later stages wait for earlier ones.
- (void)barrierAfterEncoderStages:(MTLStages)afterEncoderStages beforeEncoderStages:(MTLStages)beforeEncoderStages visibilityOptions:(MTL4VisibilityOptions)visibilityOptions;
/// Lets go who waits for a fence after some stages.
- (void)updateFence:(nonnull id<MTLFence>)fence afterEncoderStages:(MTLStages)afterEncoderStages;
/// Waits for a fence before some stages.
- (void)waitForFence:(nonnull id<MTLFence>)fence beforeEncoderStages:(MTLStages)beforeEncoderStages;
/// Adds a note for looking at later.
- (void)insertDebugSignpost:(nonnull NSString *)string;
/// Starts a named part.
- (void)pushDebugGroup:(nonnull NSString *)string;
/// Ends the named part.
- (void)popDebugGroup;
/// Ends the pass.
- (void)endEncoding;
@end

#ifdef __cplusplus
}
#endif
