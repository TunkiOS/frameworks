#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNConvolution.h>
#import <MPSMatrix/MPSMatrix.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSRNNSequenceDirection : NSUInteger;
typedef enum MPSRNNSequenceDirection MPSRNNSequenceDirection;

enum MPSRNNSequenceDirection : NSUInteger {
    MPSRNNSequenceDirectionForward API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("forward"))) = 0,
    MPSRNNSequenceDirectionBackward API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
};
enum __attribute__((enum_extensibility(open))) MPSRNNBidirectionalCombineMode : NSUInteger;
typedef enum MPSRNNBidirectionalCombineMode MPSRNNBidirectionalCombineMode;

enum MPSRNNBidirectionalCombineMode : NSUInteger {
    MPSRNNBidirectionalCombineModeNone API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("none"))) = 0,
    MPSRNNBidirectionalCombineModeAdd API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSRNNBidirectionalCombineModeConcatenate API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
};

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSRNNDescriptor : NSObject
@property (readwrite, nonatomic) NSUInteger inputFeatureChannels;
@property (readwrite, nonatomic) NSUInteger outputFeatureChannels;
@property (readwrite, nonatomic) BOOL useLayerInputUnitTransformMode;
@property (readwrite, nonatomic) BOOL useFloat32Weights;
@property (readwrite, nonatomic) MPSRNNSequenceDirection layerSequenceDirection;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSRNNSingleGateDescriptor : MPSRNNDescriptor
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> inputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> recurrentWeights;
+ (nonnull instancetype)createRNNSingleGateDescriptorWithInputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSGRUDescriptor : MPSRNNDescriptor
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> inputGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> inputGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> recurrentGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> recurrentGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> outputGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> outputGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> outputGateInputGateWeights;
@property (readwrite, nonatomic) float gatePnormValue;
@property (readwrite, nonatomic) BOOL flipOutputGates;
+ (nonnull instancetype)createGRUDescriptorWithInputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSLSTMDescriptor : MPSRNNDescriptor
@property (readwrite, nonatomic) BOOL memoryWeightsAreDiagonal;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> inputGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> inputGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> inputGateMemoryWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> forgetGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> forgetGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> forgetGateMemoryWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> outputGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> outputGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> outputGateMemoryWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> cellGateInputWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> cellGateRecurrentWeights;
@property (readwrite, retain, nonatomic, nullable) id<MPSCNNConvolutionDataSource> cellGateMemoryWeights;
@property (readwrite, nonatomic) MPSCNNNeuronType cellToOutputNeuronType;
@property (readwrite, nonatomic) float cellToOutputNeuronParamA;
@property (readwrite, nonatomic) float cellToOutputNeuronParamB;
@property (readwrite, nonatomic) float cellToOutputNeuronParamC;
+ (nonnull instancetype)createLSTMDescriptorWithInputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSRNNRecurrentImageState : MPSState
- (nullable MPSImage *)getRecurrentOutputImageForLayerIndex:(NSUInteger)layerIndex;
- (nullable MPSImage *)getMemoryCellImageForLayerIndex:(NSUInteger)layerIndex;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSRNNImageInferenceLayer : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger inputFeatureChannels;
@property (readonly, nonatomic) NSUInteger outputFeatureChannels;
@property (readonly, nonatomic) NSUInteger numberOfLayers;
@property (readwrite, nonatomic) BOOL recurrentOutputIsTemporary;
@property (readwrite, nonatomic) BOOL storeAllIntermediateStates;
@property (readwrite, nonatomic) MPSRNNBidirectionalCombineMode bidirectionalCombineMode;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptor:(nonnull const MPSRNNDescriptor *)rnnDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptors:(NSArray<const MPSRNNDescriptor *> * _Nonnull)rnnDescriptors __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages destinationImages:(NSArray<MPSImage *> * _Nonnull)destinationImages recurrentInputState:(MPSRNNRecurrentImageState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentImageState *> * _Nullable)recurrentOutputStates __attribute__((swift_name("encodeSequence(commandBuffer:sourceImages:destinationImages:recurrentInputState:recurrentOutputStates:)")));
- (void)encodeBidirectionalSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceSequence:(NSArray<MPSImage *> * _Nonnull)sourceSequence destinationForwardImages:(NSArray<MPSImage *> * _Nonnull)destinationForwardImages destinationBackwardImages:(NSArray<MPSImage *> * _Nullable)destinationBackwardImages __attribute__((swift_name("encodeBidirectionalSequence(commandBuffer:sourceSequence:destinationForwardImages:destinationBackwardImages:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSRNNRecurrentMatrixState : MPSState
- (nullable MPSMatrix *)getRecurrentOutputMatrixForLayerIndex:(NSUInteger)layerIndex;
- (nullable MPSMatrix *)getMemoryCellMatrixForLayerIndex:(NSUInteger)layerIndex;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSRNNMatrixInferenceLayer : MPSKernel
@property (readonly, nonatomic) NSUInteger inputFeatureChannels;
@property (readonly, nonatomic) NSUInteger outputFeatureChannels;
@property (readonly, nonatomic) NSUInteger numberOfLayers;
@property (readwrite, nonatomic) BOOL recurrentOutputIsTemporary;
@property (readwrite, nonatomic) BOOL storeAllIntermediateStates;
@property (readwrite, nonatomic) MPSRNNBidirectionalCombineMode bidirectionalCombineMode;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptor:(nonnull const MPSRNNDescriptor *)rnnDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptors:(NSArray<const MPSRNNDescriptor *> * _Nonnull)rnnDescriptors __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices sourceOffsets:(NSUInteger * _Nullable)sourceOffsets destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices destinationOffsets:(NSUInteger * _Nullable)destinationOffsets recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates __attribute__((swift_name("encodeSequence(commandBuffer:sourceMatrices:sourceOffsets:destinationMatrices:destinationOffsets:recurrentInputState:recurrentOutputStates:)"))) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)encodeSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates __attribute__((swift_name("encodeSequence(commandBuffer:sourceMatrices:destinationMatrices:recurrentInputState:recurrentOutputStates:)")));
- (void)encodeBidirectionalSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceSequence:(NSArray<MPSMatrix *> * _Nonnull)sourceSequence destinationForwardMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationForwardMatrices destinationBackwardMatrices:(NSArray<MPSMatrix *> * _Nullable)destinationBackwardMatrices __attribute__((swift_name("encodeBidirectionalSequence(commandBuffer:sourceSequence:destinationForwardMatrices:destinationBackwardMatrices:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSRNNMatrixTrainingState : MPSState
@end

enum __attribute__((enum_extensibility(open))) MPSRNNMatrixId : NSUInteger;
typedef enum MPSRNNMatrixId MPSRNNMatrixId;

enum MPSRNNMatrixId : NSUInteger {
    MPSRNNMatrixIdSingleGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) __attribute__((swift_name("SingleGateInputWeights"))) = 0,
    MPSRNNMatrixIdSingleGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdSingleGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMInputGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMInputGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMInputGateMemoryWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMInputGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMForgetGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMForgetGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMForgetGateMemoryWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMForgetGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMMemoryGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMMemoryGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMMemoryGateMemoryWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMMemoryGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMOutputGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMOutputGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMOutputGateMemoryWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdLSTMOutputGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUInputGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUInputGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUInputGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRURecurrentGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRURecurrentGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRURecurrentGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUOutputGateInputWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUOutputGateRecurrentWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUOutputGateInputGateWeights API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixIdGRUOutputGateBiasTerms API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)),
    MPSRNNMatrixId_count
};

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSRNNMatrixTrainingLayer : MPSKernel
@property (readonly, nonatomic) NSUInteger inputFeatureChannels;
@property (readonly, nonatomic) NSUInteger outputFeatureChannels;
@property (readwrite, nonatomic) BOOL storeAllIntermediateStates;
@property (readwrite, nonatomic) BOOL recurrentOutputIsTemporary;
@property (readwrite, nonatomic) BOOL trainingStateIsTemporary;
@property (readwrite, nonatomic) BOOL accumulateWeightGradients;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptor:(nonnull const MPSRNNDescriptor *)rnnDescriptor trainableWeights:(NSMutableArray<MPSMatrix *> * _Nonnull)trainableWeights __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)createWeightGradientMatrices:(NSMutableArray<MPSMatrix *> * _Nonnull)matricesOut dataType:(MPSDataType)dataType API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)createTemporaryWeightGradientMatrices:(NSMutableArray<MPSMatrix *> * _Nonnull)matricesOut dataType:(MPSDataType)dataType commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)createWeightMatrices:(NSMutableArray<MPSMatrix *> * _Nonnull)matricesOut API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeCopyWeightsToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer weights:(NSArray<MPSMatrix *> * _Nonnull)weights matrixId:(MPSRNNMatrixId)matrixId matrix:(MPSMatrix * _Nonnull)matrix copyFromWeightsToMatrix:(BOOL)copyFromWeightsToMatrix matrixOffset:(MTLOrigin)matrixOffset __attribute__((swift_name("encodeCopyWeights(commandBuffer:weights:matrixId:matrix:copyFromWeightsToMatrix:matrixOffset:)")));
- (void)encodeForwardSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices sourceOffsets:(NSUInteger * _Nullable)sourceOffsets destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices destinationOffsets:(NSUInteger * _Nullable)destinationOffsets trainingStates:(NSMutableArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights __attribute__((swift_name("encodeForwardSequence(commandBuffer:sourceMatrices:sourceOffsets:destinationMatrices:destinationOffsets:trainingStates:recurrentInputState:recurrentOutputStates:weights:)")));
- (void)encodeForwardSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices trainingStates:(NSMutableArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights __attribute__((swift_name("encodeForwardSequence(commandBuffer:sourceMatrices:destinationMatrices:trainingStates:weights:)")));
- (void)encodeGradientSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer forwardSources:(NSArray<MPSMatrix *> * _Nonnull)forwardSources forwardSourceOffsets:(NSUInteger * _Nullable)forwardSourceOffsets sourceGradients:(NSArray<MPSMatrix *> * _Nonnull)sourceGradients sourceGradientOffsets:(NSUInteger * _Nullable)sourceGradientOffsets destinationGradients:(NSArray<MPSMatrix *> * _Nullable)destinationGradients destinationOffsets:(NSUInteger * _Nullable)destinationOffsets weightGradients:(NSArray<MPSMatrix *> * _Nullable)weightGradients trainingStates:(NSArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights __attribute__((swift_name("encodeGradientSequence(commandBuffer:forwardSources:forwardSourceOffsets:sourceGradients:sourceOffsets:destinationGradients:destinationOffsets:weightGradients:trainingStates:recurrentInputState:recurrentOutputStates:weights:)")));
- (void)encodeGradientSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer forwardSources:(NSArray<MPSMatrix *> * _Nonnull)forwardSources sourceGradients:(NSArray<MPSMatrix *> * _Nonnull)sourceGradients destinationGradients:(NSArray<MPSMatrix *> * _Nullable)destinationGradients weightGradients:(NSArray<MPSMatrix *> * _Nullable)weightGradients trainingStates:(NSArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights __attribute__((swift_name("encodeGradientSequence(commandBuffer:forwardSources:sourceGradients:destinationGradients:weightGradients:trainingStates:weights:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

#ifdef __cplusplus
}
#endif
