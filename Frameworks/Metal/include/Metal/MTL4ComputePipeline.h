#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTL4PipelineState.h>
#import <Metal/MTLComputePipeline.h>

@protocol MTL4BinaryFunction;
@protocol MTLDynamicLibrary;
@class MTL4FunctionDescriptor;
@class MTLComputePipelineReflection;
@class MTL4StaticLinkingDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a compute pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4ComputePipelineDescriptor : MTL4PipelineDescriptor
/// The compute function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *computeFunctionDescriptor;
/// Whether this is so: thread group size is multiple of thread execution width.
@property (readwrite, nonatomic) BOOL threadGroupSizeIsMultipleOfThreadExecutionWidth;
/// The most there can be: total threads per threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup;
/// How many it has to be: threads per threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup;
/// Whether it can do this: binary linking.
@property (readwrite, nonatomic) BOOL supportBinaryLinking;
/// The static linking descriptor.
@property (copy, nonatomic, nullable) MTL4StaticLinkingDescriptor *staticLinkingDescriptor;
/// Whether it can do this: indirect command buffers.
@property (readwrite, nonatomic) MTL4IndirectCommandBufferSupportState supportIndirectCommandBuffers;
/// The forward progress usage.
@property (readwrite, nonatomic) MTLForwardProgressUsage forwardProgressUsage API_AVAILABLE(ios(27.0), macos(27.0));
/// The contention relief.
@property (readwrite, nonatomic) MTLContentionRelief contentionRelief API_AVAILABLE(ios(27.0), macos(27.0));
/// Whether this is so: optimize for persistent kernel.
@property (readwrite, nonatomic) BOOL optimizeForPersistentKernel API_AVAILABLE(ios(27.0), macos(27.0));
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
