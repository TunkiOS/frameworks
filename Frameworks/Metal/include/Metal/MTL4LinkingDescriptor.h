#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTL4ComputePipeline.h>
#import <Metal/MTL4RenderPipeline.h>
#import <Metal/MTL4FunctionDescriptor.h>
#import <Metal/MTL4BinaryFunction.h>
#import <Metal/MTLDynamicLibrary.h>

@class MTL4BinaryFunction;
@class MTLDynamicLibrary;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4StaticLinkingDescriptor : NSObject <NSCopying>
@property (readwrite, copy, nonatomic, nullable) NSArray<MTL4FunctionDescriptor *> *functionDescriptors;
@property (readwrite, copy, nonatomic, nullable) NSArray<MTL4FunctionDescriptor *> *privateFunctionDescriptors;
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,NSArray<MTL4FunctionDescriptor *> *> *groups;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineStageDynamicLinkingDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger maxCallStackDepth;
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *binaryLinkedFunctions;
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *preloadedLibraries;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineDynamicLinkingDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull vertexLinkingDescriptor;
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull fragmentLinkingDescriptor;
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull tileLinkingDescriptor;
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull objectLinkingDescriptor;
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull meshLinkingDescriptor;
@end

#ifdef __cplusplus
}
#endif
