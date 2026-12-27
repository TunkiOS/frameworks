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

/// For the newer commands: describes a machine learning pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4MachineLearningPipelineDescriptor : MTL4PipelineDescriptor
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The machine learning function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *machineLearningFunctionDescriptor;
/// Sets how large an input is.
- (void)setInputDimensions:(MTLTensorExtents * _Nullable)dimensions atBufferIndex:(NSInteger)bufferIndex;
/// Sets several input dimensions of the function.
- (void)setInputDimensions:(nonnull NSArray<MTLTensorExtents *> *)dimensions withRange:(NSRange)range;
/// How large an input is.
- (MTLTensorExtents * _Nullable)inputDimensionsAtBufferIndex:(NSInteger)bufferIndex;
/// Makes everything as it was at first.
- (void)reset;
@end

/// For the newer commands: machine learning pipeline reflection.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4MachineLearningPipelineReflection : NSObject
/// The bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *bindings;
@end

/// For the newer commands: machine learning pipeline state.
API_AVAILABLE(ios(26.0), macos(26.0))
NS_SWIFT_SENDABLE
@protocol MTL4MachineLearningPipelineState <MTLAllocation, NSObject>
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The reflection.
@property (readonly, nullable) MTL4MachineLearningPipelineReflection *reflection;
/// The intermediates heap size.
@property (readonly) NSUInteger intermediatesHeapSize;
@end

#ifdef __cplusplus
}
#endif
