#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTL4PipelineState.h>
#import <Metal/MTL4FunctionDescriptor.h>
#import <Metal/MTLTensor.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4MachineLearningPipelineDescriptor : MTL4PipelineDescriptor
@property (copy, nonatomic, nullable) NSString *label;
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *machineLearningFunctionDescriptor;
- (void)setInputDimensions:(MTLTensorExtents * _Nullable)dimensions atBufferIndex:(NSInteger)bufferIndex;
- (void)setInputDimensions:(nonnull NSArray<MTLTensorExtents *> *)dimensions withRange:(NSRange)range;
- (MTLTensorExtents * _Nullable)inputDimensionsAtBufferIndex:(NSInteger)bufferIndex;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4MachineLearningPipelineReflection : NSObject
@property (readonly, nonnull) NSArray<id<MTLBinding>> *bindings;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4MachineLearningPipelineState <MTLAllocation, NSObject>
@property (readonly, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) MTL4MachineLearningPipelineReflection *reflection;
@property (readonly) NSUInteger intermediatesHeapSize;
@end

#ifdef __cplusplus
}
#endif
