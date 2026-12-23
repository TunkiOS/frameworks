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

/// For the newer commands: describes a static linking.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4StaticLinkingDescriptor : NSObject <NSCopying>
/// The function descriptors.
@property (readwrite, copy, nonatomic, nullable) NSArray<MTL4FunctionDescriptor *> *functionDescriptors;
/// The private function descriptors.
@property (readwrite, copy, nonatomic, nullable) NSArray<MTL4FunctionDescriptor *> *privateFunctionDescriptors;
/// The groups.
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,NSArray<MTL4FunctionDescriptor *> *> *groups;
@end

/// For the newer commands: describes a pipeline stage dynamic linking.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineStageDynamicLinkingDescriptor : NSObject <NSCopying>
/// The most there can be: call stack depth.
@property (readwrite, nonatomic) NSUInteger maxCallStackDepth;
/// The binary linked functions.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *binaryLinkedFunctions;
/// The preloaded libraries.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *preloadedLibraries;
@end

/// For the newer commands: describes a render pipeline dynamic linking.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineDynamicLinkingDescriptor : NSObject <NSCopying>
/// The vertex linking descriptor.
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull vertexLinkingDescriptor;
/// The fragment linking descriptor.
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull fragmentLinkingDescriptor;
/// The tile linking descriptor.
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull tileLinkingDescriptor;
/// The object linking descriptor.
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull objectLinkingDescriptor;
/// The mesh linking descriptor.
@property (readonly, nonatomic) MTL4PipelineStageDynamicLinkingDescriptor * _Nonnull meshLinkingDescriptor;
@end

#ifdef __cplusplus
}
#endif
