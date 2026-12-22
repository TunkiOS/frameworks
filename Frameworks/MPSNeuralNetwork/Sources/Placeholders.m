// Placeholder bodies for what MPSNeuralNetwork declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSNeuralNetwork/MPSNeuralNetwork.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MPSCore\"");
__asm__(".linker_option \"-framework\", \"MPSMatrix\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSNeuralNetwork: %s is not implemented\n", name);
    abort();
}


@implementation MPSCNNAdd
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNAddGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter { Stop(__func__); }
@end

@implementation MPSCNNArithmetic
- (float)primaryScale { Stop(__func__); }
- (void)setPrimaryScale:(float)value { Stop(__func__); }
- (float)secondaryScale { Stop(__func__); }
- (void)setSecondaryScale:(float)value { Stop(__func__); }
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
- (NSUInteger)primaryStrideInFeatureChannels { Stop(__func__); }
- (void)setPrimaryStrideInFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInFeatureChannels { Stop(__func__); }
- (void)setSecondaryStrideInFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (float)minimumValue { Stop(__func__); }
- (void)setMinimumValue:(float)value { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (void)setMaximumValue:(float)value { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationState:(MPSCNNArithmeticGradientState * _Nonnull)destinationState destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationStates:(MPSCNNArithmeticGradientStateBatch * _Nonnull)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
@end

@implementation MPSCNNArithmeticGradient
- (float)primaryScale { Stop(__func__); }
- (void)setPrimaryScale:(float)value { Stop(__func__); }
- (float)secondaryScale { Stop(__func__); }
- (void)setSecondaryScale:(float)value { Stop(__func__); }
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInFeatureChannels { Stop(__func__); }
- (void)setSecondaryStrideInFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (float)minimumValue { Stop(__func__); }
- (void)setMinimumValue:(float)value { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (void)setMaximumValue:(float)value { Stop(__func__); }
- (BOOL)isSecondarySourceFilter { Stop(__func__); }
@end

@implementation MPSCNNArithmeticGradientState
@end

@implementation MPSCNNBatchNormalization
- (NSUInteger)numberOfFeatureChannels { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (id<MPSCNNBatchNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource fusedNeuronDescriptor:(MPSNNNeuronDescriptor * _Nullable)fusedNeuronDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
- (MPSCNNBatchNormalizationState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNBatchNormalizationState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)reloadDataSource:(id<MPSCNNBatchNormalizationDataSource> _Nonnull)dataSource { Stop(__func__); }
- (void)reloadGammaAndBetaFromDataSource { Stop(__func__); }
- (void)reloadMeanAndVarianceFromDataSource { Stop(__func__); }
- (void)reloadGammaAndBetaWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gammaAndBetaState:(MPSCNNNormalizationGammaAndBetaState * _Nonnull)gammaAndBetaState { Stop(__func__); }
- (void)reloadMeanAndVarianceWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer meanAndVarianceState:(MPSCNNNormalizationMeanAndVarianceState * _Nonnull)meanAndVarianceState { Stop(__func__); }
@end

@implementation MPSCNNBatchNormalizationGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device fusedNeuronDescriptor:(MPSNNNeuronDescriptor * _Nullable)fusedNeuronDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationGradient:(MPSImage * _Nonnull)destinationGradient { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState { Stop(__func__); }
@end

@implementation MPSCNNBatchNormalizationGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
@end

@implementation MPSCNNBatchNormalizationNode
- (MPSCNNBatchNormalizationFlags)flags { Stop(__func__); }
- (void)setFlags:(MPSCNNBatchNormalizationFlags)value { Stop(__func__); }
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource { Stop(__func__); }
@end

@implementation MPSCNNBatchNormalizationState
- (MPSCNNBatchNormalization *)batchNormalization { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (nullable id<MTLBuffer>)gamma { Stop(__func__); }
- (nullable id<MTLBuffer>)beta { Stop(__func__); }
- (nullable id<MTLBuffer>)mean { Stop(__func__); }
- (nullable id<MTLBuffer>)variance { Stop(__func__); }
- (nullable id<MTLBuffer>)gradientForGamma { Stop(__func__); }
- (nullable id<MTLBuffer>)gradientForBeta { Stop(__func__); }
@end

@implementation MPSCNNBatchNormalizationStatistics
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState { Stop(__func__); }
@end

@implementation MPSCNNBatchNormalizationStatisticsGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device fusedNeuronDescriptor:(MPSNNNeuronDescriptor * _Nullable)fusedNeuronDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState { Stop(__func__); }
@end

@implementation MPSCNNBinaryConvolution
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNBinaryConvolutionNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (MPSCNNConvolutionGradientStateNode *)convolutionGradientState { Stop(__func__); }
@end

@implementation MPSCNNBinaryFullyConnected
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionData:(nonnull id<MPSCNNConvolutionDataSource>)convolutionData outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNBinaryFullyConnectedNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags { Stop(__func__); }
@end

@implementation MPSCNNBinaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSOffset)primaryOffset { Stop(__func__); }
- (void)setPrimaryOffset:(MPSOffset)value { Stop(__func__); }
- (MPSOffset)secondaryOffset { Stop(__func__); }
- (void)setSecondaryOffset:(MPSOffset)value { Stop(__func__); }
- (MTLRegion)clipRect { Stop(__func__); }
- (void)setClipRect:(MTLRegion)value { Stop(__func__); }
- (NSUInteger)destinationFeatureChannelOffset { Stop(__func__); }
- (void)setDestinationFeatureChannelOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)primarySourceFeatureChannelOffset { Stop(__func__); }
- (void)setPrimarySourceFeatureChannelOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondarySourceFeatureChannelOffset { Stop(__func__); }
- (void)setSecondarySourceFeatureChannelOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)primarySourceFeatureChannelMaxCount { Stop(__func__); }
- (void)setPrimarySourceFeatureChannelMaxCount:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondarySourceFeatureChannelMaxCount { Stop(__func__); }
- (void)setSecondarySourceFeatureChannelMaxCount:(NSUInteger)value { Stop(__func__); }
- (MPSImageEdgeMode)primaryEdgeMode { Stop(__func__); }
- (void)setPrimaryEdgeMode:(MPSImageEdgeMode)value { Stop(__func__); }
- (MPSImageEdgeMode)secondaryEdgeMode { Stop(__func__); }
- (void)setSecondaryEdgeMode:(MPSImageEdgeMode)value { Stop(__func__); }
- (NSUInteger)primaryKernelWidth { Stop(__func__); }
- (NSUInteger)primaryKernelHeight { Stop(__func__); }
- (NSUInteger)secondaryKernelWidth { Stop(__func__); }
- (NSUInteger)secondaryKernelHeight { Stop(__func__); }
- (NSUInteger)primaryStrideInPixelsX { Stop(__func__); }
- (void)setPrimaryStrideInPixelsX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)primaryStrideInPixelsY { Stop(__func__); }
- (void)setPrimaryStrideInPixelsY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInPixelsX { Stop(__func__); }
- (void)setSecondaryStrideInPixelsX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInPixelsY { Stop(__func__); }
- (void)setSecondaryStrideInPixelsY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)primaryDilationRateX { Stop(__func__); }
- (NSUInteger)primaryDilationRateY { Stop(__func__); }
- (NSUInteger)secondaryDilationRateX { Stop(__func__); }
- (NSUInteger)secondaryDilationRateY { Stop(__func__); }
- (BOOL)isBackwards { Stop(__func__); }
- (BOOL)isStateModified { Stop(__func__); }
- (id<MPSNNPadding>)padding { Stop(__func__); }
- (void)setPadding:(id<MPSNNPadding>)value { Stop(__func__); }
- (id<MPSImageAllocator>)destinationImageAllocator { Stop(__func__); }
- (void)setDestinationImageAllocator:(id<MPSImageAllocator>)value { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImage secondaryImages:(MPSImageBatch * _Nonnull)secondaryImage { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (MPSState * _Nullable)resultStateForPrimaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSStateBatch * _Nullable)resultStateBatchForPrimaryImage:(MPSImageBatch * _Nonnull)primaryImage secondaryImage:(MPSImageBatch * _Nonnull)secondaryImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImageBatch * _Nonnull)primaryImage secondaryImage:(MPSImageBatch * _Nonnull)secondaryImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (BOOL)isResultStateReusedAcrossBatch { Stop(__func__); }
- (BOOL)appendBatchBarrier { Stop(__func__); }
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates { Stop(__func__); }
- (NSUInteger)encodingStorageSizeForPrimaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nullable)destinationImage { Stop(__func__); }
- (NSUInteger)batchEncodingStorageSizeForPrimaryImage:(MPSImageBatch * _Nonnull)primaryImage secondaryImage:(MPSImageBatch * _Nonnull)secondaryImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nullable)destinationImage { Stop(__func__); }
@end

@implementation MPSCNNConvolution
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)dataSource { Stop(__func__); }
- (NSUInteger)subPixelScaleFactor { Stop(__func__); }
- (const MPSCNNNeuron *)neuron { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (MPSNNNeuronDescriptor *)fusedNeuronDescriptor { Stop(__func__); }
- (NSUInteger)channelMultiplier { Stop(__func__); }
- (MPSNNConvolutionAccumulatorPrecisionOption)accumulatorPrecisionOption { Stop(__func__); }
- (void)setAccumulatorPrecisionOption:(MPSNNConvolutionAccumulatorPrecisionOption)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device convolutionDescriptor:(const MPSCNNConvolutionDescriptor * _Nonnull)convolutionDescriptor kernelWeights:(const float * _Nonnull)kernelWeights biasTerms:(const float * _Nullable)biasTerms flags:(MPSCNNConvolutionFlags)flags { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSCNNConvolutionGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionGradientStateBatch * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionGradientStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (void)reloadWeightsAndBiasesFromDataSource { Stop(__func__); }
- (void)reloadWeightsAndBiasesWithDataSource:(id<MPSCNNConvolutionDataSource> _Nonnull)dataSource { Stop(__func__); }
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state { Stop(__func__); }
- (MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)exportWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer resultStateCanBeTemporary:(BOOL)resultStateCanBeTemporary { Stop(__func__); }
@end

@implementation MPSCNNConvolutionDescriptor
- (NSUInteger)kernelWidth { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (void)setInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (void)setOutputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInPixelsX { Stop(__func__); }
- (void)setStrideInPixelsX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInPixelsY { Stop(__func__); }
- (void)setStrideInPixelsY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (void)setGroups:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateX { Stop(__func__); }
- (void)setDilationRateX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateY { Stop(__func__); }
- (void)setDilationRateY:(NSUInteger)value { Stop(__func__); }
- (MPSNNNeuronDescriptor *)fusedNeuronDescriptor { Stop(__func__); }
- (void)setFusedNeuronDescriptor:(MPSNNNeuronDescriptor *)value { Stop(__func__); }
- (const MPSCNNNeuron *)neuron { Stop(__func__); }
- (void)setNeuron:(const MPSCNNNeuron *)value { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder * _Nonnull)aCoder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder { Stop(__func__); }
+ (nonnull instancetype)cnnConvolutionDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels neuronFilter:(const MPSCNNNeuron * _Nullable)neuronFilter { Stop(__func__); }
+ (nonnull instancetype)cnnConvolutionDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels { Stop(__func__); }
- (void)setBatchNormalizationParametersForInferenceWithMean:(const float * _Nullable)mean variance:(const float * _Nullable)variance gamma:(const float * _Nullable)gamma beta:(const float * _Nullable)beta epsilon:(const float)epsilon { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (void)setNeuronToPReLUWithParametersA:(NSData * _Nonnull)A { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSCNNConvolutionGradient
- (NSUInteger)sourceGradientFeatureChannels { Stop(__func__); }
- (NSUInteger)sourceImageFeatureChannels { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (NSUInteger)channelMultiplier { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)dataSource { Stop(__func__); }
- (MPSCNNConvolutionGradientOption)gradientOption { Stop(__func__); }
- (void)setGradientOption:(MPSCNNConvolutionGradientOption)value { Stop(__func__); }
- (BOOL)serializeWeightsAndBiases { Stop(__func__); }
- (void)setSerializeWeightsAndBiases:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)reloadWeightsAndBiasesFromDataSource { Stop(__func__); }
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state { Stop(__func__); }
@end

@implementation MPSCNNConvolutionGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
@end

@implementation MPSCNNConvolutionGradientState
- (id<MTLBuffer>)gradientForWeights { Stop(__func__); }
- (id<MTLBuffer>)gradientForBiases { Stop(__func__); }
- (MPSCNNConvolution *)convolution { Stop(__func__); }
- (MPSCNNConvolutionWeightsLayout)gradientForWeightsLayout { Stop(__func__); }
- (NSUInteger)sourceWidth { Stop(__func__); }
- (NSUInteger)sourceHeight { Stop(__func__); }
@end

@implementation MPSCNNConvolutionGradientStateNode
@end

@implementation MPSCNNConvolutionNode
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
- (MPSNNConvolutionAccumulatorPrecisionOption)accumulatorPrecision { Stop(__func__); }
- (void)setAccumulatorPrecision:(MPSNNConvolutionAccumulatorPrecisionOption)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (MPSCNNConvolutionGradientStateNode *)convolutionGradientState { Stop(__func__); }
@end

@implementation MPSCNNConvolutionTranspose
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (NSInteger)kernelOffsetX { Stop(__func__); }
- (void)setKernelOffsetX:(NSInteger)value { Stop(__func__); }
- (NSInteger)kernelOffsetY { Stop(__func__); }
- (void)setKernelOffsetY:(NSInteger)value { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (MPSNNConvolutionAccumulatorPrecisionOption)accumulatorPrecisionOption { Stop(__func__); }
- (void)setAccumulatorPrecisionOption:(MPSNNConvolutionAccumulatorPrecisionOption)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientState * _Nullable)convolutionGradientState { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage convolutionGradientStates:(MPSCNNConvolutionGradientStateBatch * _Nullable)convolutionGradientState { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientState * _Nullable)convolutionGradientState destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage convolutionGradientStates:(MPSCNNConvolutionGradientStateBatch * _Nullable)convolutionGradientState destinationImages:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionTransposeGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionTransposeGradientStateBatch * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionTransposeGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNConvolutionTransposeGradientStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSCNNConvolutionGradientStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (void)reloadWeightsAndBiasesFromDataSource { Stop(__func__); }
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state { Stop(__func__); }
- (MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)exportWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer resultStateCanBeTemporary:(BOOL)resultStateCanBeTemporary { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientState * _Nullable)convolutionGradientState destinationState:(MPSCNNConvolutionTransposeGradientState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages convolutionGradientStates:(MPSCNNConvolutionGradientStateBatch * _Nullable)convolutionGradientStates destinationStates:(MPSCNNConvolutionTransposeGradientStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
@end

@implementation MPSCNNConvolutionTransposeGradient
- (NSUInteger)sourceGradientFeatureChannels { Stop(__func__); }
- (NSUInteger)sourceImageFeatureChannels { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)dataSource { Stop(__func__); }
- (MPSCNNConvolutionGradientOption)gradientOption { Stop(__func__); }
- (void)setGradientOption:(MPSCNNConvolutionGradientOption)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)reloadWeightsAndBiasesFromDataSource { Stop(__func__); }
- (void)reloadWeightsAndBiasesWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer state:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)state { Stop(__func__); }
@end

@implementation MPSCNNConvolutionTransposeGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionTransposeGradientState:(MPSCNNConvolutionTransposeGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionTransposeGradientState:(MPSCNNConvolutionTransposeGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
@end

@implementation MPSCNNConvolutionTransposeGradientState
- (MPSCNNConvolutionTranspose *)convolutionTranspose { Stop(__func__); }
@end

@implementation MPSCNNConvolutionTransposeGradientStateNode
@end

@implementation MPSCNNConvolutionTransposeNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nullable)convolutionGradientState weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nullable)convolutionGradientState weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (MPSCNNConvolutionGradientStateNode *)convolutionGradientState { Stop(__func__); }
@end

@implementation MPSCNNConvolutionWeightsAndBiasesState
- (id<MTLBuffer>)weights { Stop(__func__); }
- (id<MTLBuffer>)biases { Stop(__func__); }
- (NSUInteger)weightsOffset { Stop(__func__); }
- (NSUInteger)biasesOffset { Stop(__func__); }
- (nonnull instancetype)initWithWeights:(id<MTLBuffer> _Nonnull)weights biases:(id<MTLBuffer> _Nullable)biases { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device cnnConvolutionDescriptor:(MPSCNNConvolutionDescriptor * _Nonnull)descriptor { Stop(__func__); }
+ (nonnull instancetype)temporaryCNNConvolutionWeightsAndBiasesStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer cnnConvolutionDescriptor:(MPSCNNConvolutionDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithWeights:(id<MTLBuffer> _Nonnull)weights weightsOffset:(NSUInteger)weightsOffset biases:(id<MTLBuffer> _Nullable)biases biasesOffset:(NSUInteger)biasesOffset cnnConvolutionDescriptor:(MPSCNNConvolutionDescriptor * _Nonnull)descriptor { Stop(__func__); }
@end

@implementation MPSCNNCrossChannelNormalization
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNCrossChannelNormalizationGradient
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNCrossChannelNormalizationGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (NSUInteger)kernelSize { Stop(__func__); }
@end

@implementation MPSCNNCrossChannelNormalizationNode
- (NSUInteger)kernelSizeInFeatureChannels { Stop(__func__); }
- (void)setKernelSizeInFeatureChannels:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNDepthWiseConvolutionDescriptor
- (NSUInteger)channelMultiplier { Stop(__func__); }
@end

@implementation MPSCNNDilatedPoolingMax
- (NSUInteger)dilationRateX { Stop(__func__); }
- (NSUInteger)dilationRateY { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNDilatedPoolingMaxGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNDilatedPoolingMaxGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY { Stop(__func__); }
- (NSUInteger)dilationRateX { Stop(__func__); }
- (NSUInteger)dilationRateY { Stop(__func__); }
@end

@implementation MPSCNNDilatedPoolingMaxNode
- (NSUInteger)dilationRateX { Stop(__func__); }
- (NSUInteger)dilationRateY { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride dilationRate:(NSUInteger)dilationRate { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride dilationRate:(NSUInteger)dilationRate { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size { Stop(__func__); }
@end

@implementation MPSCNNDivide
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNDropout
- (float)keepProbability { Stop(__func__); }
- (NSUInteger)seed { Stop(__func__); }
- (MTLSize)maskStrideInPixels { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels { Stop(__func__); }
- (MPSCNNDropoutGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNDropoutGradientState * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNDropoutGradientState * _Nullable)temporaryResultStateForCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNDropoutGradientStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
@end

@implementation MPSCNNDropoutGradient
- (float)keepProbability { Stop(__func__); }
- (NSUInteger)seed { Stop(__func__); }
- (MTLSize)maskStrideInPixels { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels { Stop(__func__); }
@end

@implementation MPSCNNDropoutGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels { Stop(__func__); }
- (float)keepProbability { Stop(__func__); }
- (NSUInteger)seed { Stop(__func__); }
- (MTLSize)maskStrideInPixels { Stop(__func__); }
@end

@implementation MPSCNNDropoutGradientState
- (nonnull NSData *)maskData { Stop(__func__); }
@end

@implementation MPSCNNDropoutNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels { Stop(__func__); }
- (float)keepProbability { Stop(__func__); }
- (NSUInteger)seed { Stop(__func__); }
- (MTLSize)maskStrideInPixels { Stop(__func__); }
@end

@implementation MPSCNNFullyConnected
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNFullyConnectedGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNFullyConnectedGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
@end

@implementation MPSCNNFullyConnectedNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights { Stop(__func__); }
@end

@implementation MPSCNNGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (NSInteger)kernelOffsetX { Stop(__func__); }
- (void)setKernelOffsetX:(NSInteger)value { Stop(__func__); }
- (NSInteger)kernelOffsetY { Stop(__func__); }
- (void)setKernelOffsetY:(NSInteger)value { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage gradientState:(MPSState * _Nonnull)gradientState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage gradientState:(MPSState * _Nonnull)gradientState destinationGradient:(MPSImage * _Nonnull)destinationGradient { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages gradientStates:(MPSStateBatch * _Nonnull)gradientStates { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages gradientStates:(MPSStateBatch * _Nonnull)gradientStates destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients { Stop(__func__); }
@end

@implementation MPSCNNGroupNormalization
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (id<MPSCNNGroupNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNGroupNormalizationDataSource>)dataSource { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)reloadGammaAndBetaFromDataSource { Stop(__func__); }
- (void)reloadGammaAndBetaWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gammaAndBetaState:(MPSCNNNormalizationGammaAndBetaState * _Nonnull)gammaAndBetaState { Stop(__func__); }
- (MPSCNNGroupNormalizationGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNGroupNormalizationGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
@end

@implementation MPSCNNGroupNormalizationGradient
@end

@implementation MPSCNNGroupNormalizationGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
@end

@implementation MPSCNNGroupNormalizationGradientState
- (MPSCNNGroupNormalization *)groupNormalization { Stop(__func__); }
- (id<MTLBuffer>)gamma { Stop(__func__); }
- (id<MTLBuffer>)beta { Stop(__func__); }
- (id<MTLBuffer>)gradientForGamma { Stop(__func__); }
- (id<MTLBuffer>)gradientForBeta { Stop(__func__); }
@end

@implementation MPSCNNGroupNormalizationNode
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNGroupNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNGroupNormalizationDataSource>)dataSource { Stop(__func__); }
@end

@implementation MPSCNNInstanceNormalization
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (id<MPSCNNInstanceNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNInstanceNormalizationDataSource>)dataSource { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)reloadDataSource:(id<MPSCNNInstanceNormalizationDataSource> _Nonnull)dataSource { Stop(__func__); }
- (void)reloadGammaAndBetaFromDataSource { Stop(__func__); }
- (void)reloadGammaAndBetaWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gammaAndBetaState:(MPSCNNNormalizationGammaAndBetaState * _Nonnull)gammaAndBetaState { Stop(__func__); }
- (MPSCNNInstanceNormalizationGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSCNNInstanceNormalizationGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
@end

@implementation MPSCNNInstanceNormalizationGradient
@end

@implementation MPSCNNInstanceNormalizationGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
@end

@implementation MPSCNNInstanceNormalizationGradientState
- (MPSCNNInstanceNormalization *)instanceNormalization { Stop(__func__); }
- (id<MTLBuffer>)gamma { Stop(__func__); }
- (id<MTLBuffer>)beta { Stop(__func__); }
- (id<MTLBuffer>)gradientForGamma { Stop(__func__); }
- (id<MTLBuffer>)gradientForBeta { Stop(__func__); }
@end

@implementation MPSCNNInstanceNormalizationNode
- (MPSNNTrainingStyle)trainingStyle { Stop(__func__); }
- (void)setTrainingStyle:(MPSNNTrainingStyle)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNInstanceNormalizationDataSource>)dataSource { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNInstanceNormalizationDataSource>)dataSource { Stop(__func__); }
@end

@implementation MPSCNNKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSOffset)offset { Stop(__func__); }
- (void)setOffset:(MPSOffset)value { Stop(__func__); }
- (MTLRegion)clipRect { Stop(__func__); }
- (void)setClipRect:(MTLRegion)value { Stop(__func__); }
- (NSUInteger)destinationFeatureChannelOffset { Stop(__func__); }
- (void)setDestinationFeatureChannelOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceFeatureChannelOffset { Stop(__func__); }
- (void)setSourceFeatureChannelOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceFeatureChannelMaxCount { Stop(__func__); }
- (void)setSourceFeatureChannelMaxCount:(NSUInteger)value { Stop(__func__); }
- (MPSImageEdgeMode)edgeMode { Stop(__func__); }
- (void)setEdgeMode:(MPSImageEdgeMode)value { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)strideInPixelsX { Stop(__func__); }
- (NSUInteger)strideInPixelsY { Stop(__func__); }
- (NSUInteger)dilationRateX { Stop(__func__); }
- (NSUInteger)dilationRateY { Stop(__func__); }
- (BOOL)isBackwards { Stop(__func__); }
- (BOOL)isStateModified { Stop(__func__); }
- (id<MPSNNPadding>)padding { Stop(__func__); }
- (void)setPadding:(id<MPSNNPadding>)value { Stop(__func__); }
- (id<MPSImageAllocator>)destinationImageAllocator { Stop(__func__); }
- (void)setDestinationImageAllocator:(id<MPSImageAllocator>)value { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nonnull)destinationState destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (MPSState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSStateBatch * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (BOOL)isResultStateReusedAcrossBatch { Stop(__func__); }
- (BOOL)appendBatchBarrier { Stop(__func__); }
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates { Stop(__func__); }
- (NSUInteger)encodingStorageSizeForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nullable)destinationImage { Stop(__func__); }
- (NSUInteger)batchEncodingStorageSizeForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nullable)destinationImage { Stop(__func__); }
@end

@implementation MPSCNNLocalContrastNormalization
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (float)p0 { Stop(__func__); }
- (void)setP0:(float)value { Stop(__func__); }
- (float)pm { Stop(__func__); }
- (void)setPm:(float)value { Stop(__func__); }
- (float)ps { Stop(__func__); }
- (void)setPs:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNLocalContrastNormalizationGradient
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (float)p0 { Stop(__func__); }
- (void)setP0:(float)value { Stop(__func__); }
- (float)pm { Stop(__func__); }
- (void)setPm:(float)value { Stop(__func__); }
- (float)ps { Stop(__func__); }
- (void)setPs:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNLocalContrastNormalizationGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (float)p0 { Stop(__func__); }
- (void)setP0:(float)value { Stop(__func__); }
- (float)pm { Stop(__func__); }
- (void)setPm:(float)value { Stop(__func__); }
- (float)ps { Stop(__func__); }
- (void)setPs:(float)value { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
@end

@implementation MPSCNNLocalContrastNormalizationNode
- (float)pm { Stop(__func__); }
- (void)setPm:(float)value { Stop(__func__); }
- (float)ps { Stop(__func__); }
- (void)setPs:(float)value { Stop(__func__); }
- (float)p0 { Stop(__func__); }
- (void)setP0:(float)value { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNLogSoftMax
@end

@implementation MPSCNNLogSoftMaxGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNLogSoftMaxGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
@end

@implementation MPSCNNLogSoftMaxNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNLoss
- (MPSCNNLossType)lossType { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (NSUInteger)numberOfClasses { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)lossDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels destinationImages:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels { Stop(__func__); }
@end

@implementation MPSCNNLossDataDescriptor
- (MPSDataLayout)layout { Stop(__func__); }
- (MTLSize)size { Stop(__func__); }
- (NSUInteger)bytesPerRow { Stop(__func__); }
- (void)setBytesPerRow:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)bytesPerImage { Stop(__func__); }
- (void)setBytesPerImage:(NSUInteger)value { Stop(__func__); }
+ (nullable MPSCNNLossDataDescriptor *)cnnLossDataDescriptorWithData:(NSData * _Nonnull)data layout:(MPSDataLayout)layout size:(MTLSize)size { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSCNNLossDescriptor
- (MPSCNNLossType)lossType { Stop(__func__); }
- (void)setLossType:(MPSCNNLossType)value { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (void)setReductionType:(MPSCNNReductionType)value { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (void)setReduceAcrossBatch:(BOOL)value { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (void)setWeight:(float)value { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (void)setLabelSmoothing:(float)value { Stop(__func__); }
- (NSUInteger)numberOfClasses { Stop(__func__); }
- (void)setNumberOfClasses:(NSUInteger)value { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
+ (nonnull MPSCNNLossDescriptor *)cnnLossDescriptorWithType:(MPSCNNLossType)lossType reductionType:(MPSCNNReductionType)reductionType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSCNNLossLabels
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device labelsDescriptor:(MPSCNNLossDataDescriptor * _Nonnull)labelsDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossImageSize:(MTLSize)lossImageSize labelsDescriptor:(MPSCNNLossDataDescriptor * _Nonnull)labelsDescriptor weightsDescriptor:(MPSCNNLossDataDescriptor * _Nullable)weightsDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossImageSize:(MTLSize)lossImageSize labelsImage:(MPSImage * _Nonnull)labelsImage weightsImage:(MPSImage * _Nullable)weightsImage { Stop(__func__); }
- (nonnull MPSImage *)lossImage { Stop(__func__); }
- (nonnull MPSImage *)labelsImage { Stop(__func__); }
- (nonnull MPSImage *)weightsImage { Stop(__func__); }
@end

@implementation MPSCNNLossNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (MPSNNLabelsNode *)inputLabels { Stop(__func__); }
@end

@implementation MPSCNNMultiaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)sourceCount { Stop(__func__); }
- (NSUInteger)sourceCount { Stop(__func__); }
- (MTLRegion)clipRect { Stop(__func__); }
- (void)setClipRect:(MTLRegion)value { Stop(__func__); }
- (NSUInteger)destinationFeatureChannelOffset { Stop(__func__); }
- (void)setDestinationFeatureChannelOffset:(NSUInteger)value { Stop(__func__); }
- (BOOL)isBackwards { Stop(__func__); }
- (BOOL)isStateModified { Stop(__func__); }
- (id<MPSNNPadding>)padding { Stop(__func__); }
- (void)setPadding:(id<MPSNNPadding>)value { Stop(__func__); }
- (id<MPSImageAllocator>)destinationImageAllocator { Stop(__func__); }
- (void)setDestinationImageAllocator:(id<MPSImageAllocator>)value { Stop(__func__); }
- (MPSOffset)offsetAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setOffset:(MPSOffset)offset atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)sourceFeatureChannelOffsetAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setSourceFeatureChannelOffset:(NSUInteger)offset atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)sourceFeatureChannelMaxCountAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setSourceFeatureChannelMaxCount:(NSUInteger)count atIndex:(NSUInteger)index { Stop(__func__); }
- (MPSImageEdgeMode)edgeModeAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setEdgeMode:(MPSImageEdgeMode)edgeMode atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)kernelWidthAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)width atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)kernelHeightAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)height atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)strideInPixelsXatIndex:(NSUInteger)index { Stop(__func__); }
- (void)setStrideInPixelsX:(NSUInteger)stride atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)strideInPixelsYatIndex:(NSUInteger)index { Stop(__func__); }
- (void)setStrideInPixelsY:(NSUInteger)stride atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)dilationRateXatIndex:(NSUInteger)index { Stop(__func__); }
- (void)setDilationRateX:(NSUInteger)dilationRate atIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)dilationRateYatIndex:(NSUInteger)index { Stop(__func__); }
- (void)setDilationRateY:(NSUInteger)dilationRate atIndex:(NSUInteger)index { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImageBatches { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImageBatches destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
- (BOOL)isResultStateReusedAcrossBatch { Stop(__func__); }
- (BOOL)appendBatchBarrier { Stop(__func__); }
- (MPSState * _Nullable)resultStateForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSStateBatch * _Nullable)resultStateBatchForSourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates { Stop(__func__); }
@end

@implementation MPSCNNMultiply
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNMultiplyGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter { Stop(__func__); }
@end

@implementation MPSCNNNeuron
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)a { Stop(__func__); }
- (float)b { Stop(__func__); }
- (float)c { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device neuronDescriptor:(MPSNNNeuronDescriptor * _Nonnull)neuronDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNNeuronAbsolute
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNNeuronAbsoluteNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronELU
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a { Stop(__func__); }
@end

@implementation MPSCNNNeuronELUNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a { Stop(__func__); }
@end

@implementation MPSCNNNeuronExponential
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b c:(float)c { Stop(__func__); }
@end

@implementation MPSCNNNeuronExponentialNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronGeLUNode
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronGradient
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)a { Stop(__func__); }
- (float)b { Stop(__func__); }
- (float)c { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device neuronDescriptor:(MPSNNNeuronDescriptor * _Nonnull)neuronDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNNeuronGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState descriptor:(MPSNNNeuronDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState descriptor:(MPSNNNeuronDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (MPSNNNeuronDescriptor *)descriptor { Stop(__func__); }
@end

@implementation MPSCNNNeuronHardSigmoid
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b { Stop(__func__); }
@end

@implementation MPSCNNNeuronHardSigmoidNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronLinear
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b { Stop(__func__); }
@end

@implementation MPSCNNNeuronLinearNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronLogarithm
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b c:(float)c { Stop(__func__); }
@end

@implementation MPSCNNNeuronLogarithmNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode descriptor:(MPSNNNeuronDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (float)a { Stop(__func__); }
- (float)b { Stop(__func__); }
- (float)c { Stop(__func__); }
@end

@implementation MPSCNNNeuronPReLU
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(const float * _Nonnull)a count:(NSUInteger)count { Stop(__func__); }
@end

@implementation MPSCNNNeuronPReLUNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode aData:(NSData * _Nonnull)aData { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode aData:(NSData * _Nonnull)aData { Stop(__func__); }
@end

@implementation MPSCNNNeuronPower
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b c:(float)c { Stop(__func__); }
@end

@implementation MPSCNNNeuronPowerNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronReLU
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a { Stop(__func__); }
@end

@implementation MPSCNNNeuronReLUN
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b { Stop(__func__); }
@end

@implementation MPSCNNNeuronReLUNNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronReLUNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a { Stop(__func__); }
@end

@implementation MPSCNNNeuronSigmoid
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNNeuronSigmoidNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronSoftPlus
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b { Stop(__func__); }
@end

@implementation MPSCNNNeuronSoftPlusNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronSoftSign
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNNeuronSoftSignNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNeuronTanH
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b { Stop(__func__); }
@end

@implementation MPSCNNNeuronTanHNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNNormalizationGammaAndBetaState
- (id<MTLBuffer>)gamma { Stop(__func__); }
- (id<MTLBuffer>)beta { Stop(__func__); }
- (nonnull instancetype)initWithGamma:(id<MTLBuffer> _Nonnull)gamma beta:(id<MTLBuffer> _Nonnull)beta { Stop(__func__); }
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer numberOfFeatureChannels:(NSUInteger)numberOfFeatureChannels { Stop(__func__); }
@end

@implementation MPSCNNNormalizationMeanAndVarianceState
- (id<MTLBuffer>)mean { Stop(__func__); }
- (id<MTLBuffer>)variance { Stop(__func__); }
- (nonnull instancetype)initWithMean:(id<MTLBuffer> _Nonnull)mean variance:(id<MTLBuffer> _Nonnull)variance { Stop(__func__); }
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer numberOfFeatureChannels:(NSUInteger)numberOfFeatureChannels { Stop(__func__); }
@end

@implementation MPSCNNNormalizationNode
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNPooling
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingAverage
- (NSUInteger)zeroPadSizeX { Stop(__func__); }
- (void)setZeroPadSizeX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)zeroPadSizeY { Stop(__func__); }
- (void)setZeroPadSizeY:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingAverageGradient
- (NSUInteger)zeroPadSizeX { Stop(__func__); }
- (void)setZeroPadSizeX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)zeroPadSizeY { Stop(__func__); }
- (void)setZeroPadSizeY:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingAverageGradientNode
@end

@implementation MPSCNNPoolingAverageNode
@end

@implementation MPSCNNPoolingGradient
- (MTLSize)sourceSize { Stop(__func__); }
- (void)setSourceSize:(MTLSize)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY paddingPolicy:(nullable id<MPSNNPadding>)paddingPolicy { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY paddingPolicy:(nullable id<MPSNNPadding>)paddingPolicy { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)strideInPixelsX { Stop(__func__); }
- (NSUInteger)strideInPixelsY { Stop(__func__); }
@end

@implementation MPSCNNPoolingL2Norm
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingL2NormGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingL2NormGradientNode
@end

@implementation MPSCNNPoolingL2NormNode
@end

@implementation MPSCNNPoolingMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingMaxGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNPoolingMaxGradientNode
@end

@implementation MPSCNNPoolingMaxNode
@end

@implementation MPSCNNPoolingNode
- (NSUInteger)kernelWidth { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)strideInPixelsX { Stop(__func__); }
- (NSUInteger)strideInPixelsY { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size { Stop(__func__); }
@end

@implementation MPSCNNSoftMax
@end

@implementation MPSCNNSoftMaxGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNSoftMaxGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
@end

@implementation MPSCNNSoftMaxNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNSpatialNormalization
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNSpatialNormalizationGradient
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNSpatialNormalizationGradientNode
- (NSUInteger)kernelWidth { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (float)beta { Stop(__func__); }
- (void)setBeta:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
@end

@implementation MPSCNNSpatialNormalizationNode
- (NSUInteger)kernelWidth { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSCNNSubPixelConvolutionDescriptor
- (NSUInteger)subPixelScaleFactor { Stop(__func__); }
- (void)setSubPixelScaleFactor:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSCNNSubtract
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSCNNSubtractGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter { Stop(__func__); }
@end

@implementation MPSCNNUpsampling
- (double)scaleFactorX { Stop(__func__); }
- (double)scaleFactorY { Stop(__func__); }
- (BOOL)alignCorners { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingBilinear
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY alignCorners:(BOOL)alignCorners { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingBilinearGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingBilinearGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY { Stop(__func__); }
- (double)scaleFactorX { Stop(__func__); }
- (double)scaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingBilinearNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY alignCorners:(BOOL)alignCorners { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY alignCorners:(BOOL)alignCorners { Stop(__func__); }
- (double)scaleFactorX { Stop(__func__); }
- (double)scaleFactorY { Stop(__func__); }
- (BOOL)alignCorners { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingGradient
- (double)scaleFactorX { Stop(__func__); }
- (double)scaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingNearest
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingNearestGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingNearestGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY { Stop(__func__); }
- (double)scaleFactorX { Stop(__func__); }
- (double)scaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNUpsamplingNearestNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY { Stop(__func__); }
- (double)scaleFactorX { Stop(__func__); }
- (double)scaleFactorY { Stop(__func__); }
@end

@implementation MPSCNNYOLOLoss
- (MPSCNNLoss *)lossXY { Stop(__func__); }
- (MPSCNNLoss *)lossWH { Stop(__func__); }
- (MPSCNNLoss *)lossConfidence { Stop(__func__); }
- (MPSCNNLoss *)lossClasses { Stop(__func__); }
- (float)scaleXY { Stop(__func__); }
- (float)scaleWH { Stop(__func__); }
- (float)scaleNoObject { Stop(__func__); }
- (float)scaleObject { Stop(__func__); }
- (float)scaleClass { Stop(__func__); }
- (float)minIOUForObjectPresence { Stop(__func__); }
- (float)maxIOUForObjectAbsence { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (NSUInteger)numberOfAnchorBoxes { Stop(__func__); }
- (NSData *)anchorBoxes { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNYOLOLossDescriptor * _Nonnull)lossDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels destinationImages:(MPSImageBatch * _Nonnull)destinationImage { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels { Stop(__func__); }
@end

@implementation MPSCNNYOLOLossDescriptor
- (MPSCNNLossDescriptor *)XYLossDescriptor { Stop(__func__); }
- (void)setXYLossDescriptor:(MPSCNNLossDescriptor *)value { Stop(__func__); }
- (MPSCNNLossDescriptor *)WHLossDescriptor { Stop(__func__); }
- (void)setWHLossDescriptor:(MPSCNNLossDescriptor *)value { Stop(__func__); }
- (MPSCNNLossDescriptor *)confidenceLossDescriptor { Stop(__func__); }
- (void)setConfidenceLossDescriptor:(MPSCNNLossDescriptor *)value { Stop(__func__); }
- (MPSCNNLossDescriptor *)classesLossDescriptor { Stop(__func__); }
- (void)setClassesLossDescriptor:(MPSCNNLossDescriptor *)value { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (void)setReductionType:(MPSCNNReductionType)value { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (void)setReduceAcrossBatch:(BOOL)value { Stop(__func__); }
- (BOOL)rescore { Stop(__func__); }
- (void)setRescore:(BOOL)value { Stop(__func__); }
- (float)scaleXY { Stop(__func__); }
- (void)setScaleXY:(float)value { Stop(__func__); }
- (float)scaleWH { Stop(__func__); }
- (void)setScaleWH:(float)value { Stop(__func__); }
- (float)scaleNoObject { Stop(__func__); }
- (void)setScaleNoObject:(float)value { Stop(__func__); }
- (float)scaleObject { Stop(__func__); }
- (void)setScaleObject:(float)value { Stop(__func__); }
- (float)scaleClass { Stop(__func__); }
- (void)setScaleClass:(float)value { Stop(__func__); }
- (float)minIOUForObjectPresence { Stop(__func__); }
- (void)setMinIOUForObjectPresence:(float)value { Stop(__func__); }
- (float)maxIOUForObjectAbsence { Stop(__func__); }
- (void)setMaxIOUForObjectAbsence:(float)value { Stop(__func__); }
- (NSUInteger)numberOfAnchorBoxes { Stop(__func__); }
- (void)setNumberOfAnchorBoxes:(NSUInteger)value { Stop(__func__); }
- (NSData *)anchorBoxes { Stop(__func__); }
- (void)setAnchorBoxes:(NSData *)value { Stop(__func__); }
+ (nonnull MPSCNNYOLOLossDescriptor *)cnnLossDescriptorWithXYLossType:(MPSCNNLossType)XYLossType WHLossType:(MPSCNNLossType)WHLossType confidenceLossType:(MPSCNNLossType)confidenceLossType classesLossType:(MPSCNNLossType)classesLossType reductionType:(MPSCNNReductionType)reductionType anchorBoxes:(NSData * _Nonnull)anchorBoxes numberOfAnchorBoxes:(NSUInteger)numberOfAnchorBoxes { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSCNNYOLOLossNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNYOLOLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNYOLOLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (MPSNNLabelsNode *)inputLabels { Stop(__func__); }
@end

@implementation MPSGRUDescriptor
- (id<MPSCNNConvolutionDataSource>)inputGateInputWeights { Stop(__func__); }
- (void)setInputGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)inputGateRecurrentWeights { Stop(__func__); }
- (void)setInputGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)recurrentGateInputWeights { Stop(__func__); }
- (void)setRecurrentGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)recurrentGateRecurrentWeights { Stop(__func__); }
- (void)setRecurrentGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)outputGateInputWeights { Stop(__func__); }
- (void)setOutputGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)outputGateRecurrentWeights { Stop(__func__); }
- (void)setOutputGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)outputGateInputGateWeights { Stop(__func__); }
- (void)setOutputGateInputGateWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (float)gatePnormValue { Stop(__func__); }
- (void)setGatePnormValue:(float)value { Stop(__func__); }
- (BOOL)flipOutputGates { Stop(__func__); }
- (void)setFlipOutputGates:(BOOL)value { Stop(__func__); }
+ (nonnull instancetype)createGRUDescriptorWithInputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels { Stop(__func__); }
@end

@implementation MPSLSTMDescriptor
- (BOOL)memoryWeightsAreDiagonal { Stop(__func__); }
- (void)setMemoryWeightsAreDiagonal:(BOOL)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)inputGateInputWeights { Stop(__func__); }
- (void)setInputGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)inputGateRecurrentWeights { Stop(__func__); }
- (void)setInputGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)inputGateMemoryWeights { Stop(__func__); }
- (void)setInputGateMemoryWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)forgetGateInputWeights { Stop(__func__); }
- (void)setForgetGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)forgetGateRecurrentWeights { Stop(__func__); }
- (void)setForgetGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)forgetGateMemoryWeights { Stop(__func__); }
- (void)setForgetGateMemoryWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)outputGateInputWeights { Stop(__func__); }
- (void)setOutputGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)outputGateRecurrentWeights { Stop(__func__); }
- (void)setOutputGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)outputGateMemoryWeights { Stop(__func__); }
- (void)setOutputGateMemoryWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)cellGateInputWeights { Stop(__func__); }
- (void)setCellGateInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)cellGateRecurrentWeights { Stop(__func__); }
- (void)setCellGateRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)cellGateMemoryWeights { Stop(__func__); }
- (void)setCellGateMemoryWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (MPSCNNNeuronType)cellToOutputNeuronType { Stop(__func__); }
- (void)setCellToOutputNeuronType:(MPSCNNNeuronType)value { Stop(__func__); }
- (float)cellToOutputNeuronParamA { Stop(__func__); }
- (void)setCellToOutputNeuronParamA:(float)value { Stop(__func__); }
- (float)cellToOutputNeuronParamB { Stop(__func__); }
- (void)setCellToOutputNeuronParamB:(float)value { Stop(__func__); }
- (float)cellToOutputNeuronParamC { Stop(__func__); }
- (void)setCellToOutputNeuronParamC:(float)value { Stop(__func__); }
+ (nonnull instancetype)createLSTMDescriptorWithInputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels { Stop(__func__); }
@end

@implementation MPSMatrixBatchNormalization
- (NSUInteger)sourceNumberOfFeatureVectors { Stop(__func__); }
- (void)setSourceNumberOfFeatureVectors:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceInputFeatureChannels { Stop(__func__); }
- (void)setSourceInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (BOOL)computeStatistics { Stop(__func__); }
- (void)setComputeStatistics:(BOOL)value { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix meanVector:(MPSVector * _Nonnull)meanVector varianceVector:(MPSVector * _Nonnull)varianceVector gammaVector:(MPSVector * _Nullable)gammaVector betaVector:(MPSVector * _Nullable)betaVector resultMatrix:(MPSMatrix * _Nonnull)resultMatrix { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixBatchNormalizationGradient
- (NSUInteger)sourceNumberOfFeatureVectors { Stop(__func__); }
- (void)setSourceNumberOfFeatureVectors:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceInputFeatureChannels { Stop(__func__); }
- (void)setSourceInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(MPSMatrix * _Nonnull)gradientMatrix inputMatrix:(MPSMatrix * _Nonnull)inputMatrix meanVector:(MPSVector * _Nonnull)meanVector varianceVector:(MPSVector * _Nonnull)varianceVector gammaVector:(MPSVector * _Nullable)gammaVector betaVector:(MPSVector * _Nullable)betaVector resultGradientForDataMatrix:(MPSMatrix * _Nonnull)resultGradientForDataMatrix resultGradientForGammaVector:(MPSVector * _Nullable)resultGradientForGammaVector resultGradientForBetaVector:(MPSVector * _Nullable)resultGradientForBetaVector { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixFullyConnected
- (NSUInteger)sourceNumberOfFeatureVectors { Stop(__func__); }
- (void)setSourceNumberOfFeatureVectors:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceInputFeatureChannels { Stop(__func__); }
- (void)setSourceInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceOutputFeatureChannels { Stop(__func__); }
- (void)setSourceOutputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (double)alpha { Stop(__func__); }
- (void)setAlpha:(double)value { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix weightMatrix:(MPSMatrix * _Nonnull)weightMatrix biasVector:(MPSVector * _Nullable)biasVector resultMatrix:(MPSMatrix * _Nonnull)resultMatrix { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixFullyConnectedGradient
- (NSUInteger)sourceNumberOfFeatureVectors { Stop(__func__); }
- (void)setSourceNumberOfFeatureVectors:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceOutputFeatureChannels { Stop(__func__); }
- (void)setSourceOutputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceInputFeatureChannels { Stop(__func__); }
- (void)setSourceInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (double)alpha { Stop(__func__); }
- (void)setAlpha:(double)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeGradientForDataToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(const MPSMatrix * _Nonnull)gradientMatrix weightMatrix:(const MPSMatrix * _Nonnull)weightMatrix resultGradientForDataMatrix:(MPSMatrix * _Nonnull)resultGradientForDataMatrix { Stop(__func__); }
- (void)encodeGradientForWeightsAndBiasToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(const MPSMatrix * _Nonnull)gradientMatrix inputMatrix:(const MPSMatrix * _Nonnull)inputMatrix resultGradientForWeightMatrix:(MPSMatrix * _Nonnull)resultGradientForWeightMatrix resultGradientForBiasVector:(MPSVector * _Nullable)resultGradientForBiasVector { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixNeuron
- (NSUInteger)sourceNumberOfFeatureVectors { Stop(__func__); }
- (void)setSourceNumberOfFeatureVectors:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceInputFeatureChannels { Stop(__func__); }
- (void)setSourceInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (double)alpha { Stop(__func__); }
- (void)setAlpha:(double)value { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (void)setNeuronToPReLUWithParametersA:(NSData * _Nonnull)A { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix biasVector:(MPSVector * _Nullable)biasVector resultMatrix:(MPSMatrix * _Nonnull)resultMatrix { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixNeuronGradient
- (NSUInteger)sourceNumberOfFeatureVectors { Stop(__func__); }
- (void)setSourceNumberOfFeatureVectors:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceInputFeatureChannels { Stop(__func__); }
- (void)setSourceInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (double)alpha { Stop(__func__); }
- (void)setAlpha:(double)value { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (void)setNeuronToPReLUWithParametersA:(NSData * _Nonnull)A { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(MPSMatrix * _Nonnull)gradientMatrix inputMatrix:(MPSMatrix * _Nonnull)inputMatrix biasVector:(MPSVector * _Nullable)biasVector resultGradientForDataMatrix:(MPSMatrix * _Nonnull)resultGradientForDataMatrix resultGradientForBiasVector:(MPSVector * _Nullable)resultGradientForBiasVector { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixSum
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device count:(NSUInteger)count rows:(NSUInteger)rows columns:(NSUInteger)columns transpose:(BOOL)transpose { Stop(__func__); }
- (NSUInteger)rows { Stop(__func__); }
- (NSUInteger)columns { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (BOOL)transpose { Stop(__func__); }
- (MTLOrigin)resultMatrixOrigin { Stop(__func__); }
- (void)setResultMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC { Stop(__func__); }
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (float)neuronParameterA { Stop(__func__); }
- (float)neuronParameterB { Stop(__func__); }
- (float)neuronParameterC { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)buffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices resultMatrix:(MPSMatrix * _Nonnull)resultMatrix scaleVector:(MPSVector * _Nullable)scaleVector offsetVector:(MPSVector * _Nullable)offsetVector biasVector:(MPSVector * _Nullable)biasVector startIndex:(NSUInteger)startIndex { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNAdditionGradientNode
@end

@implementation MPSNNAdditionNode
@end

@implementation MPSNNArithmeticGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNBinaryGradientStateNode * _Nonnull)gradientState isSecondarySourceFilter:(BOOL)isSecondarySourceFilter { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNBinaryGradientStateNode * _Nonnull)gradientState isSecondarySourceFilter:(BOOL)isSecondarySourceFilter { Stop(__func__); }
- (nonnull instancetype)initWithGradientImages:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages forwardFilter:(MPSNNFilterNode * _Nonnull)filter isSecondarySourceFilter:(BOOL)isSecondarySourceFilter { Stop(__func__); }
- (float)primaryScale { Stop(__func__); }
- (void)setPrimaryScale:(float)value { Stop(__func__); }
- (float)secondaryScale { Stop(__func__); }
- (void)setSecondaryScale:(float)value { Stop(__func__); }
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInPixelsX { Stop(__func__); }
- (void)setSecondaryStrideInPixelsX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInPixelsY { Stop(__func__); }
- (void)setSecondaryStrideInPixelsY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInFeatureChannels { Stop(__func__); }
- (void)setSecondaryStrideInFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (float)minimumValue { Stop(__func__); }
- (void)setMinimumValue:(float)value { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (void)setMaximumValue:(float)value { Stop(__func__); }
- (BOOL)isSecondarySourceFilter { Stop(__func__); }
@end

@implementation MPSNNArithmeticGradientStateNode
@end

@implementation MPSNNBilinearScaleNode
@end

@implementation MPSNNBinaryArithmeticNode
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes { Stop(__func__); }
+ (nonnull instancetype)nodeWithLeftSource:(MPSNNImageNode * _Nonnull)left rightSource:(MPSNNImageNode * _Nonnull)right { Stop(__func__); }
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes { Stop(__func__); }
- (nonnull instancetype)initWithLeftSource:(MPSNNImageNode * _Nonnull)left rightSource:(MPSNNImageNode * _Nonnull)right { Stop(__func__); }
- (nonnull Class)gradientClass { Stop(__func__); }
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages { Stop(__func__); }
- (float)primaryScale { Stop(__func__); }
- (void)setPrimaryScale:(float)value { Stop(__func__); }
- (float)secondaryScale { Stop(__func__); }
- (void)setSecondaryScale:(float)value { Stop(__func__); }
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
- (NSUInteger)primaryStrideInPixelsX { Stop(__func__); }
- (void)setPrimaryStrideInPixelsX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)primaryStrideInPixelsY { Stop(__func__); }
- (void)setPrimaryStrideInPixelsY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)primaryStrideInFeatureChannels { Stop(__func__); }
- (void)setPrimaryStrideInFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInPixelsX { Stop(__func__); }
- (void)setSecondaryStrideInPixelsX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInPixelsY { Stop(__func__); }
- (void)setSecondaryStrideInPixelsY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)secondaryStrideInFeatureChannels { Stop(__func__); }
- (void)setSecondaryStrideInFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (float)minimumValue { Stop(__func__); }
- (void)setMinimumValue:(float)value { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (void)setMaximumValue:(float)value { Stop(__func__); }
@end

@implementation MPSNNBinaryGradientState
@end

@implementation MPSNNBinaryGradientStateNode
@end

@implementation MPSNNCompare
- (MPSNNComparisonType)comparisonType { Stop(__func__); }
- (void)setComparisonType:(MPSNNComparisonType)value { Stop(__func__); }
- (float)threshold { Stop(__func__); }
- (void)setThreshold:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNComparisonNode
- (MPSNNComparisonType)comparisonType { Stop(__func__); }
- (void)setComparisonType:(MPSNNComparisonType)value { Stop(__func__); }
@end

@implementation MPSNNConcatenationGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)gradientSourceNode sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)gradientSourceNode sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
@end

@implementation MPSNNConcatenationNode
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes { Stop(__func__); }
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes { Stop(__func__); }
@end

@implementation MPSNNCropAndResizeBilinear
- (NSUInteger)resizeWidth { Stop(__func__); }
- (NSUInteger)resizeHeight { Stop(__func__); }
- (NSUInteger)numberOfRegions { Stop(__func__); }
- (const MPSRegion *)regions { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device resizeWidth:(NSUInteger)resizeWidth resizeHeight:(NSUInteger)resizeHeight numberOfRegions:(NSUInteger)numberOfRegions regions:(const MPSRegion * _Nonnull)regions { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNDefaultPadding
+ (instancetype _Nonnull)paddingWithMethod:(MPSNNPaddingMethod)method { Stop(__func__); }
+ (instancetype _Nonnull)paddingForTensorflowAveragePooling { Stop(__func__); }
+ (instancetype _Nonnull)paddingForTensorflowAveragePoolingValidOnly { Stop(__func__); }
- (NSString * _Nonnull)label { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (MPSNNPaddingMethod)paddingMethod { Stop(__func__); }
@end

@implementation MPSNNDivisionNode
@end

@implementation MPSNNFilterNode
- (MPSNNImageNode *)resultImage { Stop(__func__); }
- (MPSNNStateNode *)resultState { Stop(__func__); }
- (NSArray<MPSNNStateNode *> *)resultStates { Stop(__func__); }
- (id<MPSNNPadding>)paddingPolicy { Stop(__func__); }
- (void)setPaddingPolicy:(id<MPSNNPadding>)value { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSource:(MPSNNImageNode * _Nonnull)gradientImage { Stop(__func__); }
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages { Stop(__func__); }
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages { Stop(__func__); }
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSource:(MPSNNImageNode * _Nonnull)gradientImage { Stop(__func__); }
- (NSArray<MPSNNFilterNode *> * _Nullable)trainingGraphWithSourceGradient:(MPSNNImageNode * _Nullable)gradientImage nodeHandler:(MPSGradientNodeBlock _Nullable)nodeHandler { Stop(__func__); }
@end

@implementation MPSNNForwardLoss
- (MPSCNNLossType)lossType { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (NSUInteger)numberOfClasses { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (void)setWeight:(float)value { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (void)setLabelSmoothing:(float)value { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)lossDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights destinationStates:(MPSStateBatch * _Nullable)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights destinationStates:(MPSStateBatch * _Nullable * _Nullable)outStates destinationStateIsTemporary:(BOOL)isTemporary { Stop(__func__); }
@end

@implementation MPSNNForwardLossNode
- (MPSCNNLossType)lossType { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (NSUInteger)numberOfClasses { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (id<MPSNNLossCallback>)propertyCallBack { Stop(__func__); }
- (void)setPropertyCallBack:(id<MPSNNLossCallback>)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nonnull)weights lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nullable)weights lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (MPSNNLossGradientNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceGradient { Stop(__func__); }
- (NSArray<MPSNNLossGradientNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceGradient { Stop(__func__); }
- (MPSNNLossGradientNode * _Nonnull)gradientFilterWithSource:(MPSNNImageNode * _Nonnull)sourceGradient { Stop(__func__); }
- (NSArray<MPSNNLossGradientNode *> * _Nonnull)gradientFiltersWithSource:(MPSNNImageNode * _Nonnull)sourceGradient { Stop(__func__); }
@end

@implementation MPSNNGradientFilterNode
@end

@implementation MPSNNGradientState
@end

@implementation MPSNNGradientStateNode
@end

@implementation MPSNNGramMatrixCalculation
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device alpha:(float)alpha { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNGramMatrixCalculationGradient
- (float)alpha { Stop(__func__); }
- (void)setAlpha:(float)value { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device alpha:(float)alpha { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNGramMatrixCalculationGradientNode
- (float)alpha { Stop(__func__); }
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState alpha:(float)alpha { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState alpha:(float)alpha { Stop(__func__); }
@end

@implementation MPSNNGramMatrixCalculationNode
- (float)alpha { Stop(__func__); }
- (id<MPSNNGramMatrixCallback>)propertyCallBack { Stop(__func__); }
- (void)setPropertyCallBack:(id<MPSNNGramMatrixCallback>)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode alpha:(float)alpha { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode alpha:(float)alpha { Stop(__func__); }
@end

@implementation MPSNNGraph
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage resultImageIsNeeded:(BOOL)resultIsNeeded { Stop(__func__); }
+ (nullable instancetype)graphWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage resultImageIsNeeded:(BOOL)resultIsNeeded { Stop(__func__); }
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultImages:(NSArray<MPSNNImageNode *> * _Nonnull)resultImages resultsAreNeeded:(BOOL * _Nullable)areResultsNeeded { Stop(__func__); }
+ (nullable instancetype)graphWithDevice:(nonnull id<MTLDevice>)device resultImages:(NSArray<MPSNNImageNode *> * _Nonnull)resultImages resultsAreNeeded:(BOOL * _Nullable)areResultsNeeded { Stop(__func__); }
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage { Stop(__func__); }
+ (nullable instancetype)graphWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (NSArray<id<MPSHandle>> *)sourceImageHandles { Stop(__func__); }
- (NSArray<id<MPSHandle>> *)sourceStateHandles { Stop(__func__); }
- (NSArray<id<MPSHandle>> *)intermediateImageHandles { Stop(__func__); }
- (NSArray<id<MPSHandle>> *)resultStateHandles { Stop(__func__); }
- (id<MPSHandle>)resultHandle { Stop(__func__); }
- (BOOL)outputStateIsTemporary { Stop(__func__); }
- (void)setOutputStateIsTemporary:(BOOL)value { Stop(__func__); }
- (id<MPSImageAllocator>)destinationImageAllocator { Stop(__func__); }
- (void)setDestinationImageAllocator:(id<MPSImageAllocator>)value { Stop(__func__); }
- (MPSImageFeatureChannelFormat)format { Stop(__func__); }
- (void)setFormat:(MPSImageFeatureChannelFormat)value { Stop(__func__); }
- (BOOL)resultImageIsNeeded { Stop(__func__); }
- (void)reloadFromDataSources { Stop(__func__); }
- (MPSImage * _Nullable)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates intermediateImages:(NSMutableArray<MPSImage *> * _Nullable)intermediateImages destinationStates:(NSMutableArray<MPSState *> * _Nullable)destinationStates { Stop(__func__); }
- (MPSImageBatch * _Nullable)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates intermediateImages:(NSMutableArray<MPSImageBatch *> * _Nullable)intermediateImages destinationStates:(NSMutableArray<MPSStateBatch *> * _Nullable)destinationStates { Stop(__func__); }
- (MPSImage * _Nullable)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages { Stop(__func__); }
- (MPSImageBatch * _Nullable)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates { Stop(__func__); }
- (MPSImage * _Nonnull)executeAsyncWithSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages completionHandler:(MPSNNGraphCompletionHandler _Nonnull)handler { Stop(__func__); }
- (NSUInteger)readCountForSourceImageAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)readCountForSourceStateAtIndex:(NSUInteger)index { Stop(__func__); }
@end

@implementation MPSNNGridSample
- (BOOL)useGridValueAsInputCoordinate { Stop(__func__); }
- (void)setUseGridValueAsInputCoordinate:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNImageNode
- (nonnull instancetype)initWithHandle:(NSObject<MPSHandle> * _Nullable)handle { Stop(__func__); }
+ (nonnull instancetype)nodeWithHandle:(NSObject<MPSHandle> * _Nullable)handle { Stop(__func__); }
+ (nonnull instancetype)exportedNodeWithHandle:(NSObject<MPSHandle> * _Nullable)handle { Stop(__func__); }
- (id<MPSHandle>)handle { Stop(__func__); }
- (void)setHandle:(id<MPSHandle>)value { Stop(__func__); }
- (MPSImageFeatureChannelFormat)format { Stop(__func__); }
- (void)setFormat:(MPSImageFeatureChannelFormat)value { Stop(__func__); }
- (id<MPSImageAllocator>)imageAllocator { Stop(__func__); }
- (void)setImageAllocator:(id<MPSImageAllocator>)value { Stop(__func__); }
- (BOOL)exportFromGraph { Stop(__func__); }
- (void)setExportFromGraph:(BOOL)value { Stop(__func__); }
- (BOOL)synchronizeResource { Stop(__func__); }
- (void)setSynchronizeResource:(BOOL)value { Stop(__func__); }
- (BOOL)stopGradient { Stop(__func__); }
- (void)setStopGradient:(BOOL)value { Stop(__func__); }
@end

@implementation MPSNNInitialGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNInitialGradientNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source { Stop(__func__); }
@end

@implementation MPSNNLabelsNode
@end

@implementation MPSNNLanczosScaleNode
@end

@implementation MPSNNLocalCorrelation
- (NSUInteger)windowInX { Stop(__func__); }
- (void)setWindowInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)windowInY { Stop(__func__); }
- (void)setWindowInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInX { Stop(__func__); }
- (void)setStrideInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (void)setStrideInY:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device windowInX:(NSUInteger)windowInX windowInY:(NSUInteger)windowInY strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNLossGradient
- (MPSCNNLossType)lossType { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (NSUInteger)numberOfClasses { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (void)setWeight:(float)value { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (void)setLabelSmoothing:(float)value { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (void)setDelta:(float)value { Stop(__func__); }
- (BOOL)computeLabelGradients { Stop(__func__); }
- (void)setComputeLabelGradients:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)lossDescriptor { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights sourceStates:(MPSStateBatch * _Nullable)sourceStates { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights sourceStates:(MPSStateBatch * _Nullable)sourceStates destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients { Stop(__func__); }
@end

@implementation MPSNNLossGradientNode
- (MPSCNNLossType)lossType { Stop(__func__); }
- (MPSCNNReductionType)reductionType { Stop(__func__); }
- (NSUInteger)numberOfClasses { Stop(__func__); }
- (BOOL)reduceAcrossBatch { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (float)delta { Stop(__func__); }
- (BOOL)isLabelsGradientFilter { Stop(__func__); }
- (id<MPSNNLossCallback>)propertyCallBack { Stop(__func__); }
- (void)setPropertyCallBack:(id<MPSNNLossCallback>)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nonnull)weights gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter { Stop(__func__); }
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter { Stop(__func__); }
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nullable)weights gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter { Stop(__func__); }
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter { Stop(__func__); }
@end

@implementation MPSNNMultiaryGradientState
@end

@implementation MPSNNMultiaryGradientStateNode
@end

@implementation MPSNNMultiplicationGradientNode
@end

@implementation MPSNNMultiplicationNode
@end

@implementation MPSNNNeuronDescriptor
- (MPSCNNNeuronType)neuronType { Stop(__func__); }
- (void)setNeuronType:(MPSCNNNeuronType)value { Stop(__func__); }
- (float)a { Stop(__func__); }
- (void)setA:(float)value { Stop(__func__); }
- (float)b { Stop(__func__); }
- (void)setB:(float)value { Stop(__func__); }
- (float)c { Stop(__func__); }
- (void)setC:(float)value { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (void)setData:(NSData *)value { Stop(__func__); }
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType { Stop(__func__); }
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType a:(float)a { Stop(__func__); }
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType a:(float)a b:(float)b { Stop(__func__); }
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType a:(float)a b:(float)b c:(float)c { Stop(__func__); }
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronPReLUDescriptorWithData:(NSData * _Nonnull)data noCopy:(bool)noCopy { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MPSNNOptimizer
- (float)learningRate { Stop(__func__); }
- (float)gradientRescale { Stop(__func__); }
- (BOOL)applyGradientClipping { Stop(__func__); }
- (void)setApplyGradientClipping:(BOOL)value { Stop(__func__); }
- (float)gradientClipMax { Stop(__func__); }
- (float)gradientClipMin { Stop(__func__); }
- (float)regularizationScale { Stop(__func__); }
- (MPSNNRegularizationType)regularizationType { Stop(__func__); }
- (void)setLearningRate:(float)newLearningRate { Stop(__func__); }
@end

@implementation MPSNNOptimizerAdam
- (double)beta1 { Stop(__func__); }
- (double)beta2 { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (NSUInteger)timeStep { Stop(__func__); }
- (void)setTimeStep:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device learningRate:(float)learningRate { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device beta1:(double)beta1 beta2:(double)beta2 epsilon:(float)epsilon timeStep:(NSUInteger)timeStep optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputMomentumVector:(nonnull MPSVector *)inputMomentumVector inputVelocityVector:(nonnull MPSVector *)inputVelocityVector resultValuesVector:(nonnull MPSVector *)resultValuesVector { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputMomentumMatrix:(nonnull MPSMatrix *)inputMomentumMatrix inputVelocityMatrix:(nonnull MPSMatrix *)inputVelocityMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputMomentumVector:(nonnull MPSVector *)inputMomentumVector inputVelocityVector:(nonnull MPSVector *)inputVelocityVector maximumVelocityVector:(nullable MPSVector *)maximumVelocityVector resultValuesVector:(nonnull MPSVector *)resultValuesVector { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputMomentumMatrix:(nonnull MPSMatrix *)inputMomentumMatrix inputVelocityMatrix:(nonnull MPSMatrix *)inputVelocityMatrix maximumVelocityMatrix:(nullable MPSMatrix *)maximumVelocityMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nullable NSArray<MPSVector *> *)inputVelocityVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputMomentumVectors:(nonnull NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nonnull NSArray<MPSVector *> *)inputVelocityVectors maximumVelocityVectors:(nullable NSArray<MPSVector *> *)maximumVelocityVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nullable NSArray<MPSVector *> *)inputVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputMomentumVectors:(nonnull NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nonnull NSArray<MPSVector *> *)inputVelocityVectors maximumVelocityVectors:(nullable NSArray<MPSVector *> *)maximumVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nullable NSArray<MPSVector *> *)inputVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputMomentumVectors:(nonnull NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nonnull NSArray<MPSVector *> *)inputVelocityVectors maximumVelocityVectors:(nullable NSArray<MPSVector *> *)maximumVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
@end

@implementation MPSNNOptimizerDescriptor
- (float)learningRate { Stop(__func__); }
- (void)setLearningRate:(float)value { Stop(__func__); }
- (float)gradientRescale { Stop(__func__); }
- (void)setGradientRescale:(float)value { Stop(__func__); }
- (BOOL)applyGradientClipping { Stop(__func__); }
- (void)setApplyGradientClipping:(BOOL)value { Stop(__func__); }
- (float)gradientClipMax { Stop(__func__); }
- (void)setGradientClipMax:(float)value { Stop(__func__); }
- (float)gradientClipMin { Stop(__func__); }
- (void)setGradientClipMin:(float)value { Stop(__func__); }
- (float)regularizationScale { Stop(__func__); }
- (void)setRegularizationScale:(float)value { Stop(__func__); }
- (MPSNNRegularizationType)regularizationType { Stop(__func__); }
- (void)setRegularizationType:(MPSNNRegularizationType)value { Stop(__func__); }
- (nonnull instancetype)initWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
- (nonnull instancetype)initWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale applyGradientClipping:(BOOL)applyGradientClipping gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
+ (nonnull instancetype)optimizerDescriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
+ (nonnull instancetype)optimizerDescriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale applyGradientClipping:(BOOL)applyGradientClipping gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
@end

@implementation MPSNNOptimizerRMSProp
- (double)decay { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device learningRate:(float)learningRate { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device decay:(double)decay epsilon:(float)epsilon optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputSumOfSquaresVector:(nonnull MPSVector *)inputSumOfSquaresVector resultValuesVector:(nonnull MPSVector *)resultValuesVector { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputSumOfSquaresMatrix:(nonnull MPSMatrix *)inputSumOfSquaresMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputSumOfSquaresVectors:(nullable NSArray<MPSVector *> *)inputSumOfSquaresVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputSumOfSquaresVectors:(nullable NSArray<MPSVector *> *)inputSumOfSquaresVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputSumOfSquaresVectors:(nullable NSArray<MPSVector *> *)inputSumOfSquaresVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
@end

@implementation MPSNNOptimizerStochasticGradientDescent
- (float)momentumScale { Stop(__func__); }
- (BOOL)useNesterovMomentum { Stop(__func__); }
- (BOOL)useNestrovMomentum { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device learningRate:(float)learningRate { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device momentumScale:(float)momentumScale useNesterovMomentum:(BOOL)useNesterovMomentum optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device momentumScale:(float)momentumScale useNestrovMomentum:(BOOL)useNestrovMomentum optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputMomentumVector:(nullable MPSVector *)inputMomentumVector resultValuesVector:(nonnull MPSVector *)resultValuesVector { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputMomentumMatrix:(nullable MPSMatrix *)inputMomentumMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState { Stop(__func__); }
@end

@implementation MPSNNPad
- (MPSImageCoordinate)paddingSizeBefore { Stop(__func__); }
- (void)setPaddingSizeBefore:(MPSImageCoordinate)value { Stop(__func__); }
- (MPSImageCoordinate)paddingSizeAfter { Stop(__func__); }
- (void)setPaddingSizeAfter:(MPSImageCoordinate)value { Stop(__func__); }
- (float)fillValue { Stop(__func__); }
- (void)setFillValue:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter fillValueArray:(NSData * _Nullable)fillValueArray { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
@end

@implementation MPSNNPadGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNPadGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
@end

@implementation MPSNNPadNode
- (float)fillValue { Stop(__func__); }
- (void)setFillValue:(float)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter edgeMode:(MPSImageEdgeMode)edgeMode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter edgeMode:(MPSImageEdgeMode)edgeMode { Stop(__func__); }
@end

@implementation MPSNNReduceBinary
- (MTLRegion)primarySourceClipRect { Stop(__func__); }
- (void)setPrimarySourceClipRect:(MTLRegion)value { Stop(__func__); }
- (MTLRegion)secondarySourceClipRect { Stop(__func__); }
- (void)setSecondarySourceClipRect:(MTLRegion)value { Stop(__func__); }
- (MPSOffset)primaryOffset { Stop(__func__); }
- (void)setPrimaryOffset:(MPSOffset)value { Stop(__func__); }
- (MPSOffset)secondaryOffset { Stop(__func__); }
- (void)setSecondaryOffset:(MPSOffset)value { Stop(__func__); }
@end

@implementation MPSNNReduceColumnMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceColumnMean
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceColumnMin
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceColumnSum
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsAndWeightsMean
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsAndWeightsSum
- (_Bool)doWeightedSumByNonZeroWeights { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device doWeightedSumByNonZeroWeights:(bool)doWeightedSumByNonZeroWeights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsArgumentMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsArgumentMin
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsMean
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsMin
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceFeatureChannelsSum
- (float)weight { Stop(__func__); }
- (void)setWeight:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceRowMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceRowMean
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceRowMin
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceRowSum
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReduceUnary
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (MPSOffset)offset { Stop(__func__); }
- (void)setOffset:(MPSOffset)value { Stop(__func__); }
@end

@implementation MPSNNReductionColumnMaxNode
@end

@implementation MPSNNReductionColumnMeanNode
@end

@implementation MPSNNReductionColumnMinNode
@end

@implementation MPSNNReductionColumnSumNode
@end

@implementation MPSNNReductionFeatureChannelsArgumentMaxNode
@end

@implementation MPSNNReductionFeatureChannelsArgumentMinNode
@end

@implementation MPSNNReductionFeatureChannelsMaxNode
@end

@implementation MPSNNReductionFeatureChannelsMeanNode
@end

@implementation MPSNNReductionFeatureChannelsMinNode
@end

@implementation MPSNNReductionFeatureChannelsSumNode
- (float)weight { Stop(__func__); }
- (void)setWeight:(float)value { Stop(__func__); }
@end

@implementation MPSNNReductionRowMaxNode
@end

@implementation MPSNNReductionRowMeanNode
@end

@implementation MPSNNReductionRowMinNode
@end

@implementation MPSNNReductionRowSumNode
@end

@implementation MPSNNReductionSpatialMeanGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
@end

@implementation MPSNNReductionSpatialMeanNode
@end

@implementation MPSNNReshape
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels { Stop(__func__); }
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels { Stop(__func__); }
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels { Stop(__func__); }
@end

@implementation MPSNNReshapeGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNReshapeGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState { Stop(__func__); }
@end

@implementation MPSNNReshapeNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source resultWidth:(NSUInteger)resultWidth resultHeight:(NSUInteger)resultHeight resultFeatureChannels:(NSUInteger)resultFeatureChannels { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source resultWidth:(NSUInteger)resultWidth resultHeight:(NSUInteger)resultHeight resultFeatureChannels:(NSUInteger)resultFeatureChannels { Stop(__func__); }
@end

@implementation MPSNNResizeBilinear
- (NSUInteger)resizeWidth { Stop(__func__); }
- (NSUInteger)resizeHeight { Stop(__func__); }
- (BOOL)alignCorners { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device resizeWidth:(NSUInteger)resizeWidth resizeHeight:(NSUInteger)resizeHeight alignCorners:(BOOL)alignCorners { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNNScaleNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode outputSize:(MTLSize)size { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode transformProvider:(id<MPSImageTransformProvider> _Nullable)transformProvider outputSize:(MTLSize)size { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode outputSize:(MTLSize)size { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode transformProvider:(id<MPSImageTransformProvider> _Nullable)transformProvider outputSize:(MTLSize)size { Stop(__func__); }
@end

@implementation MPSNNSlice
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
@end

@implementation MPSNNStateNode
- (id<MPSHandle>)handle { Stop(__func__); }
- (void)setHandle:(id<MPSHandle>)value { Stop(__func__); }
- (BOOL)exportFromGraph { Stop(__func__); }
- (void)setExportFromGraph:(BOOL)value { Stop(__func__); }
- (BOOL)synchronizeResource { Stop(__func__); }
- (void)setSynchronizeResource:(BOOL)value { Stop(__func__); }
@end

@implementation MPSNNSubtractionGradientNode
@end

@implementation MPSNNSubtractionNode
@end

@implementation MPSNNUnaryReductionNode
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode { Stop(__func__); }
@end

@implementation MPSRNNDescriptor
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (void)setInputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (void)setOutputFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (BOOL)useLayerInputUnitTransformMode { Stop(__func__); }
- (void)setUseLayerInputUnitTransformMode:(BOOL)value { Stop(__func__); }
- (BOOL)useFloat32Weights { Stop(__func__); }
- (void)setUseFloat32Weights:(BOOL)value { Stop(__func__); }
- (MPSRNNSequenceDirection)layerSequenceDirection { Stop(__func__); }
- (void)setLayerSequenceDirection:(MPSRNNSequenceDirection)value { Stop(__func__); }
@end

@implementation MPSRNNImageInferenceLayer
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (NSUInteger)numberOfLayers { Stop(__func__); }
- (BOOL)recurrentOutputIsTemporary { Stop(__func__); }
- (void)setRecurrentOutputIsTemporary:(BOOL)value { Stop(__func__); }
- (BOOL)storeAllIntermediateStates { Stop(__func__); }
- (void)setStoreAllIntermediateStates:(BOOL)value { Stop(__func__); }
- (MPSRNNBidirectionalCombineMode)bidirectionalCombineMode { Stop(__func__); }
- (void)setBidirectionalCombineMode:(MPSRNNBidirectionalCombineMode)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptor:(nonnull const MPSRNNDescriptor *)rnnDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptors:(NSArray<const MPSRNNDescriptor *> * _Nonnull)rnnDescriptors { Stop(__func__); }
- (void)encodeSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages destinationImages:(NSArray<MPSImage *> * _Nonnull)destinationImages recurrentInputState:(MPSRNNRecurrentImageState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentImageState *> * _Nullable)recurrentOutputStates { Stop(__func__); }
- (void)encodeBidirectionalSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceSequence:(NSArray<MPSImage *> * _Nonnull)sourceSequence destinationForwardImages:(NSArray<MPSImage *> * _Nonnull)destinationForwardImages destinationBackwardImages:(NSArray<MPSImage *> * _Nullable)destinationBackwardImages { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSRNNMatrixInferenceLayer
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (NSUInteger)numberOfLayers { Stop(__func__); }
- (BOOL)recurrentOutputIsTemporary { Stop(__func__); }
- (void)setRecurrentOutputIsTemporary:(BOOL)value { Stop(__func__); }
- (BOOL)storeAllIntermediateStates { Stop(__func__); }
- (void)setStoreAllIntermediateStates:(BOOL)value { Stop(__func__); }
- (MPSRNNBidirectionalCombineMode)bidirectionalCombineMode { Stop(__func__); }
- (void)setBidirectionalCombineMode:(MPSRNNBidirectionalCombineMode)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptor:(nonnull const MPSRNNDescriptor *)rnnDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptors:(NSArray<const MPSRNNDescriptor *> * _Nonnull)rnnDescriptors { Stop(__func__); }
- (void)encodeSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices sourceOffsets:(NSUInteger * _Nullable)sourceOffsets destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices destinationOffsets:(NSUInteger * _Nullable)destinationOffsets recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates { Stop(__func__); }
- (void)encodeSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates { Stop(__func__); }
- (void)encodeBidirectionalSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceSequence:(NSArray<MPSMatrix *> * _Nonnull)sourceSequence destinationForwardMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationForwardMatrices destinationBackwardMatrices:(NSArray<MPSMatrix *> * _Nullable)destinationBackwardMatrices { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSRNNMatrixTrainingLayer
- (NSUInteger)inputFeatureChannels { Stop(__func__); }
- (NSUInteger)outputFeatureChannels { Stop(__func__); }
- (BOOL)storeAllIntermediateStates { Stop(__func__); }
- (void)setStoreAllIntermediateStates:(BOOL)value { Stop(__func__); }
- (BOOL)recurrentOutputIsTemporary { Stop(__func__); }
- (void)setRecurrentOutputIsTemporary:(BOOL)value { Stop(__func__); }
- (BOOL)trainingStateIsTemporary { Stop(__func__); }
- (void)setTrainingStateIsTemporary:(BOOL)value { Stop(__func__); }
- (BOOL)accumulateWeightGradients { Stop(__func__); }
- (void)setAccumulateWeightGradients:(BOOL)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rnnDescriptor:(nonnull const MPSRNNDescriptor *)rnnDescriptor trainableWeights:(NSMutableArray<MPSMatrix *> * _Nonnull)trainableWeights { Stop(__func__); }
- (void)createWeightGradientMatrices:(NSMutableArray<MPSMatrix *> * _Nonnull)matricesOut dataType:(MPSDataType)dataType { Stop(__func__); }
- (void)createTemporaryWeightGradientMatrices:(NSMutableArray<MPSMatrix *> * _Nonnull)matricesOut dataType:(MPSDataType)dataType commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer { Stop(__func__); }
- (void)createWeightMatrices:(NSMutableArray<MPSMatrix *> * _Nonnull)matricesOut { Stop(__func__); }
- (void)encodeCopyWeightsToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer weights:(NSArray<MPSMatrix *> * _Nonnull)weights matrixId:(MPSRNNMatrixId)matrixId matrix:(MPSMatrix * _Nonnull)matrix copyFromWeightsToMatrix:(BOOL)copyFromWeightsToMatrix matrixOffset:(MTLOrigin)matrixOffset { Stop(__func__); }
- (void)encodeForwardSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices sourceOffsets:(NSUInteger * _Nullable)sourceOffsets destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices destinationOffsets:(NSUInteger * _Nullable)destinationOffsets trainingStates:(NSMutableArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights { Stop(__func__); }
- (void)encodeForwardSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices trainingStates:(NSMutableArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights { Stop(__func__); }
- (void)encodeGradientSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer forwardSources:(NSArray<MPSMatrix *> * _Nonnull)forwardSources forwardSourceOffsets:(NSUInteger * _Nullable)forwardSourceOffsets sourceGradients:(NSArray<MPSMatrix *> * _Nonnull)sourceGradients sourceGradientOffsets:(NSUInteger * _Nullable)sourceGradientOffsets destinationGradients:(NSArray<MPSMatrix *> * _Nullable)destinationGradients destinationOffsets:(NSUInteger * _Nullable)destinationOffsets weightGradients:(NSArray<MPSMatrix *> * _Nullable)weightGradients trainingStates:(NSArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates recurrentInputState:(MPSRNNRecurrentMatrixState * _Nullable)recurrentInputState recurrentOutputStates:(NSMutableArray<MPSRNNRecurrentMatrixState *> * _Nullable)recurrentOutputStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights { Stop(__func__); }
- (void)encodeGradientSequenceToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer forwardSources:(NSArray<MPSMatrix *> * _Nonnull)forwardSources sourceGradients:(NSArray<MPSMatrix *> * _Nonnull)sourceGradients destinationGradients:(NSArray<MPSMatrix *> * _Nullable)destinationGradients weightGradients:(NSArray<MPSMatrix *> * _Nullable)weightGradients trainingStates:(NSArray<MPSRNNMatrixTrainingState *> * _Nonnull)trainingStates weights:(NSArray<MPSMatrix *> * _Nonnull)weights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSRNNMatrixTrainingState
@end

@implementation MPSRNNRecurrentImageState
- (nullable MPSImage *)getRecurrentOutputImageForLayerIndex:(NSUInteger)layerIndex { Stop(__func__); }
- (nullable MPSImage *)getMemoryCellImageForLayerIndex:(NSUInteger)layerIndex { Stop(__func__); }
@end

@implementation MPSRNNRecurrentMatrixState
- (nullable MPSMatrix *)getRecurrentOutputMatrixForLayerIndex:(NSUInteger)layerIndex { Stop(__func__); }
- (nullable MPSMatrix *)getMemoryCellMatrixForLayerIndex:(NSUInteger)layerIndex { Stop(__func__); }
@end

@implementation MPSRNNSingleGateDescriptor
- (id<MPSCNNConvolutionDataSource>)inputWeights { Stop(__func__); }
- (void)setInputWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
- (id<MPSCNNConvolutionDataSource>)recurrentWeights { Stop(__func__); }
- (void)setRecurrentWeights:(id<MPSCNNConvolutionDataSource>)value { Stop(__func__); }
+ (nonnull instancetype)createRNNSingleGateDescriptorWithInputFeatureChannels:(NSUInteger)inputFeatureChannels outputFeatureChannels:(NSUInteger)outputFeatureChannels { Stop(__func__); }
@end
