#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphDepthwiseConvolution2DOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger strideInX;
@property (readwrite, nonatomic) NSUInteger strideInY;
@property (readwrite, nonatomic) NSUInteger dilationRateInX;
@property (readwrite, nonatomic) NSUInteger dilationRateInY;
@property (readwrite, nonatomic) NSUInteger paddingLeft;
@property (readwrite, nonatomic) NSUInteger paddingRight;
@property (readwrite, nonatomic) NSUInteger paddingTop;
@property (readwrite, nonatomic) NSUInteger paddingBottom;
@property (readwrite, nonatomic) MPSGraphPaddingStyle paddingStyle;
@property (readwrite, nonatomic) MPSGraphTensorNamedDataLayout dataLayout;
@property (readwrite, nonatomic) MPSGraphTensorNamedDataLayout weightsLayout;
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout;
+ (nullable instancetype)descriptorWithDataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout;
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphDepthwiseConvolution3DOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull strides;
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull dilationRates;
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull paddingValues;
@property (readwrite, nonatomic) MPSGraphPaddingStyle paddingStyle;
@property (readwrite, nonatomic) NSInteger channelDimensionIndex;
+ (nullable instancetype)descriptorWithStrides:(NSArray<NSNumber *> * _Nonnull)strides dilationRates:(NSArray<NSNumber *> * _Nonnull)dilationRates paddingValues:(NSArray<NSNumber *> * _Nonnull)paddingValues paddingStyle:(MPSGraphPaddingStyle)paddingStyle;
+ (nullable instancetype)descriptorWithPaddingStyle:(MPSGraphPaddingStyle)paddingStyle;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphDepthwiseConvolutionOps)
- (nonnull MPSGraphTensor *)depthwiseConvolution2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphDepthwiseConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("depthwiseConvolution2D(_:weights:descriptor:name:)")));
- (nonnull MPSGraphTensor *)depthwiseConvolution2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphDepthwiseConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("depthwiseConvolution2DDataGradient(_:weights:outputShape:descriptor:name:)")));
- (nonnull MPSGraphTensor *)depthwiseConvolution2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphDepthwiseConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("depthwiseConvolution2DWeightsGradient(_:source:outputShape:descriptor:name:)")));
- (nonnull MPSGraphTensor *)depthwiseConvolution3DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(MPSGraphDepthwiseConvolution3DOpDescriptor * _Nonnull)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("depthwiseConvolution3D(_:weights:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)depthwiseConvolution3DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(MPSShape * _Nullable)outputShape descriptor:(MPSGraphDepthwiseConvolution3DOpDescriptor * _Nonnull)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("depthwiseConvolution3DDataGradient(_:weights:outputShape:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)depthwiseConvolution3DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphDepthwiseConvolution3DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("depthwiseConvolution3DWeightsGradient(_:source:outputShape:descriptor:name:)")));
@end

#ifdef __cplusplus
}
#endif
