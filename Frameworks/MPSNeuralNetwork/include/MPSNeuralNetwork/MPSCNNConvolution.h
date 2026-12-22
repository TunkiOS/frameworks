#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>
#import <MPSNeuralNetwork/MPSCNNNormalization.h>
#import <MPSNeuralNetwork/MPSCNNNeuronType.h>
#import <MPSNeuralNetwork/MPSCNNNeuron.h>
#import <MPSCore/MPSState.h>
#import <MPSNeuralNetwork/MPSNNGradientState.h>
#import <simd/simd.h>

@class MPSNNFilterNode;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNConvolutionDescriptor : NSObject <NSSecureCoding, NSCopying>
@property (readwrite, nonatomic) NSUInteger kernelWidth;
@property (readwrite, nonatomic) NSUInteger kernelHeight;
@property (readwrite, nonatomic) NSUInteger inputFeatureChannels;
@property (readwrite, nonatomic) NSUInteger outputFeatureChannels;
@property (readwrite, nonatomic) NSUInteger strideInPixelsX;
@property (readwrite, nonatomic) NSUInteger strideInPixelsY;
@property (readwrite, nonatomic) NSUInteger groups;
@property (readwrite, nonatomic) NSUInteger dilationRateX;
@property (readwrite, nonatomic) NSUInteger dilationRateY;
@property (readwrite, retain, nonatomic) MPSNNNeuronDescriptor * _Nonnull fusedNeuronDescriptor API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, retain, nonatomic) const MPSCNNNeuron *neuron API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
@property (readonly, class) BOOL supportsSecureCoding API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
- (void)encodeWithCoder:(NSCoder * _Nonnull)aCoder API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((objc_designated_initializer));
+ (nonnull instancetype)cnnConvolutionDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels neuronFilter:(const MPSCNNNeuron * _Nullable)neuronFilter API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
+ (nonnull instancetype)cnnConvolutionDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)setBatchNormalizationParametersForInferenceWithMean:(const float * _Nullable)mean variance:(const float * _Nullable)variance gamma:(const float * _Nullable)gamma beta:(const float * _Nullable)beta epsilon:(const float)epsilon API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
- (MPSCNNNeuronType)neuronType API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
- (float)neuronParameterA API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
- (float)neuronParameterB API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
- (void)setNeuronToPReLUWithParametersA:(NSData * _Nonnull)A API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNSubPixelConvolutionDescriptor : MPSCNNConvolutionDescriptor
@property (readwrite, nonatomic) NSUInteger subPixelScaleFactor;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNDepthWiseConvolutionDescriptor : MPSCNNConvolutionDescriptor
@property (readonly, nonatomic) NSUInteger channelMultiplier;
@end

enum __attribute__((enum_extensibility(open))) MPSCNNConvolutionWeightsLayout : uint32_t;
typedef enum MPSCNNConvolutionWeightsLayout MPSCNNConvolutionWeightsLayout;

enum MPSCNNConvolutionWeightsLayout : uint32_t {
    MPSCNNConvolutionWeightsLayoutOHWI API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("OHWI"))) = 0
};
enum __attribute__((enum_extensibility(open))) MPSCNNWeightsQuantizationType : uint32_t;
typedef enum MPSCNNWeightsQuantizationType MPSCNNWeightsQuantizationType;

enum MPSCNNWeightsQuantizationType : uint32_t {
    MPSCNNWeightsQuantizationTypeNone API_AVAILABLE(macos(10.14), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("none"))) = 0,
    MPSCNNWeightsQuantizationTypeLinear API_AVAILABLE(macos(10.14), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("none"))) = 1,
    MPSCNNWeightsQuantizationTypeLookupTable API_AVAILABLE(macos(10.14), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("none"))) = 2
};
@class MPSCNNConvolution;
@protocol MPSCNNConvolutionDataSource;

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNConvolutionGradientState : MPSNNGradientState <MPSImageSizeEncodingState>
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull gradientForWeights;
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull gradientForBiases;
@property (readonly, retain, nonatomic, nonnull) MPSCNNConvolution *convolution;
@property (readonly, nonatomic) MPSCNNConvolutionWeightsLayout gradientForWeightsLayout API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
@end

typedef NSArray<MPSCNNConvolutionGradientState *> MPSCNNConvolutionGradientStateBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@class MPSCNNConvolutionTranspose;

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNConvolutionTransposeGradientState : MPSCNNConvolutionGradientState
@property (readonly, retain, nonatomic, nonnull) MPSCNNConvolutionTranspose *convolutionTranspose;
@end

typedef NSArray<MPSCNNConvolutionTransposeGradientState *> MPSCNNConvolutionTransposeGradientStateBatch API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0));

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNConvolutionWeightsAndBiasesState : MPSState
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull weights;
@property (readonly, nonatomic) id<MTLBuffer> _Nullable biases;
@property (readonly, nonatomic) NSUInteger weightsOffset;
@property (readonly, nonatomic) NSUInteger biasesOffset;
- (nonnull instancetype)initWithWeights:(id<MTLBuffer> _Nonnull)weights biases:(id<MTLBuffer> _Nullable)biases;
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device cnnConvolutionDescriptor:(MPSCNNConvolutionDescriptor * _Nonnull)descriptor;
+ (nonnull instancetype)temporaryCNNConvolutionWeightsAndBiasesStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer cnnConvolutionDescriptor:(MPSCNNConvolutionDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithWeights:(id<MTLBuffer> _Nonnull)weights weightsOffset:(NSUInteger)weightsOffset biases:(id<MTLBuffer> _Nullable)biases biasesOffset:(NSUInteger)biasesOffset cnnConvolutionDescriptor:(MPSCNNConvolutionDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0));
@end

@protocol MPSCNNConvolutionDataSource <NSCopying, NSObject>
- (MPSDataType)dataType;
- (MPSCNNConvolutionDescriptor * _Nonnull)descriptor;
- (void * _Nonnull)weights;
- (float * _Nullable)biasTerms;
- (BOOL)load;
- (void)purge;
- (NSString * _Nullable)label;
@optional
- (vector_float2 * _Nonnull)rangesForUInt8Kernel;
- (float * _Nonnull)lookupTableForUInt8Kernel;
- (MPSCNNWeightsQuantizationType)weightsQuantizationType;
- (MPSCNNConvolutionWeightsAndBiasesState * _Nullable)updateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gradientState:(MPSCNNConvolutionGradientState * _Nonnull)gradientState sourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)sourceState API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (BOOL)updateWithGradientState:(MPSCNNConvolutionGradientState * _Nonnull)gradientState sourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)sourceState API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (MPSCNNConvolutionWeightsLayout)weightsLayout API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0));
- (MPSDataType)kernelWeightsDataType API_AVAILABLE(macos(11.0), ios(14.0), macCatalyst(14.0), tvos(14.0));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNConvolution : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger inputFeatureChannels;
@property (readonly, nonatomic) NSUInteger outputFeatureChannels;
@property (readonly, nonatomic) NSUInteger groups;
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNConvolutionDataSource> dataSource;
@property (readonly, nonatomic) NSUInteger subPixelScaleFactor;
@property (readonly, nonatomic) const MPSCNNNeuron *neuron API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
@property (readonly, nonatomic) MPSCNNNeuronType neuronType API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.13, 10.14), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@property (readonly, nonatomic) float neuronParameterA API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.13, 10.14), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@property (readonly, nonatomic) float neuronParameterB API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.13, 10.14), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@property (readonly, nonatomic) float neuronParameterC API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.13, 10.14), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@property (readonly, nonatomic) MPSNNNeuronDescriptor * _Nullable fusedNeuronDescriptor API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
@property (readonly, nonatomic) NSUInteger channelMultiplier;
@property (readwrite, nonatomic) MPSNNConvolutionAccumulatorPrecisionOption accumulatorPrecisionOption API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionDescriptor:(const MPSCNNConvolutionDescriptor * _Nonnull)convolutionDescriptor kernelWeights:(const float * _Nonnull)kernelWeights biasTerms:(const float * _Nullable)biasTerms flags:(MPSCNNConvolutionFlags)flags __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (MPSCNNConvolutionGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionGradientStateBatch * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionGradientStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (void)reloadWeightsAndBiasesFromDataSource API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)reloadWeightsAndBiasesWithDataSource:(id<MPSCNNConvolutionDataSource> _Nonnull)dataSource API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)exportWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer resultStateCanBeTemporary:(BOOL)resultStateCanBeTemporary API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSCNNConvolutionGradientOption : NSUInteger;
typedef enum MPSCNNConvolutionGradientOption MPSCNNConvolutionGradientOption;

enum MPSCNNConvolutionGradientOption : NSUInteger {
    MPSCNNConvolutionGradientOptionGradientWithData API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("gradientWithData"))) = 1U,
    MPSCNNConvolutionGradientOptionGradientWithWeightsAndBias API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("gradientWithWeightsAndBias"))) = 2U,
    MPSCNNConvolutionGradientOptionAll API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("all"))) = MPSCNNConvolutionGradientOptionGradientWithData | MPSCNNConvolutionGradientOptionGradientWithWeightsAndBias
};

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNConvolutionGradient : MPSCNNGradientKernel
@property (readonly, nonatomic) NSUInteger sourceGradientFeatureChannels;
@property (readonly, nonatomic) NSUInteger sourceImageFeatureChannels;
@property (readonly, nonatomic) NSUInteger groups;
@property (readonly, nonatomic) NSUInteger channelMultiplier;
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNConvolutionDataSource> dataSource;
@property (readwrite, nonatomic) MPSCNNConvolutionGradientOption gradientOption;
@property (readwrite, nonatomic) BOOL serializeWeightsAndBiases API_DEPRECATED("No longer supported.", ios(11.3, 12.0), macos(10.13.4, 10.14), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)reloadWeightsAndBiasesFromDataSource;
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNFullyConnected : MPSCNNConvolution
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionDescriptor:(const MPSCNNConvolutionDescriptor * _Nonnull)convolutionDescriptor kernelWeights:(const float * _Nonnull)kernelWeights biasTerms:(const float * _Nullable)biasTerms flags:(MPSCNNConvolutionFlags)flags __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macos, macCatalyst);
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNFullyConnectedGradient : MPSCNNConvolutionGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNConvolutionTranspose : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger inputFeatureChannels;
@property (readonly, nonatomic) NSUInteger outputFeatureChannels;
@property (readwrite, nonatomic) NSInteger kernelOffsetX;
@property (readwrite, nonatomic) NSInteger kernelOffsetY;
@property (readonly, nonatomic) NSUInteger groups;
@property (readwrite, nonatomic) MPSNNConvolutionAccumulatorPrecisionOption accumulatorPrecisionOption API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNConvolutionDataSource> dataSource API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15.0), tvos(13.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientState * _Nullable)convolutionGradientState API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encode(commandBuffer:sourceImage:convolutionGradientState:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage convolutionGradientStates:(MPSCNNConvolutionGradientStateBatch * _Nullable)convolutionGradientState API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:convolutionGradientStates:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientState * _Nullable)convolutionGradientState destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encode(commandBuffer:sourceImage:convolutionGradientState:destinationImage:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage convolutionGradientStates:(MPSCNNConvolutionGradientStateBatch * _Nullable)convolutionGradientState destinationImages:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:convolutionGradientStates:destinationImages:)")));
- (MPSCNNConvolutionTransposeGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionTransposeGradientStateBatch * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionTransposeGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSCNNConvolutionTransposeGradientStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (void)reloadWeightsAndBiasesFromDataSource API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0));
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0));
- (MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)exportWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer resultStateCanBeTemporary:(BOOL)resultStateCanBeTemporary API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientState * _Nullable)convolutionGradientState destinationState:(MPSCNNConvolutionTransposeGradientState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:sourceImage:convolutionGradientState:destinationState:destinationStateIsTemporary:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages convolutionGradientStates:(MPSCNNConvolutionGradientStateBatch * _Nullable)convolutionGradientStates destinationStates:(MPSCNNConvolutionTransposeGradientStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:convolutionGradientStates:destinationStates:destinationStateIsTemporary:)")));
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNConvolutionTransposeGradient : MPSCNNGradientKernel
@property (readonly, nonatomic) NSUInteger sourceGradientFeatureChannels;
@property (readonly, nonatomic) NSUInteger sourceImageFeatureChannels;
@property (readonly, nonatomic) NSUInteger groups;
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNConvolutionDataSource> dataSource;
@property (readwrite, nonatomic) MPSCNNConvolutionGradientOption gradientOption;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)reloadWeightsAndBiasesFromDataSource;
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNBinaryConvolution : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger inputFeatureChannels;
@property (readonly, nonatomic) NSUInteger outputFeatureChannels;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNBinaryFullyConnected : MPSCNNBinaryConvolution
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNGramMatrixCalculation : MPSCNNKernel
@property (readwrite, nonatomic) float alpha;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device alpha:(float)alpha __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNGramMatrixCalculationGradient : MPSCNNGradientKernel
@property (readwrite, nonatomic) float alpha;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device alpha:(float)alpha __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
@end

#ifdef __cplusplus
}
#endif
