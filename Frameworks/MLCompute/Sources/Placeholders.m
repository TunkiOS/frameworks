// Placeholder bodies for what MLCompute declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MLCompute/MLCompute.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MLCompute: %s is not implemented\n", name);
    abort();
}

NSString * _Nonnull MLCActivationTypeDebugDescription(MLCActivationType activationType) { Stop(__func__); }
NSString * _Nonnull MLCArithmeticOperationDebugDescription(MLCArithmeticOperation operation) { Stop(__func__); }
NSString * _Nonnull MLCComparisonOperationDebugDescription(MLCComparisonOperation operation) { Stop(__func__); }
NSString * _Nonnull MLCConvolutionTypeDebugDescription(MLCConvolutionType convolutionType) { Stop(__func__); }
NSString * _Nonnull MLCGradientClippingTypeDebugDescription(MLCGradientClippingType gradientClippingType) { Stop(__func__); }
NSString * _Nonnull MLCLSTMResultModeDebugDescription(MLCLSTMResultMode mode) { Stop(__func__); }
NSString * _Nonnull MLCLossTypeDebugDescription(MLCLossType lossType) { Stop(__func__); }
NSString * _Nonnull MLCPaddingPolicyDebugDescription(MLCPaddingPolicy paddingPolicy) { Stop(__func__); }
NSString * _Nonnull MLCPaddingTypeDebugDescription(MLCPaddingType paddingType) { Stop(__func__); }
NSString * _Nonnull MLCPoolingTypeDebugDescription(MLCPoolingType poolingType) { Stop(__func__); }
NSString * _Nonnull MLCReductionTypeDebugDescription(MLCReductionType reductionType) { Stop(__func__); }
NSString * _Nonnull MLCSampleModeDebugDescription(MLCSampleMode mode) { Stop(__func__); }
NSString * _Nonnull MLCSoftmaxOperationDebugDescription(MLCSoftmaxOperation operation) { Stop(__func__); }

@implementation MLCActivationDescriptor
- (MLCActivationType)activationType { Stop(__func__); }
- (float)a { Stop(__func__); }
- (float)b { Stop(__func__); }
- (float)c { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType a:(float)a { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType a:(float)a b:(float)b { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType a:(float)a b:(float)b c:(float)c { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCActivationLayer
- (MLCActivationDescriptor *)descriptor { Stop(__func__); }
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCActivationDescriptor *)descriptor { Stop(__func__); }
+ (MLCActivationLayer *)reluLayer { Stop(__func__); }
+ (MLCActivationLayer *)relu6Layer { Stop(__func__); }
+ (MLCActivationLayer *)leakyReLULayer { Stop(__func__); }
+ (nonnull instancetype)leakyReLULayerWithNegativeSlope:(float)negativeSlope { Stop(__func__); }
+ (nonnull instancetype)linearLayerWithScale:(float)scale bias:(float)bias { Stop(__func__); }
+ (MLCActivationLayer *)sigmoidLayer { Stop(__func__); }
+ (MLCActivationLayer *)hardSigmoidLayer { Stop(__func__); }
+ (MLCActivationLayer *)tanhLayer { Stop(__func__); }
+ (MLCActivationLayer *)absoluteLayer { Stop(__func__); }
+ (MLCActivationLayer *)softPlusLayer { Stop(__func__); }
+ (nonnull instancetype)softPlusLayerWithBeta:(float)beta { Stop(__func__); }
+ (MLCActivationLayer *)softSignLayer { Stop(__func__); }
+ (MLCActivationLayer *)eluLayer { Stop(__func__); }
+ (nonnull instancetype)eluLayerWithA:(float)a { Stop(__func__); }
+ (nonnull instancetype)relunLayerWithA:(float)a b:(float)b { Stop(__func__); }
+ (MLCActivationLayer *)logSigmoidLayer { Stop(__func__); }
+ (MLCActivationLayer *)seluLayer { Stop(__func__); }
+ (MLCActivationLayer *)celuLayer { Stop(__func__); }
+ (nonnull instancetype)celuLayerWithA:(float)a { Stop(__func__); }
+ (MLCActivationLayer *)hardShrinkLayer { Stop(__func__); }
+ (nonnull instancetype)hardShrinkLayerWithA:(float)a { Stop(__func__); }
+ (MLCActivationLayer *)softShrinkLayer { Stop(__func__); }
+ (nonnull instancetype)softShrinkLayerWithA:(float)a { Stop(__func__); }
+ (MLCActivationLayer *)tanhShrinkLayer { Stop(__func__); }
+ (nonnull instancetype)thresholdLayerWithThreshold:(float)threshold replacement:(float)replacement { Stop(__func__); }
+ (MLCActivationLayer *)geluLayer { Stop(__func__); }
+ (MLCActivationLayer *)hardSwishLayer { Stop(__func__); }
+ (nonnull instancetype)clampLayerWithMinValue:(float)minValue maxValue:(float)maxValue { Stop(__func__); }
@end

@implementation MLCAdamOptimizer
- (float)beta1 { Stop(__func__); }
- (float)beta2 { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (BOOL)usesAMSGrad { Stop(__func__); }
- (NSUInteger)timeStep { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor beta1:(float)beta1 beta2:(float)beta2 epsilon:(float)epsilon timeStep:(NSUInteger)timeStep { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor beta1:(float)beta1 beta2:(float)beta2 epsilon:(float)epsilon usesAMSGrad:(BOOL)usesAMSGrad timeStep:(NSUInteger)timeStep { Stop(__func__); }
@end

@implementation MLCAdamWOptimizer
- (float)beta1 { Stop(__func__); }
- (float)beta2 { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (BOOL)usesAMSGrad { Stop(__func__); }
- (NSUInteger)timeStep { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor beta1:(float)beta1 beta2:(float)beta2 epsilon:(float)epsilon usesAMSGrad:(BOOL)usesAMSGrad timeStep:(NSUInteger)timeStep { Stop(__func__); }
@end

@implementation MLCArithmeticLayer
- (MLCArithmeticOperation)operation { Stop(__func__); }
+ (nonnull instancetype)layerWithOperation:(MLCArithmeticOperation)operation { Stop(__func__); }
@end

@implementation MLCBatchNormalizationLayer
- (NSUInteger)featureChannelCount { Stop(__func__); }
- (MLCTensor *)mean { Stop(__func__); }
- (MLCTensor *)variance { Stop(__func__); }
- (MLCTensor *)beta { Stop(__func__); }
- (MLCTensor *)gamma { Stop(__func__); }
- (MLCTensorParameter *)betaParameter { Stop(__func__); }
- (MLCTensorParameter *)gammaParameter { Stop(__func__); }
- (float)varianceEpsilon { Stop(__func__); }
- (float)momentum { Stop(__func__); }
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount mean:(nonnull MLCTensor *)mean variance:(nonnull MLCTensor *)variance beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon { Stop(__func__); }
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount mean:(nonnull MLCTensor *)mean variance:(nonnull MLCTensor *)variance beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon momentum:(float)momentum { Stop(__func__); }
@end

@implementation MLCComparisonLayer
- (MLCComparisonOperation)operation { Stop(__func__); }
+ (nonnull instancetype)layerWithOperation:(MLCComparisonOperation)operation { Stop(__func__); }
@end

@implementation MLCConcatenationLayer
- (NSUInteger)dimension { Stop(__func__); }
+ (nonnull instancetype)layer { Stop(__func__); }
+ (nonnull instancetype)layerWithDimension:(NSUInteger)dimension { Stop(__func__); }
@end

@implementation MLCConvolutionDescriptor
- (MLCConvolutionType)convolutionType { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)inputFeatureChannelCount { Stop(__func__); }
- (NSUInteger)outputFeatureChannelCount { Stop(__func__); }
- (NSUInteger)strideInX { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (NSUInteger)groupCount { Stop(__func__); }
- (MLCPaddingPolicy)paddingPolicy { Stop(__func__); }
- (NSUInteger)paddingSizeInX { Stop(__func__); }
- (NSUInteger)paddingSizeInY { Stop(__func__); }
- (BOOL)isConvolutionTranspose { Stop(__func__); }
- (BOOL)usesDepthwiseConvolution { Stop(__func__); }
+ (nonnull instancetype)descriptorWithType:(MLCConvolutionType)convolutionType kernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount groupCount:(NSUInteger)groupCount strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount { Stop(__func__); }
+ (nonnull instancetype)descriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)descriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount groupCount:(NSUInteger)groupCount strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)convolutionTransposeDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount { Stop(__func__); }
+ (nonnull instancetype)convolutionTransposeDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)convolutionTransposeDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount groupCount:(NSUInteger)groupCount strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)depthwiseConvolutionDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount channelMultiplier:(NSUInteger)channelMultiplier { Stop(__func__); }
+ (nonnull instancetype)depthwiseConvolutionDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount channelMultiplier:(NSUInteger)channelMultiplier strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)depthwiseConvolutionDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount channelMultiplier:(NSUInteger)channelMultiplier strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCConvolutionLayer
- (MLCConvolutionDescriptor *)descriptor { Stop(__func__); }
- (MLCTensor *)weights { Stop(__func__); }
- (MLCTensor *)biases { Stop(__func__); }
- (MLCTensorParameter *)weightsParameter { Stop(__func__); }
- (MLCTensorParameter *)biasesParameter { Stop(__func__); }
+ (instancetype _Nullable)layerWithWeights:(nonnull MLCTensor *)weights biases:(MLCTensor * _Nullable)biases descriptor:(nonnull MLCConvolutionDescriptor *)descriptor { Stop(__func__); }
@end

@implementation MLCDevice
- (MLCDeviceType)type { Stop(__func__); }
- (MLCDeviceType)actualDeviceType { Stop(__func__); }
- (NSArray<id<MTLDevice>> *)gpuDevices { Stop(__func__); }
+ (nonnull instancetype)cpuDevice { Stop(__func__); }
+ (instancetype _Nullable)gpuDevice { Stop(__func__); }
+ (instancetype _Nullable)aneDevice { Stop(__func__); }
+ (instancetype _Nullable)deviceWithType:(MLCDeviceType)type { Stop(__func__); }
+ (instancetype _Nullable)deviceWithType:(MLCDeviceType)type selectsMultipleComputeDevices:(BOOL)selectsMultipleComputeDevices { Stop(__func__); }
+ (instancetype _Nullable)deviceWithGPUDevices:(nonnull NSArray<id<MTLDevice>> *)gpus { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCDropoutLayer
- (float)rate { Stop(__func__); }
- (NSUInteger)seed { Stop(__func__); }
+ (nonnull instancetype)layerWithRate:(float)rate seed:(NSUInteger)seed { Stop(__func__); }
@end

@implementation MLCEmbeddingDescriptor
- (NSNumber *)embeddingCount { Stop(__func__); }
- (NSNumber *)embeddingDimension { Stop(__func__); }
- (NSNumber *)paddingIndex { Stop(__func__); }
- (NSNumber *)maximumNorm { Stop(__func__); }
- (NSNumber *)pNorm { Stop(__func__); }
- (BOOL)scalesGradientByFrequency { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithEmbeddingCount:(nonnull NSNumber *)embeddingCount embeddingDimension:(nonnull NSNumber *)embeddingDimension { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithEmbeddingCount:(nonnull NSNumber *)embeddingCount embeddingDimension:(nonnull NSNumber *)embeddingDimension paddingIndex:(NSNumber * _Nullable)paddingIndex maximumNorm:(NSNumber * _Nullable)maximumNorm pNorm:(NSNumber * _Nullable)pNorm scalesGradientByFrequency:(BOOL)scalesGradientByFrequency { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCEmbeddingLayer
- (MLCEmbeddingDescriptor *)descriptor { Stop(__func__); }
- (MLCTensor *)weights { Stop(__func__); }
- (MLCTensorParameter *)weightsParameter { Stop(__func__); }
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCEmbeddingDescriptor *)descriptor weights:(nonnull MLCTensor *)weights { Stop(__func__); }
@end

@implementation MLCFullyConnectedLayer
- (MLCConvolutionDescriptor *)descriptor { Stop(__func__); }
- (MLCTensor *)weights { Stop(__func__); }
- (MLCTensor *)biases { Stop(__func__); }
- (MLCTensorParameter *)weightsParameter { Stop(__func__); }
- (MLCTensorParameter *)biasesParameter { Stop(__func__); }
+ (instancetype _Nullable)layerWithWeights:(nonnull MLCTensor *)weights biases:(MLCTensor * _Nullable)biases descriptor:(nonnull MLCConvolutionDescriptor *)descriptor { Stop(__func__); }
@end

@implementation MLCGatherLayer
- (NSUInteger)dimension { Stop(__func__); }
+ (nonnull instancetype)layerWithDimension:(NSUInteger)dimension { Stop(__func__); }
@end

@implementation MLCGramMatrixLayer
- (float)scale { Stop(__func__); }
+ (nonnull instancetype)layerWithScale:(float)scale { Stop(__func__); }
@end

@implementation MLCGraph
- (MLCDevice *)device { Stop(__func__); }
- (NSArray<MLCLayer *> *)layers { Stop(__func__); }
+ (nonnull instancetype)graph { Stop(__func__); }
- (NSString *)summarizedDOTDescription { Stop(__func__); }
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer source:(nonnull MLCTensor *)source { Stop(__func__); }
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer sources:(nonnull NSArray<MLCTensor *> *)sources { Stop(__func__); }
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer sources:(nonnull NSArray<MLCTensor *> *)sources disableUpdate:(BOOL)disableUpdate { Stop(__func__); }
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer sources:(nonnull NSArray<MLCTensor *> *)sources lossLabels:(nonnull NSArray<MLCTensor *> *)lossLabels { Stop(__func__); }
- (NSArray<MLCTensor *> * _Nullable)splitWithSource:(nonnull MLCTensor *)source splitCount:(NSUInteger)splitCount dimension:(NSUInteger)dimension { Stop(__func__); }
- (NSArray<MLCTensor *> * _Nullable)splitWithSource:(nonnull MLCTensor *)source splitSectionLengths:(nonnull NSArray<NSNumber *> *)splitSectionLengths dimension:(NSUInteger)dimension { Stop(__func__); }
- (MLCTensor * _Nullable)concatenateWithSources:(nonnull NSArray<MLCTensor *> *)sources dimension:(NSUInteger)dimension { Stop(__func__); }
- (MLCTensor * _Nullable)reshapeWithShape:(nonnull NSArray<NSNumber *> *)shape source:(nonnull MLCTensor *)source { Stop(__func__); }
- (MLCTensor * _Nullable)transposeWithDimensions:(nonnull NSArray<NSNumber *> *)dimensions source:(nonnull MLCTensor *)source { Stop(__func__); }
- (MLCTensor * _Nullable)selectWithSources:(nonnull NSArray<MLCTensor *> *)sources condition:(nonnull MLCTensor *)condition { Stop(__func__); }
- (MLCTensor * _Nullable)scatterWithDimension:(NSUInteger)dimension source:(nonnull MLCTensor *)source indices:(nonnull MLCTensor *)indices copyFrom:(nonnull MLCTensor *)copyFrom reductionType:(MLCReductionType)reductionType { Stop(__func__); }
- (MLCTensor * _Nullable)gatherWithDimension:(NSUInteger)dimension source:(nonnull MLCTensor *)source indices:(nonnull MLCTensor *)indices { Stop(__func__); }
- (BOOL)bindAndWriteData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData forInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputTensors toDevice:(nonnull MLCDevice *)device batchSize:(NSUInteger)batchSize synchronous:(BOOL)synchronous { Stop(__func__); }
- (BOOL)bindAndWriteData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData forInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputTensors toDevice:(nonnull MLCDevice *)device synchronous:(BOOL)synchronous { Stop(__func__); }
- (nonnull NSArray<MLCTensor *> *)sourceTensorsForLayer:(nonnull MLCLayer *)layer { Stop(__func__); }
- (nonnull NSArray<MLCTensor *> *)resultTensorsForLayer:(nonnull MLCLayer *)layer { Stop(__func__); }
@end

@implementation MLCGroupNormalizationLayer
- (NSUInteger)featureChannelCount { Stop(__func__); }
- (NSUInteger)groupCount { Stop(__func__); }
- (MLCTensor *)beta { Stop(__func__); }
- (MLCTensor *)gamma { Stop(__func__); }
- (MLCTensorParameter *)betaParameter { Stop(__func__); }
- (MLCTensorParameter *)gammaParameter { Stop(__func__); }
- (float)varianceEpsilon { Stop(__func__); }
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount groupCount:(NSUInteger)groupCount beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon { Stop(__func__); }
@end

@implementation MLCInferenceGraph
- (NSUInteger)deviceMemorySize { Stop(__func__); }
+ (nonnull instancetype)graphWithGraphObjects:(nonnull NSArray<MLCGraph *> *)graphObjects { Stop(__func__); }
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs { Stop(__func__); }
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs lossLabels:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabels lossLabelWeights:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabelWeights { Stop(__func__); }
- (BOOL)addOutputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)outputs { Stop(__func__); }
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device { Stop(__func__); }
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device inputTensors:(NSDictionary<NSString *,MLCTensor *> * _Nullable)inputTensors inputTensorsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)inputTensorsData { Stop(__func__); }
- (BOOL)linkWithGraphs:(nonnull NSArray<MLCInferenceGraph *> *)graphs { Stop(__func__); }
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
@end

@implementation MLCInstanceNormalizationLayer
- (NSUInteger)featureChannelCount { Stop(__func__); }
- (MLCTensor *)mean { Stop(__func__); }
- (MLCTensor *)variance { Stop(__func__); }
- (MLCTensor *)beta { Stop(__func__); }
- (MLCTensor *)gamma { Stop(__func__); }
- (MLCTensorParameter *)betaParameter { Stop(__func__); }
- (MLCTensorParameter *)gammaParameter { Stop(__func__); }
- (float)varianceEpsilon { Stop(__func__); }
- (float)momentum { Stop(__func__); }
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon { Stop(__func__); }
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon momentum:(float)momentum { Stop(__func__); }
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount mean:(nonnull MLCTensor *)mean variance:(nonnull MLCTensor *)variance beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon momentum:(float)momentum { Stop(__func__); }
@end

@implementation MLCLSTMDescriptor
- (NSUInteger)inputSize { Stop(__func__); }
- (NSUInteger)hiddenSize { Stop(__func__); }
- (NSUInteger)layerCount { Stop(__func__); }
- (BOOL)usesBiases { Stop(__func__); }
- (BOOL)batchFirst { Stop(__func__); }
- (BOOL)isBidirectional { Stop(__func__); }
- (BOOL)returnsSequences { Stop(__func__); }
- (float)dropout { Stop(__func__); }
- (MLCLSTMResultMode)resultMode { Stop(__func__); }
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount { Stop(__func__); }
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases isBidirectional:(BOOL)isBidirectional dropout:(float)dropout { Stop(__func__); }
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases batchFirst:(BOOL)batchFirst isBidirectional:(BOOL)isBidirectional dropout:(float)dropout { Stop(__func__); }
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases batchFirst:(BOOL)batchFirst isBidirectional:(BOOL)isBidirectional returnsSequences:(BOOL)returnsSequences dropout:(float)dropout { Stop(__func__); }
+ (nonnull instancetype)descriptorWithInputSize:(NSUInteger)inputSize hiddenSize:(NSUInteger)hiddenSize layerCount:(NSUInteger)layerCount usesBiases:(BOOL)usesBiases batchFirst:(BOOL)batchFirst isBidirectional:(BOOL)isBidirectional returnsSequences:(BOOL)returnsSequences dropout:(float)dropout resultMode:(MLCLSTMResultMode)resultMode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCLSTMLayer
- (MLCLSTMDescriptor *)descriptor { Stop(__func__); }
- (NSArray<MLCActivationDescriptor *> *)gateActivations { Stop(__func__); }
- (MLCActivationDescriptor *)outputResultActivation { Stop(__func__); }
- (NSArray<MLCTensor *> *)inputWeights { Stop(__func__); }
- (NSArray<MLCTensor *> *)hiddenWeights { Stop(__func__); }
- (NSArray<MLCTensor *> *)peepholeWeights { Stop(__func__); }
- (NSArray<MLCTensor *> *)biases { Stop(__func__); }
- (NSArray<MLCTensorParameter *> *)inputWeightsParameters { Stop(__func__); }
- (NSArray<MLCTensorParameter *> *)hiddenWeightsParameters { Stop(__func__); }
- (NSArray<MLCTensorParameter *> *)peepholeWeightsParameters { Stop(__func__); }
- (NSArray<MLCTensorParameter *> *)biasesParameters { Stop(__func__); }
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCLSTMDescriptor *)descriptor inputWeights:(nonnull NSArray<MLCTensor *> *)inputWeights hiddenWeights:(nonnull NSArray<MLCTensor *> *)hiddenWeights biases:(NSArray<MLCTensor *> * _Nullable)biases { Stop(__func__); }
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCLSTMDescriptor *)descriptor inputWeights:(nonnull NSArray<MLCTensor *> *)inputWeights hiddenWeights:(nonnull NSArray<MLCTensor *> *)hiddenWeights peepholeWeights:(NSArray<MLCTensor *> * _Nullable)peepholeWeights biases:(NSArray<MLCTensor *> * _Nullable)biases { Stop(__func__); }
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCLSTMDescriptor *)descriptor inputWeights:(nonnull NSArray<MLCTensor *> *)inputWeights hiddenWeights:(nonnull NSArray<MLCTensor *> *)hiddenWeights peepholeWeights:(NSArray<MLCTensor *> * _Nullable)peepholeWeights biases:(NSArray<MLCTensor *> * _Nullable)biases gateActivations:(nonnull NSArray<MLCActivationDescriptor *> *)gateActivations outputResultActivation:(nonnull MLCActivationDescriptor *)outputResultActivation { Stop(__func__); }
@end

@implementation MLCLayer
- (NSUInteger)layerID { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (BOOL)isDebuggingEnabled { Stop(__func__); }
- (void)setIsDebuggingEnabled:(BOOL)value { Stop(__func__); }
+ (BOOL)supportsDataType:(MLCDataType)dataType onDevice:(nonnull MLCDevice *)device { Stop(__func__); }
- (MLCDeviceType)deviceType { Stop(__func__); }
@end

@implementation MLCLayerNormalizationLayer
- (NSArray<NSNumber *> *)normalizedShape { Stop(__func__); }
- (MLCTensor *)beta { Stop(__func__); }
- (MLCTensor *)gamma { Stop(__func__); }
- (MLCTensorParameter *)betaParameter { Stop(__func__); }
- (MLCTensorParameter *)gammaParameter { Stop(__func__); }
- (float)varianceEpsilon { Stop(__func__); }
+ (instancetype _Nullable)layerWithNormalizedShape:(nonnull NSArray<NSNumber *> *)normalizedShape beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon { Stop(__func__); }
@end

@implementation MLCLossDescriptor
- (MLCLossType)lossType { Stop(__func__); }
- (MLCReductionType)reductionType { Stop(__func__); }
- (float)weight { Stop(__func__); }
- (float)labelSmoothing { Stop(__func__); }
- (NSUInteger)classCount { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (float)delta { Stop(__func__); }
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType { Stop(__func__); }
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType weight:(float)weight labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount { Stop(__func__); }
+ (nonnull instancetype)descriptorWithType:(MLCLossType)lossType reductionType:(MLCReductionType)reductionType weight:(float)weight labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount epsilon:(float)epsilon delta:(float)delta { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCLossLayer
- (MLCLossDescriptor *)descriptor { Stop(__func__); }
- (MLCTensor *)weights { Stop(__func__); }
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCLossDescriptor *)lossDescriptor { Stop(__func__); }
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCLossDescriptor *)lossDescriptor weights:(nonnull MLCTensor *)weights { Stop(__func__); }
+ (nonnull instancetype)softmaxCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)softmaxCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)categoricalCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)categoricalCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)sigmoidCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)sigmoidCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)logLossWithReductionType:(MLCReductionType)reductionType epsilon:(float)epsilon weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)logLossWithReductionType:(MLCReductionType)reductionType epsilon:(float)epsilon weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)huberLossWithReductionType:(MLCReductionType)reductionType delta:(float)delta weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)huberLossWithReductionType:(MLCReductionType)reductionType delta:(float)delta weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)meanAbsoluteErrorLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)meanAbsoluteErrorLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)meanSquaredErrorLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)meanSquaredErrorLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)hingeLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)hingeLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
+ (nonnull instancetype)cosineDistanceLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight { Stop(__func__); }
+ (nonnull instancetype)cosineDistanceLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights { Stop(__func__); }
@end

@implementation MLCMatMulDescriptor
- (float)alpha { Stop(__func__); }
- (BOOL)transposesX { Stop(__func__); }
- (BOOL)transposesY { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithAlpha:(float)alpha transposesX:(BOOL)transposesX transposesY:(BOOL)transposesY { Stop(__func__); }
+ (nonnull instancetype)descriptor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCMatMulLayer
- (MLCMatMulDescriptor *)descriptor { Stop(__func__); }
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCMatMulDescriptor *)descriptor { Stop(__func__); }
@end

@implementation MLCMultiheadAttentionDescriptor
- (NSUInteger)modelDimension { Stop(__func__); }
- (NSUInteger)keyDimension { Stop(__func__); }
- (NSUInteger)valueDimension { Stop(__func__); }
- (NSUInteger)headCount { Stop(__func__); }
- (float)dropout { Stop(__func__); }
- (BOOL)hasBiases { Stop(__func__); }
- (BOOL)hasAttentionBiases { Stop(__func__); }
- (BOOL)addsZeroAttention { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithModelDimension:(NSUInteger)modelDimension keyDimension:(NSUInteger)keyDimension valueDimension:(NSUInteger)valueDimension headCount:(NSUInteger)headCount dropout:(float)dropout hasBiases:(BOOL)hasBiases hasAttentionBiases:(BOOL)hasAttentionBiases addsZeroAttention:(BOOL)addsZeroAttention { Stop(__func__); }
+ (nonnull instancetype)descriptorWithModelDimension:(NSUInteger)modelDimension headCount:(NSUInteger)headCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCMultiheadAttentionLayer
- (MLCMultiheadAttentionDescriptor *)descriptor { Stop(__func__); }
- (NSArray<MLCTensor *> *)weights { Stop(__func__); }
- (NSArray<MLCTensor *> *)biases { Stop(__func__); }
- (NSArray<MLCTensor *> *)attentionBiases { Stop(__func__); }
- (NSArray<MLCTensorParameter *> *)weightsParameters { Stop(__func__); }
- (NSArray<MLCTensorParameter *> *)biasesParameters { Stop(__func__); }
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCMultiheadAttentionDescriptor *)descriptor weights:(nonnull NSArray<MLCTensor *> *)weights biases:(NSArray<MLCTensor *> * _Nullable)biases attentionBiases:(NSArray<MLCTensor *> * _Nullable)attentionBiases { Stop(__func__); }
@end

@implementation MLCOptimizer
- (float)learningRate { Stop(__func__); }
- (void)setLearningRate:(float)value { Stop(__func__); }
- (float)gradientRescale { Stop(__func__); }
- (BOOL)appliesGradientClipping { Stop(__func__); }
- (void)setAppliesGradientClipping:(BOOL)value { Stop(__func__); }
- (float)gradientClipMax { Stop(__func__); }
- (float)gradientClipMin { Stop(__func__); }
- (float)regularizationScale { Stop(__func__); }
- (MLCRegularizationType)regularizationType { Stop(__func__); }
- (MLCGradientClippingType)gradientClippingType { Stop(__func__); }
- (float)maximumClippingNorm { Stop(__func__); }
- (float)customGlobalNorm { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCOptimizerDescriptor
- (float)learningRate { Stop(__func__); }
- (float)gradientRescale { Stop(__func__); }
- (BOOL)appliesGradientClipping { Stop(__func__); }
- (float)gradientClipMax { Stop(__func__); }
- (float)gradientClipMin { Stop(__func__); }
- (float)regularizationScale { Stop(__func__); }
- (MLCRegularizationType)regularizationType { Stop(__func__); }
- (MLCGradientClippingType)gradientClippingType { Stop(__func__); }
- (float)maximumClippingNorm { Stop(__func__); }
- (float)customGlobalNorm { Stop(__func__); }
+ (nonnull instancetype)descriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale regularizationType:(MLCRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
+ (nonnull instancetype)descriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale appliesGradientClipping:(BOOL)appliesGradientClipping gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin regularizationType:(MLCRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
+ (nonnull instancetype)descriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale appliesGradientClipping:(BOOL)appliesGradientClipping gradientClippingType:(MLCGradientClippingType)gradientClippingType gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin maximumClippingNorm:(float)maximumClippingNorm customGlobalNorm:(float)customGlobalNorm regularizationType:(MLCRegularizationType)regularizationType regularizationScale:(float)regularizationScale { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCPaddingLayer
- (MLCPaddingType)paddingType { Stop(__func__); }
- (NSUInteger)paddingLeft { Stop(__func__); }
- (NSUInteger)paddingRight { Stop(__func__); }
- (NSUInteger)paddingTop { Stop(__func__); }
- (NSUInteger)paddingBottom { Stop(__func__); }
- (float)constantValue { Stop(__func__); }
+ (nonnull instancetype)layerWithReflectionPadding:(nonnull NSArray<NSNumber *> *)padding { Stop(__func__); }
+ (nonnull instancetype)layerWithSymmetricPadding:(nonnull NSArray<NSNumber *> *)padding { Stop(__func__); }
+ (nonnull instancetype)layerWithZeroPadding:(nonnull NSArray<NSNumber *> *)padding { Stop(__func__); }
+ (nonnull instancetype)layerWithConstantPadding:(nonnull NSArray<NSNumber *> *)padding constantValue:(float)constantValue { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCPlatform
+ (void)setRNGSeedTo:(nonnull NSNumber *)seed { Stop(__func__); }
+ (NSNumber * _Nullable)getRNGseed { Stop(__func__); }
@end

@implementation MLCPoolingDescriptor
- (MLCPoolingType)poolingType { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)strideInX { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (MLCPaddingPolicy)paddingPolicy { Stop(__func__); }
- (NSUInteger)paddingSizeInX { Stop(__func__); }
- (NSUInteger)paddingSizeInY { Stop(__func__); }
- (BOOL)countIncludesPadding { Stop(__func__); }
+ (nonnull instancetype)poolingDescriptorWithType:(MLCPoolingType)poolingType kernelSize:(NSUInteger)kernelSize stride:(NSUInteger)stride { Stop(__func__); }
+ (nonnull instancetype)maxPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)maxPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)averagePoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes countIncludesPadding:(BOOL)countIncludesPadding { Stop(__func__); }
+ (nonnull instancetype)averagePoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes countIncludesPadding:(BOOL)countIncludesPadding { Stop(__func__); }
+ (nonnull instancetype)l2NormPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
+ (nonnull instancetype)l2NormPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCPoolingLayer
- (MLCPoolingDescriptor *)descriptor { Stop(__func__); }
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCPoolingDescriptor *)descriptor { Stop(__func__); }
@end

@implementation MLCRMSPropOptimizer
- (float)momentumScale { Stop(__func__); }
- (float)alpha { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (BOOL)isCentered { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor momentumScale:(float)momentumScale alpha:(float)alpha epsilon:(float)epsilon isCentered:(BOOL)isCentered { Stop(__func__); }
@end

@implementation MLCReductionLayer
- (MLCReductionType)reductionType { Stop(__func__); }
- (NSUInteger)dimension { Stop(__func__); }
- (NSArray<NSNumber *> *)dimensions { Stop(__func__); }
+ (instancetype _Nullable)layerWithReductionType:(MLCReductionType)reductionType dimension:(NSUInteger)dimension { Stop(__func__); }
+ (instancetype _Nullable)layerWithReductionType:(MLCReductionType)reductionType dimensions:(nonnull NSArray<NSNumber *> *)dimensions { Stop(__func__); }
@end

@implementation MLCReshapeLayer
- (NSArray<NSNumber *> *)shape { Stop(__func__); }
+ (instancetype _Nullable)layerWithShape:(nonnull NSArray<NSNumber *> *)shape { Stop(__func__); }
@end

@implementation MLCSGDOptimizer
- (float)momentumScale { Stop(__func__); }
- (BOOL)usesNesterovMomentum { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor { Stop(__func__); }
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor momentumScale:(float)momentumScale usesNesterovMomentum:(BOOL)usesNesterovMomentum { Stop(__func__); }
@end

@implementation MLCScatterLayer
- (NSUInteger)dimension { Stop(__func__); }
- (MLCReductionType)reductionType { Stop(__func__); }
+ (instancetype _Nullable)layerWithDimension:(NSUInteger)dimension reductionType:(MLCReductionType)reductionType { Stop(__func__); }
@end

@implementation MLCSelectionLayer
+ (nonnull instancetype)layer { Stop(__func__); }
@end

@implementation MLCSliceLayer
- (NSArray<NSNumber *> *)start { Stop(__func__); }
- (NSArray<NSNumber *> *)end { Stop(__func__); }
- (NSArray<NSNumber *> *)stride { Stop(__func__); }
+ (instancetype _Nullable)sliceLayerWithStart:(nonnull NSArray<NSNumber *> *)start end:(nonnull NSArray<NSNumber *> *)end stride:(NSArray<NSNumber *> * _Nullable)stride { Stop(__func__); }
@end

@implementation MLCSoftmaxLayer
- (MLCSoftmaxOperation)operation { Stop(__func__); }
- (NSUInteger)dimension { Stop(__func__); }
+ (nonnull instancetype)layerWithOperation:(MLCSoftmaxOperation)operation { Stop(__func__); }
+ (nonnull instancetype)layerWithOperation:(MLCSoftmaxOperation)operation dimension:(NSUInteger)dimension { Stop(__func__); }
@end

@implementation MLCSplitLayer
- (NSUInteger)dimension { Stop(__func__); }
- (NSUInteger)splitCount { Stop(__func__); }
- (NSArray<NSNumber *> *)splitSectionLengths { Stop(__func__); }
+ (nonnull instancetype)layerWithSplitCount:(NSUInteger)splitCount dimension:(NSUInteger)dimension { Stop(__func__); }
+ (nonnull instancetype)layerWithSplitSectionLengths:(nonnull NSArray<NSNumber *> *)splitSectionLengths dimension:(NSUInteger)dimension { Stop(__func__); }
@end

@implementation MLCTensor
- (NSUInteger)tensorID { Stop(__func__); }
- (MLCTensorDescriptor *)descriptor { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (MLCDevice *)device { Stop(__func__); }
- (NSArray<MLCTensorData *> *)optimizerData { Stop(__func__); }
- (NSArray<MLCTensorOptimizerDeviceData *> *)optimizerDeviceData { Stop(__func__); }
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor { Stop(__func__); }
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor randomInitializerType:(MLCRandomInitializerType)randomInitializerType { Stop(__func__); }
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor fillWithData:(nonnull NSNumber *)fillData { Stop(__func__); }
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor data:(nonnull MLCTensorData *)data { Stop(__func__); }
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape { Stop(__func__); }
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape randomInitializerType:(MLCRandomInitializerType)randomInitializerType { Stop(__func__); }
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape randomInitializerType:(MLCRandomInitializerType)randomInitializerType dataType:(MLCDataType)dataType { Stop(__func__); }
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLCDataType)dataType { Stop(__func__); }
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape data:(nonnull MLCTensorData *)data dataType:(MLCDataType)dataType { Stop(__func__); }
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape fillWithData:(nonnull NSNumber *)fillData dataType:(MLCDataType)dataType { Stop(__func__); }
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize { Stop(__func__); }
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize fillWithData:(float)fillData dataType:(MLCDataType)dataType { Stop(__func__); }
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize randomInitializerType:(MLCRandomInitializerType)randomInitializerType { Stop(__func__); }
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(nonnull MLCTensorData *)data { Stop(__func__); }
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(nonnull MLCTensorData *)data dataType:(MLCDataType)dataType { Stop(__func__); }
+ (nonnull instancetype)tensorWithSequenceLength:(NSUInteger)sequenceLength featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize { Stop(__func__); }
+ (nonnull instancetype)tensorWithSequenceLength:(NSUInteger)sequenceLength featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize randomInitializerType:(MLCRandomInitializerType)randomInitializerType { Stop(__func__); }
+ (nonnull instancetype)tensorWithSequenceLength:(NSUInteger)sequenceLength featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(MLCTensorData * _Nullable)data { Stop(__func__); }
+ (instancetype _Nullable)tensorWithSequenceLengths:(nonnull NSArray<NSNumber *> *)sequenceLengths sortedSequences:(BOOL)sortedSequences featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize randomInitializerType:(MLCRandomInitializerType)randomInitializerType { Stop(__func__); }
+ (instancetype _Nullable)tensorWithSequenceLengths:(nonnull NSArray<NSNumber *> *)sequenceLengths sortedSequences:(BOOL)sortedSequences featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(MLCTensorData * _Nullable)data { Stop(__func__); }
- (BOOL)hasValidNumerics { Stop(__func__); }
- (BOOL)synchronizeData { Stop(__func__); }
- (BOOL)synchronizeOptimizerData { Stop(__func__); }
- (BOOL)copyDataFromDeviceMemoryToBytes:(nonnull void *)bytes length:(NSUInteger)length synchronizeWithDevice:(BOOL)synchronizeWithDevice { Stop(__func__); }
- (BOOL)bindAndWriteData:(nonnull MLCTensorData *)data toDevice:(nonnull MLCDevice *)device { Stop(__func__); }
- (BOOL)bindOptimizerData:(nonnull NSArray<MLCTensorData *> *)data deviceData:(NSArray<MLCTensorOptimizerDeviceData *> * _Nullable)deviceData { Stop(__func__); }
- (MLCTensor * _Nullable)tensorByQuantizingToType:(MLCDataType)type scale:(float)scale bias:(NSInteger)bias { Stop(__func__); }
- (MLCTensor * _Nullable)tensorByQuantizingToType:(MLCDataType)type scale:(nonnull MLCTensor *)scale bias:(nonnull MLCTensor *)bias axis:(NSInteger)axis { Stop(__func__); }
- (MLCTensor * _Nullable)tensorByDequantizingToType:(MLCDataType)type scale:(nonnull MLCTensor *)scale bias:(nonnull MLCTensor *)bias { Stop(__func__); }
- (MLCTensor * _Nullable)tensorByDequantizingToType:(MLCDataType)type scale:(nonnull MLCTensor *)scale bias:(nonnull MLCTensor *)bias axis:(NSInteger)axis { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCTensorData
- (void *)bytes { Stop(__func__); }
- (NSUInteger)length { Stop(__func__); }
+ (nonnull instancetype)dataWithBytesNoCopy:(nonnull void *)bytes length:(NSUInteger)length { Stop(__func__); }
+ (nonnull instancetype)dataWithImmutableBytesNoCopy:(nonnull const void *)bytes length:(NSUInteger)length { Stop(__func__); }
+ (nonnull instancetype)dataWithBytesNoCopy:(nonnull void *)bytes length:(NSUInteger)length deallocator:(nonnull void (^)(void * _Nonnull, NSUInteger))deallocator { Stop(__func__); }
@end

@implementation MLCTensorDescriptor
- (MLCDataType)dataType { Stop(__func__); }
- (NSUInteger)dimensionCount { Stop(__func__); }
- (NSArray<NSNumber *> *)shape { Stop(__func__); }
- (NSArray<NSNumber *> *)stride { Stop(__func__); }
- (NSUInteger)tensorAllocationSizeInBytes { Stop(__func__); }
- (NSArray<NSNumber *> *)sequenceLengths { Stop(__func__); }
- (BOOL)sortedSequences { Stop(__func__); }
- (NSArray<NSNumber *> *)batchSizePerSequenceStep { Stop(__func__); }
+ (NSUInteger)maxTensorDimensions { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLCDataType)dataType { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithShape:(nonnull NSArray<NSNumber *> *)shape sequenceLengths:(nonnull NSArray<NSNumber *> *)sequenceLengths sortedSequences:(BOOL)sortedSequences dataType:(MLCDataType)dataType { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannels batchSize:(NSUInteger)batchSize { Stop(__func__); }
+ (instancetype _Nullable)descriptorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize dataType:(MLCDataType)dataType { Stop(__func__); }
+ (instancetype _Nullable)convolutionWeightsDescriptorWithWidth:(NSUInteger)width height:(NSUInteger)height inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount dataType:(MLCDataType)dataType { Stop(__func__); }
+ (instancetype _Nullable)convolutionWeightsDescriptorWithInputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount dataType:(MLCDataType)dataType { Stop(__func__); }
+ (instancetype _Nullable)convolutionBiasesDescriptorWithFeatureChannelCount:(NSUInteger)featureChannelCount dataType:(MLCDataType)dataType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCTensorOptimizerDeviceData
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCTensorParameter
- (MLCTensor *)tensor { Stop(__func__); }
- (BOOL)isUpdatable { Stop(__func__); }
- (void)setIsUpdatable:(BOOL)value { Stop(__func__); }
+ (nonnull instancetype)parameterWithTensor:(nonnull MLCTensor *)tensor { Stop(__func__); }
+ (nonnull instancetype)parameterWithTensor:(nonnull MLCTensor *)tensor optimizerData:(NSArray<MLCTensorData *> * _Nullable)optimizerData { Stop(__func__); }
@end

@implementation MLCTrainingGraph
- (MLCOptimizer *)optimizer { Stop(__func__); }
- (NSUInteger)deviceMemorySize { Stop(__func__); }
+ (nonnull instancetype)graphWithGraphObjects:(nonnull NSArray<MLCGraph *> *)graphObjects lossLayer:(MLCLayer * _Nullable)lossLayer optimizer:(MLCOptimizer * _Nullable)optimizer { Stop(__func__); }
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs lossLabels:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabels { Stop(__func__); }
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs lossLabels:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabels lossLabelWeights:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabelWeights { Stop(__func__); }
- (BOOL)addOutputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)outputs { Stop(__func__); }
- (BOOL)stopGradientForTensors:(nonnull NSArray<MLCTensor *> *)tensors { Stop(__func__); }
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device { Stop(__func__); }
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device inputTensors:(NSDictionary<NSString *,MLCTensor *> * _Nullable)inputTensors inputTensorsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)inputTensorsData { Stop(__func__); }
- (BOOL)compileOptimizer:(nonnull MLCOptimizer *)optimizer { Stop(__func__); }
- (BOOL)linkWithGraphs:(nonnull NSArray<MLCTrainingGraph *> *)graphs { Stop(__func__); }
- (MLCTensor * _Nullable)gradientTensorForInput:(nonnull MLCTensor *)input { Stop(__func__); }
- (nonnull NSArray<MLCTensor *> *)sourceGradientTensorsForLayer:(nonnull MLCLayer *)layer { Stop(__func__); }
- (nonnull NSArray<MLCTensor *> *)resultGradientTensorsForLayer:(nonnull MLCLayer *)layer { Stop(__func__); }
- (NSData * _Nullable)gradientDataForParameter:(nonnull MLCTensor *)parameter layer:(nonnull MLCLayer *)layer { Stop(__func__); }
- (MLCTensor * _Nullable)allocateUserGradientForTensor:(nonnull MLCTensor *)tensor { Stop(__func__); }
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeForwardWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeForwardWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeGradientWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeGradientWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)executeOptimizerUpdateWithOptions:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)synchronizeUpdates { Stop(__func__); }
- (BOOL)setTrainingTensorParameters:(nonnull NSArray<MLCTensorParameter *> *)parameters { Stop(__func__); }
- (BOOL)bindOptimizerData:(nonnull NSArray<MLCTensorData *> *)data deviceData:(NSArray<MLCTensorOptimizerDeviceData *> * _Nullable)deviceData withTensor:(nonnull MLCTensor *)tensor { Stop(__func__); }
@end

@implementation MLCTransposeLayer
- (NSArray<NSNumber *> *)dimensions { Stop(__func__); }
+ (instancetype _Nullable)layerWithDimensions:(nonnull NSArray<NSNumber *> *)dimensions { Stop(__func__); }
@end

@implementation MLCUpsampleLayer
- (NSArray<NSNumber *> *)shape { Stop(__func__); }
- (MLCSampleMode)sampleMode { Stop(__func__); }
- (BOOL)alignsCorners { Stop(__func__); }
+ (instancetype _Nullable)layerWithShape:(nonnull NSArray<NSNumber *> *)shape { Stop(__func__); }
+ (instancetype _Nullable)layerWithShape:(nonnull NSArray<NSNumber *> *)shape sampleMode:(MLCSampleMode)sampleMode alignsCorners:(BOOL)alignsCorners { Stop(__func__); }
@end

@implementation MLCYOLOLossDescriptor
- (NSUInteger)anchorBoxCount { Stop(__func__); }
- (NSData *)anchorBoxes { Stop(__func__); }
- (BOOL)shouldRescore { Stop(__func__); }
- (void)setShouldRescore:(BOOL)value { Stop(__func__); }
- (float)scaleSpatialPositionLoss { Stop(__func__); }
- (void)setScaleSpatialPositionLoss:(float)value { Stop(__func__); }
- (float)scaleSpatialSizeLoss { Stop(__func__); }
- (void)setScaleSpatialSizeLoss:(float)value { Stop(__func__); }
- (float)scaleNoObjectConfidenceLoss { Stop(__func__); }
- (void)setScaleNoObjectConfidenceLoss:(float)value { Stop(__func__); }
- (float)scaleObjectConfidenceLoss { Stop(__func__); }
- (void)setScaleObjectConfidenceLoss:(float)value { Stop(__func__); }
- (float)scaleClassLoss { Stop(__func__); }
- (void)setScaleClassLoss:(float)value { Stop(__func__); }
- (float)minimumIOUForObjectPresence { Stop(__func__); }
- (void)setMinimumIOUForObjectPresence:(float)value { Stop(__func__); }
- (float)maximumIOUForObjectAbsence { Stop(__func__); }
- (void)setMaximumIOUForObjectAbsence:(float)value { Stop(__func__); }
+ (nonnull instancetype)descriptorWithAnchorBoxes:(nonnull NSData *)anchorBoxes anchorBoxCount:(NSUInteger)anchorBoxCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MLCYOLOLossLayer
- (MLCYOLOLossDescriptor *)yoloLossDescriptor { Stop(__func__); }
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCYOLOLossDescriptor *)lossDescriptor { Stop(__func__); }
@end
