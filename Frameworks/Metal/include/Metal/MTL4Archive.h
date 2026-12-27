#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTL4ComputePipeline.h>
#import <Metal/MTL4RenderPipeline.h>

@class MTL4BinaryFunctionDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: archive.
API_AVAILABLE(ios(26.0), macos(26.0))
NS_SWIFT_SENDABLE
@protocol MTL4Archive <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nonnull MTL4PipelineStageDynamicLinkingDescriptor *)dynamicLinkingDescriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nonnull MTL4RenderPipelineDynamicLinkingDescriptor *)dynamicLinkingDescriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a binary function.
- (nullable id<MTL4BinaryFunction>)newBinaryFunctionWithDescriptor:(nonnull MTL4BinaryFunctionDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
