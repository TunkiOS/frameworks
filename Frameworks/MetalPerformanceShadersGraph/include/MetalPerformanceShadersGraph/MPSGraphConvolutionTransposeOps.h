#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraphConvolutionOps.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphConvolutionTransposeOps)
- (nonnull MPSGraphTensor *)convolutionTranspose2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("convolutionTranspose2D(_:weights:outputShape:descriptor:name:)")));
- (nonnull MPSGraphTensor *)convolutionTranspose2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShape descriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("convolutionTranspose2D(_:weights:outputShapeTensor:descriptor:name:)")));
- (nonnull MPSGraphTensor *)convolutionTranspose2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name __attribute__((swift_name("convolutionTranspose2DDataGradient(_:weights:outputShape:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolutionTranspose2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("convolutionTranspose2DDataGradient(_:weights:outputShapeTensor:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolutionTranspose2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name __attribute__((swift_name("convolutionTranspose2DWeightsGradient(_:weights:outputShape:forwardConvolutionDescriptor:name:)")));
- (nonnull MPSGraphTensor *)convolutionTranspose2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)source outputShapeTensor:(nonnull MPSGraphTensor *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("convolutionTranspose2DWeightsGradient(_:weights:outputShapeTensor:forwardConvolutionDescriptor:name:)")));
@end

#ifdef __cplusplus
}
#endif
