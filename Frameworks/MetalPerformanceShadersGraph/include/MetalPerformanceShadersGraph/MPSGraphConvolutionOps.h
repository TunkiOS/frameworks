#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphConvolution2DOpDescriptor : MPSGraphObject <NSCopying>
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
@property (readwrite, nonatomic) NSUInteger groups;
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY groups:(NSUInteger)groups paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout;
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY groups:(NSUInteger)groups paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout;
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom;
@end

API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3))
@interface MPSGraphConvolution3DOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger strideInX;
@property (readwrite, nonatomic) NSUInteger strideInY;
@property (readwrite, nonatomic) NSUInteger strideInZ;
@property (readwrite, nonatomic) NSUInteger dilationRateInX;
@property (readwrite, nonatomic) NSUInteger dilationRateInY;
@property (readwrite, nonatomic) NSUInteger dilationRateInZ;
@property (readwrite, nonatomic) NSUInteger paddingLeft;
@property (readwrite, nonatomic) NSUInteger paddingRight;
@property (readwrite, nonatomic) NSUInteger paddingTop;
@property (readwrite, nonatomic) NSUInteger paddingBottom;
@property (readwrite, nonatomic) NSUInteger paddingFront;
@property (readwrite, nonatomic) NSUInteger paddingBack;
@property (readwrite, nonatomic) MPSGraphPaddingStyle paddingStyle;
@property (readwrite, nonatomic) MPSGraphTensorNamedDataLayout dataLayout;
@property (readwrite, nonatomic) MPSGraphTensorNamedDataLayout weightsLayout;
@property (readwrite, nonatomic) NSUInteger groups;
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY strideInZ:(NSUInteger)strideInZ dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY dilationRateInZ:(NSUInteger)dilationRateInZ groups:(NSUInteger)groups paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingFront:(NSUInteger)paddingFront paddingBack:(NSUInteger)paddingBack paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout;
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY strideInZ:(NSUInteger)strideInZ dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY dilationRateInZ:(NSUInteger)dilationRateInZ groups:(NSUInteger)groups paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout;
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingFront:(NSUInteger)paddingFront paddingBack:(NSUInteger)paddingBack;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphConvolutionOps)
- (nonnull MPSGraphTensor *)convolution2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("convolution2D(_:weights:descriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name __attribute__((swift_name("convolution2DDataGradient(_:weights:outputShape:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("convolution2DDataGradient(_:weights:outputShapeTensor:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name __attribute__((swift_name("convolution2DWeightsGradient(_:source:outputShape:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("convolution2DWeightsGradient(_:source:outputShapeTensor:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution3DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)descriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) __attribute__((swift_name("convolution3D(_:weights:descriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution3DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) __attribute__((swift_name("convolution3DDataGradient(_:weights:outputShape:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution3DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) __attribute__((swift_name("convolution3DDataGradient(_:weights:outputShapeTensor:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution3DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) __attribute__((swift_name("convolution3DWeightsGradient(_:source:outputShape:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolution3DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) __attribute__((swift_name("convolution3DWeightsGradient(_:source:outputShapeTensor:forwardConvolutionDescriptor:name:)")));
@end

#ifdef __cplusplus
}
#endif
