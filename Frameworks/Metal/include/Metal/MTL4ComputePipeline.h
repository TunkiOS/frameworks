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

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4ComputePipelineDescriptor : MTL4PipelineDescriptor
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *computeFunctionDescriptor;
@property (readwrite, nonatomic) BOOL threadGroupSizeIsMultipleOfThreadExecutionWidth;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup;
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup;
@property (readwrite, nonatomic) BOOL supportBinaryLinking;
@property (copy, nonatomic, nullable) MTL4StaticLinkingDescriptor *staticLinkingDescriptor;
@property (readwrite, nonatomic) MTL4IndirectCommandBufferSupportState supportIndirectCommandBuffers;
@property (readwrite, nonatomic) MTLForwardProgressUsage forwardProgressUsage API_AVAILABLE(ios(27.0), macos(27.0));
@property (readwrite, nonatomic) MTLContentionRelief contentionRelief API_AVAILABLE(ios(27.0), macos(27.0));
@property (readwrite, nonatomic) BOOL optimizeForPersistentKernel API_AVAILABLE(ios(27.0), macos(27.0));
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
