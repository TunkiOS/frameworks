// Placeholder bodies for what MetalPerformanceShadersGraph declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MetalPerformanceShadersGraph/MetalPerformanceShadersGraph.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MetalPerformanceShaders\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MetalPerformanceShadersGraph: %s is not implemented\n", name);
    abort();
}


@implementation MPSGraph
- (MPSGraphOptions)options { Stop(__func__); }
- (void)setOptions:(MPSGraphOptions)value { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<MPSGraphTensor *> *)placeholderTensors { Stop(__func__); }
- (nonnull MPSGraphExecutable *)compileWithDevice:(MPSGraphDevice * _Nullable)device feeds:(nonnull MPSGraphTensorShapedTypeDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor { Stop(__func__); }
- (nonnull MPSGraphTensorDataDictionary *)runWithFeeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations { Stop(__func__); }
- (nonnull MPSGraphTensorDataDictionary *)runWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations { Stop(__func__); }
- (void)runWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary { Stop(__func__); }
- (nonnull MPSGraphTensorDataDictionary *)runAsyncWithFeeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull MPSGraphTensorDataDictionary *)runAsyncWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (void)runAsyncWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull MPSGraphTensorDataDictionary *)runAsyncWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (void)runAsyncWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull MPSGraphTensorDataDictionary *)encodeToCommandBuffer:(nonnull MPSCommandBuffer *)commandBuffer feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull MPSCommandBuffer *)commandBuffer feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull MPSGraphTensor *)reLUWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reLUGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sigmoidWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sigmoidGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)softMaxWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)softMaxGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)leakyReLUWithTensor:(MPSGraphTensor * _Nonnull)tensor alpha:(double)alpha name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)leakyReLUWithTensor:(MPSGraphTensor * _Nonnull)tensor alphaTensor:(MPSGraphTensor * _Nonnull)alphaTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)leakyReLUGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(MPSGraphTensor * _Nonnull)source alphaTensor:(MPSGraphTensor * _Nonnull)alphaTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)identityWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)exponentWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)exponentBase2WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)exponentBase10WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logarithmWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logarithmBase2WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logarithmBase10WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)squareWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)squareRootWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reciprocalSquareRootWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reverseSquareRootWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reciprocalWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)absoluteWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)absoluteSquareWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)negativeWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)signWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)signbitWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)ceilWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)floorWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)roundWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)rintWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sinWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cosWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)tanWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sinhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)coshWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)tanhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)asinWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)acosWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)atanWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)asinhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)acoshWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)atanhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)notWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)isInfiniteWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)isFiniteWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)isNaNWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)erfWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)truncateWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwiseNOTWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwisePopulationCountWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)conjugateWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)additionWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)subtractionWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)multiplicationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)divisionWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)moduloWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)powerWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)minimumWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maximumWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)minimumWithNaNPropagationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maximumWithNaNPropagationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)equalWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)notEqualWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)lessThanWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)lessThanOrEqualToWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)greaterThanWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)greaterThanOrEqualToWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logicalANDWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logicalORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logicalNANDWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logicalNORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logicalXORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)logicalXNORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)atan2WithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwiseANDWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwiseORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwiseXORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwiseLeftShiftWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bitwiseRightShiftWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)selectWithPredicateTensor:(nonnull MPSGraphTensor *)predicateTensor truePredicateTensor:(nonnull MPSGraphTensor *)truePredicateTensor falsePredicateTensor:(nonnull MPSGraphTensor *)falseSelectTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)clampWithTensor:(nonnull MPSGraphTensor *)tensor minValueTensor:(nonnull MPSGraphTensor *)minValueTensor maxValueTensor:(nonnull MPSGraphTensor *)maxValueTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)divisionNoNaNWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)floorModuloWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)realPartOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)imaginaryPartOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)complexTensorWithRealTensor:(nonnull MPSGraphTensor *)realTensor imaginaryTensor:(nonnull MPSGraphTensor *)imaginaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)planarTensorWithComplexTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSDictionary<MPSGraphTensor *,MPSGraphTensor *> *)gradientForPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor withTensors:(nonnull NSArray<MPSGraphTensor *> *)tensors name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)callSymbolName:(nonnull NSString *)symbolName inputTensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensors outputTypes:(nonnull NSArray<MPSGraphType *> *)outputTypes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)controlDependencyWithOperations:(nonnull NSArray<MPSGraphOperation *> *)operations dependentBlock:(nonnull MPSGraphControlFlowDependencyBlock)dependentBlock name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)ifWithPredicateTensor:(nonnull MPSGraphTensor *)predicateTensor thenBlock:(nonnull MPSGraphIfThenElseBlock)thenBlock elseBlock:(MPSGraphIfThenElseBlock _Nullable)elseBlock name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)whileWithInitialInputs:(nonnull NSArray<MPSGraphTensor *> *)initialInputs before:(nonnull MPSGraphWhileBeforeBlock)before after:(nonnull MPSGraphWhileAfterBlock)after name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)forLoopWithLowerBound:(nonnull MPSGraphTensor *)lowerBound upperBound:(nonnull MPSGraphTensor *)upperBound step:(nonnull MPSGraphTensor *)step initialBodyArguments:(nonnull NSArray<MPSGraphTensor *> *)initialBodyArguments body:(nonnull MPSGraphForLoopBodyBlock)body name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)forLoopWithNumberOfIterations:(nonnull MPSGraphTensor *)numberOfIterations initialBodyArguments:(nonnull NSArray<MPSGraphTensor *> *)initialBodyArguments body:(nonnull MPSGraphForLoopBodyBlock)body name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution3DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution3DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution3DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution3DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolution3DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source outputShapeTensor:(nonnull MPSGraphTensor *)outputShapeTensor forwardConvolutionDescriptor:(nonnull MPSGraphConvolution3DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolutionTranspose2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolutionTranspose2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShape descriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolutionTranspose2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolutionTranspose2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShapeTensor:(nonnull MPSGraphTensor *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolutionTranspose2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)convolutionTranspose2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)source outputShapeTensor:(nonnull MPSGraphTensor *)outputShape forwardConvolutionDescriptor:(nonnull MPSGraphConvolution2DOpDescriptor *)forwardConvolutionDescriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthwiseConvolution2DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphDepthwiseConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthwiseConvolution2DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphDepthwiseConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthwiseConvolution2DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphDepthwiseConvolution2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthwiseConvolution3DWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(MPSGraphDepthwiseConvolution3DOpDescriptor * _Nonnull)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthwiseConvolution3DDataGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient weightsTensor:(nonnull MPSGraphTensor *)weights outputShape:(MPSShape * _Nullable)outputShape descriptor:(MPSGraphDepthwiseConvolution3DOpDescriptor * _Nonnull)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthwiseConvolution3DWeightsGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradient sourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphDepthwiseConvolution3DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)fastFourierTransformWithTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)fastFourierTransformWithTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)realToHermiteanFFTWithTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)realToHermiteanFFTWithTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)HermiteanToRealFFTWithTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)HermiteanToRealFFTWithTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)gatherNDWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor batchDimensions:(NSUInteger)batchDimensions name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)gatherWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor axis:(NSUInteger)axis batchDimensions:(NSUInteger)batchDimensions name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)gatherAlongAxis:(NSInteger)axis withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)gatherAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)imToColWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphImToColOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)colToImWithSourceTensor:(nonnull MPSGraphTensor *)source outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphImToColOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bandPartWithTensor:(nonnull MPSGraphTensor *)inputTensor numLower:(NSInteger)numLower numUpper:(NSInteger)numUpper name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bandPartWithTensor:(nonnull MPSGraphTensor *)inputTensor numLowerTensor:(nonnull MPSGraphTensor *)numLowerTensor numUpperTensor:(nonnull MPSGraphTensor *)numUpperTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)softMaxCrossEntropyWithSourceTensor:(nonnull MPSGraphTensor *)sourceTensor labelsTensor:(nonnull MPSGraphTensor *)labelsTensor axis:(NSInteger)axis reductionType:(MPSGraphLossReductionType)reductionType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)softMaxCrossEntropyGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor labelsTensor:(nonnull MPSGraphTensor *)labelsTensor axis:(NSInteger)axis reductionType:(MPSGraphLossReductionType)reductionType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)inverseOfTensor:(nonnull MPSGraphTensor *)inputTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)matrixMultiplicationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)HammingDistanceWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor resultDataType:(MPSDataType)resultDataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scaledDotProductAttentionWithQueryTensor:(nonnull MPSGraphTensor *)queryTensor keyTensor:(nonnull MPSGraphTensor *)keyTensor valueTensor:(nonnull MPSGraphTensor *)valueTensor maskTensor:(MPSGraphTensor * _Nullable)maskTensor scale:(float)scale name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scaledDotProductAttentionWithQueryTensor:(nonnull MPSGraphTensor *)queryTensor keyTensor:(nonnull MPSGraphTensor *)keyTensor valueTensor:(nonnull MPSGraphTensor *)valueTensor scale:(float)scale name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scaledDotProductAttentionWithQueryTensor:(nonnull MPSGraphTensor *)queryTensor keyTensor:(nonnull MPSGraphTensor *)keyTensor valueTensor:(nonnull MPSGraphTensor *)valueTensor descriptor:(nonnull MPSGraphSDPADescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)placeholderWithShape:(MPSShape * _Nullable)shape dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)placeholderWithShape:(MPSShape * _Nullable)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)constantWithData:(nonnull NSData *)data shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull MPSGraphTensor *)constantWithScalar:(double)scalar dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull MPSGraphTensor *)constantWithScalar:(double)scalar shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull MPSGraphTensor *)constantWithRealPart:(double)realPart imaginaryPart:(double)imaginaryPart { Stop(__func__); }
- (nonnull MPSGraphTensor *)constantWithRealPart:(double)realPart imaginaryPart:(double)imaginaryPart dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull MPSGraphTensor *)constantWithRealPart:(double)realPart imaginaryPart:(double)imaginaryPart shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull MPSGraphTensor *)variableWithData:(nonnull NSData *)data shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)variableFromTensorWithTensor:(MPSGraphTensor * _Nonnull)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)readVariable:(nonnull MPSGraphTensor *)variable name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphOperation *)assignVariable:(nonnull MPSGraphTensor *)variable withValueOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)nonMaximumSuppressionWithBoxesTensor:(nonnull MPSGraphTensor *)boxesTensor scoresTensor:(nonnull MPSGraphTensor *)scoresTensor IOUThreshold:(float)IOUThreshold scoreThreshold:(float)scoreThreshold perClassSuppression:(BOOL)perClassSuppression coordinateMode:(MPSGraphNonMaximumSuppressionCoordinateMode)coordinateMode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)nonMaximumSuppressionWithBoxesTensor:(nonnull MPSGraphTensor *)boxesTensor scoresTensor:(nonnull MPSGraphTensor *)scoresTensor classIndicesTensor:(nonnull MPSGraphTensor *)classIndicesTensor IOUThreshold:(float)IOUThreshold scoreThreshold:(float)scoreThreshold perClassSuppression:(BOOL)perClassSuppression coordinateMode:(MPSGraphNonMaximumSuppressionCoordinateMode)coordinateMode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)nonZeroIndicesOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)meanOfTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)varianceOfTensor:(nonnull MPSGraphTensor *)tensor meanTensor:(nonnull MPSGraphTensor *)meanTensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)varianceOfTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)normalizationWithTensor:(nonnull MPSGraphTensor *)tensor meanTensor:(nonnull MPSGraphTensor *)mean varianceTensor:(nonnull MPSGraphTensor *)variance gammaTensor:(MPSGraphTensor * _Nullable)gamma betaTensor:(MPSGraphTensor * _Nullable)beta epsilon:(float)epsilon name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)normalizationGammaGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor meanTensor:(nonnull MPSGraphTensor *)meanTensor varianceTensor:(nonnull MPSGraphTensor *)varianceTensor reductionAxes:(nonnull NSArray<NSNumber *> *)axes epsilon:(float)epsilon name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)normalizationBetaGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor reductionAxes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)normalizationGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor meanTensor:(nonnull MPSGraphTensor *)meanTensor varianceTensor:(nonnull MPSGraphTensor *)varianceTensor gammaTensor:(MPSGraphTensor * _Nullable)gamma gammaGradientTensor:(MPSGraphTensor * _Nullable)gammaGradient betaGradientTensor:(MPSGraphTensor * _Nullable)betaGradient reductionAxes:(nonnull NSArray<NSNumber *> *)axes epsilon:(float)epsilon name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth axis:(NSUInteger)axis dataType:(MPSDataType)dataType onValue:(double)onValue offValue:(double)offValue name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth dataType:(MPSDataType)dataType onValue:(double)onValue offValue:(double)offValue name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth axis:(NSUInteger)axis dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth axis:(NSUInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)stochasticGradientDescentWithLearningRateTensor:(nonnull MPSGraphTensor *)learningRateTensor valuesTensor:(nonnull MPSGraphTensor *)valuesTensor gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphOperation *)applyStochasticGradientDescentWithLearningRateTensor:(nonnull MPSGraphTensor *)learningRateTensor variable:(nonnull MPSGraphVariableOp *)variable gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)adamWithLearningRateTensor:(nonnull MPSGraphTensor *)learningRateTensor beta1Tensor:(nonnull MPSGraphTensor *)beta1Tensor beta2Tensor:(nonnull MPSGraphTensor *)beta2Tensor epsilonTensor:(nonnull MPSGraphTensor *)epsilonTensor beta1PowerTensor:(nonnull MPSGraphTensor *)beta1PowerTensor beta2PowerTensor:(nonnull MPSGraphTensor *)beta2PowerTensor valuesTensor:(nonnull MPSGraphTensor *)valuesTensor momentumTensor:(nonnull MPSGraphTensor *)momentumTensor velocityTensor:(nonnull MPSGraphTensor *)velocityTensor maximumVelocityTensor:(MPSGraphTensor * _Nullable)maximumVelocityTensor gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)adamWithCurrentLearningRateTensor:(nonnull MPSGraphTensor *)currentLearningRateTensor beta1Tensor:(nonnull MPSGraphTensor *)beta1Tensor beta2Tensor:(nonnull MPSGraphTensor *)beta2Tensor epsilonTensor:(nonnull MPSGraphTensor *)epsilonTensor valuesTensor:(nonnull MPSGraphTensor *)valuesTensor momentumTensor:(nonnull MPSGraphTensor *)momentumTensor velocityTensor:(nonnull MPSGraphTensor *)velocityTensor maximumVelocityTensor:(MPSGraphTensor * _Nullable)maximumVelocityTensor gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling2DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)maxPooling2DReturnIndicesWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShapeTensor:(nonnull MPSGraphTensor *)outputShape descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)avgPooling2DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)avgPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling4DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)maxPooling4DReturnIndicesWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)maxPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShapeTensor:(nonnull MPSGraphTensor *)outputShape descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)avgPooling4DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)avgPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)L2NormPooling4DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)L2NormPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)quantizeTensor:(nonnull MPSGraphTensor *)tensor scale:(double)scale zeroPoint:(double)zeroPoint dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor scale:(double)scale zeroPoint:(double)zeroPoint dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)quantizeTensor:(nonnull MPSGraphTensor *)tensor scaleTensor:(nonnull MPSGraphTensor *)scaleTensor zeroPoint:(double)zeroPoint dataType:(MPSDataType)dataType axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor scaleTensor:(nonnull MPSGraphTensor *)scaleTensor zeroPoint:(double)zeroPoint dataType:(MPSDataType)dataType axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)quantizeTensor:(nonnull MPSGraphTensor *)tensor scaleTensor:(nonnull MPSGraphTensor *)scaleTensor zeroPointTensor:(nonnull MPSGraphTensor *)zeroPointTensor dataType:(MPSDataType)dataType axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor scaleTensor:(nonnull MPSGraphTensor *)scaleTensor zeroPointTensor:(nonnull MPSGraphTensor *)zeroPointTensor dataType:(MPSDataType)dataType axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor scaleTensor:(nonnull MPSGraphTensor *)scaleTensor zeroPointTensor:(nonnull MPSGraphTensor *)zeroPointTensor dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor scaleTensor:(nonnull MPSGraphTensor *)scaleTensor dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor LUTTensor:(nonnull MPSGraphTensor *)LUTTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dequantizeTensor:(nonnull MPSGraphTensor *)tensor LUTTensor:(nonnull MPSGraphTensor *)LUTTensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState stateGradient:(MPSGraphTensor * _Nullable)stateGradient inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell mask:(MPSGraphTensor * _Nullable)mask peephole:(MPSGraphTensor * _Nullable)peephole descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd stateGradient:(MPSGraphTensor * _Nullable)stateGradient cellGradient:(MPSGraphTensor * _Nullable)cellGradient inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell mask:(MPSGraphTensor * _Nullable)mask peephole:(MPSGraphTensor * _Nullable)peephole descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)GRUWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask secondaryBias:(MPSGraphTensor * _Nullable)secondaryBias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)GRUWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)GRUWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)GRUGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState outputFwd:(nonnull MPSGraphTensor *)outputFwd stateGradient:(MPSGraphTensor * _Nullable)stateGradient inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask secondaryBias:(MPSGraphTensor * _Nullable)secondaryBias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)GRUGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState outputFwd:(nonnull MPSGraphTensor *)outputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)GRUGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState outputFwd:(nonnull MPSGraphTensor *)outputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomPhiloxStateTensorWithSeed:(NSUInteger)seed name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomPhiloxStateTensorWithCounterLow:(NSUInteger)counterLow counterHigh:(NSUInteger)counterHigh key:(NSUInteger)key name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomTensorWithShape:(nonnull MPSShape *)shape descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomTensorWithShape:(nonnull MPSShape *)shape descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor seed:(NSUInteger)seed name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor seed:(NSUInteger)seed name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)randomTensorWithShape:(nonnull MPSShape *)shape descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)randomTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomUniformTensorWithShape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomUniformTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomUniformTensorWithShape:(nonnull MPSShape *)shape seed:(NSUInteger)seed name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)randomUniformTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor seed:(NSUInteger)seed name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)randomUniformTensorWithShape:(nonnull MPSShape *)shape stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)randomUniformTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dropoutTensor:(nonnull MPSGraphTensor *)tensor rate:(double)rate name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)dropoutTensor:(nonnull MPSGraphTensor *)tensor rateTensor:(nonnull MPSGraphTensor *)rate name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionSumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionSumWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMaximumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMaximumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMinimumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionMinimumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionProductWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionProductWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionArgMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionArgMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionAndWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionAndWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionOrWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reductionOrWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor size:(nonnull MPSShape *)size mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset mode:(MPSGraphResizeMode)mode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset mode:(MPSGraphResizeMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset mode:(MPSGraphResizeMode)mode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset mode:(MPSGraphResizeMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeNearestWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)resizeBilinearWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sampleGridWithSourceTensor:(nonnull MPSGraphTensor *)source coordinateTensor:(nonnull MPSGraphTensor *)coordinates layout:(MPSGraphTensorNamedDataLayout)layout normalizeCoordinates:(BOOL)normalizeCoordinates relativeCoordinates:(BOOL)relativeCoordinates alignCorners:(BOOL)alignCorners paddingMode:(MPSGraphPaddingMode)paddingMode samplingMode:(MPSGraphResizeMode)samplingMode constantValue:(double)constantValue name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sampleGridWithSourceTensor:(nonnull MPSGraphTensor *)source coordinateTensor:(nonnull MPSGraphTensor *)coordinates layout:(MPSGraphTensorNamedDataLayout)layout normalizeCoordinates:(BOOL)normalizeCoordinates relativeCoordinates:(BOOL)relativeCoordinates alignCorners:(BOOL)alignCorners paddingMode:(MPSGraphPaddingMode)paddingMode nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode constantValue:(double)constantValue name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterNDWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape batchDimensions:(NSUInteger)batchDimensions mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterNDWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape batchDimensions:(NSUInteger)batchDimensions name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterNDWithDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor batchDimensions:(NSUInteger)batchDimensions mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape axis:(NSInteger)axis mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterWithDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor axis:(NSInteger)axis mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterAlongAxis:(NSInteger)axis withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterAlongAxis:(NSInteger)axis withDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)scatterAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis descending:(BOOL)descending name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor descending:(BOOL)descending name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis descending:(BOOL)descending name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor descending:(BOOL)descending name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sparseTensorWithType:(MPSGraphSparseStorageType)sparseStorageType tensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensorArray shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sparseTensorWithDescriptor:(nonnull MPSGraphCreateSparseOpDescriptor *)sparseDescriptor tensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensorArray shape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)stencilWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphStencilOpDescriptor *)descriptor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reshapeTensor:(nonnull MPSGraphTensor *)tensor withShape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reshapeTensor:(nonnull MPSGraphTensor *)tensor withShapeTensor:(nonnull MPSGraphTensor *)shapeTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)transposeTensor:(nonnull MPSGraphTensor *)tensor dimension:(NSUInteger)dimensionIndex withDimension:(NSUInteger)dimensionIndex2 name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)transposeTensor:(nonnull MPSGraphTensor *)tensor permutation:(nonnull NSArray<NSNumber *> *)permutation name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceTensor:(nonnull MPSGraphTensor *)tensor dimension:(NSUInteger)dimensionIndex start:(NSInteger)start length:(NSInteger)length name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceTensor:(nonnull MPSGraphTensor *)tensor starts:(nonnull NSArray<NSNumber *> *)starts ends:(nonnull NSArray<NSNumber *> *)ends strides:(nonnull NSArray<NSNumber *> *)strides name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceTensor:(nonnull MPSGraphTensor *)tensor starts:(nonnull NSArray<NSNumber *> *)starts ends:(nonnull NSArray<NSNumber *> *)ends strides:(nonnull NSArray<NSNumber *> *)strides startMask:(uint32_t)startMask endMask:(uint32_t)endMask squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceTensor:(nonnull MPSGraphTensor *)tensor startTensor:(nonnull MPSGraphTensor *)startTensor endTensor:(nonnull MPSGraphTensor *)endTensor strideTensor:(nonnull MPSGraphTensor *)strideTensor startMask:(uint32_t)startMask endMask:(uint32_t)endMask squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceTensor:(nonnull MPSGraphTensor *)tensor startTensor:(nonnull MPSGraphTensor *)startTensor sizeTensor:(nonnull MPSGraphTensor *)sizeTensor squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceGradientTensor:(nonnull MPSGraphTensor *)inputGradientTensor fwdInShapeTensor:(nonnull MPSGraphTensor *)fwdInShapeTensor starts:(nonnull NSArray<NSNumber *> *)starts ends:(nonnull NSArray<NSNumber *> *)ends strides:(nonnull NSArray<NSNumber *> *)strides name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceGradientTensor:(nonnull MPSGraphTensor *)inputGradientTensor fwdInShapeTensor:(nonnull MPSGraphTensor *)fwdInShapeTensor startTensor:(nonnull MPSGraphTensor *)startTensor endTensor:(nonnull MPSGraphTensor *)endTensor strideTensor:(nonnull MPSGraphTensor *)strideTensor startMask:(uint32_t)startMask endMask:(uint32_t)endMask squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceGradientTensor:(nonnull MPSGraphTensor *)inputGradientTensor fwdInShapeTensor:(nonnull MPSGraphTensor *)fwdInShapeTensor startTensor:(nonnull MPSGraphTensor *)startTensor sizeTensor:(nonnull MPSGraphTensor *)sizeTensor squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceGradientTensor:(nonnull MPSGraphTensor *)inputGradientTensor fwdInShapeTensor:(nonnull MPSGraphTensor *)fwdInShapeTensor starts:(nonnull NSArray<NSNumber *> *)starts ends:(nonnull NSArray<NSNumber *> *)ends strides:(nonnull NSArray<NSNumber *> *)strides startMask:(uint32_t)startMask endMask:(uint32_t)endMask squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceUpdateDataTensor:(nonnull MPSGraphTensor *)dataTensor updateTensor:(nonnull MPSGraphTensor *)updateTensor startsTensor:(nonnull MPSGraphTensor *)startsTensor endsTensor:(nonnull MPSGraphTensor *)endsTensor stridesTensor:(nonnull MPSGraphTensor *)stridesTensor startMask:(uint32_t)startMask endMask:(uint32_t)endMask squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceUpdateDataTensor:(nonnull MPSGraphTensor *)dataTensor updateTensor:(nonnull MPSGraphTensor *)updateTensor starts:(nonnull NSArray<NSNumber *> *)starts ends:(nonnull NSArray<NSNumber *> *)ends strides:(nonnull NSArray<NSNumber *> *)strides startMask:(uint32_t)startMask endMask:(uint32_t)endMask squeezeMask:(uint32_t)squeezeMask name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceUpdateDataTensor:(nonnull MPSGraphTensor *)dataTensor updateTensor:(nonnull MPSGraphTensor *)updateTensor startsTensor:(nonnull MPSGraphTensor *)startsTensor endsTensor:(nonnull MPSGraphTensor *)endsTensor stridesTensor:(nonnull MPSGraphTensor *)stridesTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)sliceUpdateDataTensor:(nonnull MPSGraphTensor *)dataTensor updateTensor:(nonnull MPSGraphTensor *)updateTensor starts:(nonnull NSArray<NSNumber *> *)starts ends:(nonnull NSArray<NSNumber *> *)ends strides:(nonnull NSArray<NSNumber *> *)strides name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)concatTensor:(nonnull MPSGraphTensor *)tensor withTensor:(nonnull MPSGraphTensor *)tensor2 dimension:(NSInteger)dimensionIndex name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)concatTensors:(nonnull NSArray<MPSGraphTensor *> *)tensors dimension:(NSInteger)dimensionIndex name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)concatTensors:(nonnull NSArray<MPSGraphTensor *> *)tensors dimension:(NSInteger)dimensionIndex interleave:(BOOL)interleave name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)tileTensor:(nonnull MPSGraphTensor *)tensor withMultiplier:(nonnull MPSShape *)multiplier name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)tileGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor withMultiplier:(nonnull MPSShape *)multiplier name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)padTensor:(nonnull MPSGraphTensor *)tensor withPaddingMode:(MPSGraphPaddingMode)paddingMode leftPadding:(nonnull MPSShape *)leftPadding rightPadding:(nonnull MPSShape *)rightPadding constantValue:(double)constantValue name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)padGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor paddingMode:(MPSGraphPaddingMode)paddingMode leftPadding:(nonnull MPSShape *)leftPadding rightPadding:(nonnull MPSShape *)rightPadding name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)spaceToDepth2DTensor:(nonnull MPSGraphTensor *)tensor widthAxis:(NSUInteger)widthAxis heightAxis:(NSUInteger)heightAxis depthAxis:(NSUInteger)depthAxis blockSize:(NSUInteger)blockSize usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)spaceToDepth2DTensor:(nonnull MPSGraphTensor *)tensor widthAxisTensor:(nonnull MPSGraphTensor *)widthAxisTensor heightAxisTensor:(nonnull MPSGraphTensor *)heightAxisTensor depthAxisTensor:(nonnull MPSGraphTensor *)depthAxisTensor blockSize:(NSUInteger)blockSize usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthToSpace2DTensor:(nonnull MPSGraphTensor *)tensor widthAxis:(NSUInteger)widthAxis heightAxis:(NSUInteger)heightAxis depthAxis:(NSUInteger)depthAxis blockSize:(NSUInteger)blockSize usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)depthToSpace2DTensor:(nonnull MPSGraphTensor *)tensor widthAxisTensor:(nonnull MPSGraphTensor *)widthAxisTensor heightAxisTensor:(nonnull MPSGraphTensor *)heightAxisTensor depthAxisTensor:(nonnull MPSGraphTensor *)depthAxisTensor blockSize:(NSUInteger)blockSize usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)spaceToBatchTensor:(nonnull MPSGraphTensor *)tensor spatialAxes:(nonnull NSArray<NSNumber *> *)spatialAxes batchAxis:(NSInteger)batchAxis blockDimensions:(nonnull NSArray<NSNumber *> *)blockDimensions usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)spaceToBatchTensor:(nonnull MPSGraphTensor *)tensor spatialAxesTensor:(nonnull MPSGraphTensor *)spatialAxesTensor batchAxisTensor:(nonnull MPSGraphTensor *)batchAxisTensor blockDimensionsTensor:(nonnull MPSGraphTensor *)blockDimensionsTensor usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)batchToSpaceTensor:(nonnull MPSGraphTensor *)tensor spatialAxes:(nonnull NSArray<NSNumber *> *)spatialAxes batchAxis:(NSInteger)batchAxis blockDimensions:(nonnull NSArray<NSNumber *> *)blockDimensions usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)batchToSpaceTensor:(nonnull MPSGraphTensor *)tensor spatialAxesTensor:(nonnull MPSGraphTensor *)spatialAxesTensor batchAxisTensor:(nonnull MPSGraphTensor *)batchAxisTensor blockDimensionsTensor:(nonnull MPSGraphTensor *)blockDimensionsTensor usePixelShuffleOrder:(BOOL)usePixelShuffleOrder name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reverseTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reverseTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reverseTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)flatten2DTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)flatten2DTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)broadcastTensor:(nonnull MPSGraphTensor *)tensor toShape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)broadcastTensor:(nonnull MPSGraphTensor *)tensor toShapeTensor:(nonnull MPSGraphTensor *)shapeTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)shapeOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)castTensor:(nonnull MPSGraphTensor *)tensor toType:(MPSDataType)type name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)reinterpretCastTensor:(nonnull MPSGraphTensor *)tensor toType:(MPSDataType)type name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)stackTensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensors axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)splitTensor:(nonnull MPSGraphTensor *)tensor splitSizes:(nonnull NSArray<NSNumber *> *)splitSizes axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)splitTensor:(nonnull MPSGraphTensor *)tensor splitSizesTensor:(nonnull MPSGraphTensor *)splitSizesTensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)splitTensor:(nonnull MPSGraphTensor *)tensor numSplits:(NSUInteger)numSplits axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)squeezeTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)squeezeTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)squeezeTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)squeezeTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)expandDimsOfTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)expandDimsOfTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)expandDimsOfTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)coordinateAlongAxis:(NSInteger)axis withShape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)coordinateAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withShape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)coordinateAlongAxis:(NSInteger)axis withShapeTensor:(nonnull MPSGraphTensor *)shapeTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)coordinateAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withShapeTensor:(nonnull MPSGraphTensor *)shapeTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source k:(NSUInteger)k name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)bottomKWithSourceTensor:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensor *> *)bottomKWithSourceTensor:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source k:(NSUInteger)k name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bottomKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name { Stop(__func__); }
- (nonnull MPSGraphTensor *)bottomKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name { Stop(__func__); }
@end

@implementation MPSGraphCompilationDescriptor
- (void)disableTypeInference { Stop(__func__); }
- (void)convertLayoutToNHWC { Stop(__func__); }
- (void)disableAutoLayoutConversion { Stop(__func__); }
- (MPSGraphOptimization)optimizationLevel { Stop(__func__); }
- (void)setOptimizationLevel:(MPSGraphOptimization)value { Stop(__func__); }
- (BOOL)waitForCompilationCompletion { Stop(__func__); }
- (void)setWaitForCompilationCompletion:(BOOL)value { Stop(__func__); }
- (MPSGraphCompilationCompletionHandler)compilationCompletionHandler { Stop(__func__); }
- (void)setCompilationCompletionHandler:(MPSGraphCompilationCompletionHandler)value { Stop(__func__); }
- (dispatch_queue_t)dispatchQueue { Stop(__func__); }
- (void)setDispatchQueue:(dispatch_queue_t)value { Stop(__func__); }
- (MPSGraphOptimizationProfile)optimizationProfile { Stop(__func__); }
- (void)setOptimizationProfile:(MPSGraphOptimizationProfile)value { Stop(__func__); }
- (MPSGraphCallableMap *)callables { Stop(__func__); }
- (void)setCallables:(MPSGraphCallableMap *)value { Stop(__func__); }
- (MPSGraphReducedPrecisionFastMath)reducedPrecisionFastMath { Stop(__func__); }
- (void)setReducedPrecisionFastMath:(MPSGraphReducedPrecisionFastMath)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphConvolution2DOpDescriptor
- (NSUInteger)strideInX { Stop(__func__); }
- (void)setStrideInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (void)setStrideInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (void)setDilationRateInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (void)setDilationRateInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingLeft { Stop(__func__); }
- (void)setPaddingLeft:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingRight { Stop(__func__); }
- (void)setPaddingRight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingTop { Stop(__func__); }
- (void)setPaddingTop:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingBottom { Stop(__func__); }
- (void)setPaddingBottom:(NSUInteger)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setDataLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
- (void)setWeightsLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (void)setGroups:(NSUInteger)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY groups:(NSUInteger)groups paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY groups:(NSUInteger)groups paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphConvolution3DOpDescriptor
- (NSUInteger)strideInX { Stop(__func__); }
- (void)setStrideInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (void)setStrideInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInZ { Stop(__func__); }
- (void)setStrideInZ:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (void)setDilationRateInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (void)setDilationRateInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInZ { Stop(__func__); }
- (void)setDilationRateInZ:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingLeft { Stop(__func__); }
- (void)setPaddingLeft:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingRight { Stop(__func__); }
- (void)setPaddingRight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingTop { Stop(__func__); }
- (void)setPaddingTop:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingBottom { Stop(__func__); }
- (void)setPaddingBottom:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingFront { Stop(__func__); }
- (void)setPaddingFront:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingBack { Stop(__func__); }
- (void)setPaddingBack:(NSUInteger)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setDataLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
- (void)setWeightsLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
- (NSUInteger)groups { Stop(__func__); }
- (void)setGroups:(NSUInteger)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY strideInZ:(NSUInteger)strideInZ dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY dilationRateInZ:(NSUInteger)dilationRateInZ groups:(NSUInteger)groups paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingFront:(NSUInteger)paddingFront paddingBack:(NSUInteger)paddingBack paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY strideInZ:(NSUInteger)strideInZ dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY dilationRateInZ:(NSUInteger)dilationRateInZ groups:(NSUInteger)groups paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingFront:(NSUInteger)paddingFront paddingBack:(NSUInteger)paddingBack { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphCreateSparseOpDescriptor
- (MPSGraphSparseStorageType)sparseStorageType { Stop(__func__); }
- (void)setSparseStorageType:(MPSGraphSparseStorageType)value { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (void)setDataType:(MPSDataType)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithStorageType:(MPSGraphSparseStorageType)sparseStorageType dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphDepthwiseConvolution2DOpDescriptor
- (NSUInteger)strideInX { Stop(__func__); }
- (void)setStrideInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (void)setStrideInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (void)setDilationRateInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (void)setDilationRateInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingLeft { Stop(__func__); }
- (void)setPaddingLeft:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingRight { Stop(__func__); }
- (void)setPaddingRight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingTop { Stop(__func__); }
- (void)setPaddingTop:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingBottom { Stop(__func__); }
- (void)setPaddingBottom:(NSUInteger)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setDataLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
- (void)setWeightsLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithStrideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
+ (nullable instancetype)descriptorWithDataLayout:(MPSGraphTensorNamedDataLayout)dataLayout weightsLayout:(MPSGraphTensorNamedDataLayout)weightsLayout { Stop(__func__); }
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphDepthwiseConvolution3DOpDescriptor
- (NSArray<NSNumber *> *)strides { Stop(__func__); }
- (void)setStrides:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)dilationRates { Stop(__func__); }
- (void)setDilationRates:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)paddingValues { Stop(__func__); }
- (void)setPaddingValues:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (NSInteger)channelDimensionIndex { Stop(__func__); }
- (void)setChannelDimensionIndex:(NSInteger)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithStrides:(NSArray<NSNumber *> * _Nonnull)strides dilationRates:(NSArray<NSNumber *> * _Nonnull)dilationRates paddingValues:(NSArray<NSNumber *> * _Nonnull)paddingValues paddingStyle:(MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
+ (nullable instancetype)descriptorWithPaddingStyle:(MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphDevice
- (MPSGraphDeviceType)type { Stop(__func__); }
- (id<MTLDevice>)metalDevice { Stop(__func__); }
+ (nonnull instancetype)deviceWithMTLDevice:(nonnull id<MTLDevice>)metalDevice { Stop(__func__); }
@end

@implementation MPSGraphExecutable
- (MPSGraphOptions)options { Stop(__func__); }
- (void)setOptions:(MPSGraphOptions)value { Stop(__func__); }
- (NSArray<MPSGraphTensor *> *)feedTensors { Stop(__func__); }
- (NSArray<MPSGraphTensor *> *)targetTensors { Stop(__func__); }
- (void)specializeWithDevice:(MPSGraphDevice * _Nullable)device inputTypes:(nonnull NSArray<MPSGraphType *> *)inputTypes compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor { Stop(__func__); }
- (NSArray<MPSGraphShapedType *> * _Nullable)getOutputTypesWithDevice:(MPSGraphDevice * _Nullable)device inputTypes:(nonnull NSArray<MPSGraphType *> *)inputTypes compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensorData *> *)runWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensorData *> *)runAsyncWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensorData *> *)runWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensorData *> *)runAsyncWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (nonnull NSArray<MPSGraphTensorData *> *)encodeToCommandBuffer:(nonnull MPSCommandBuffer *)commandBuffer inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor { Stop(__func__); }
- (void)serializeToMPSGraphPackageAtURL:(nonnull NSURL *)url descriptor:(MPSGraphExecutableSerializationDescriptor * _Nullable)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithMPSGraphPackageAtURL:(nonnull NSURL *)mpsgraphPackageURL compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithCoreMLPackageAtURL:(nonnull NSURL *)coreMLPackageURL compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor { Stop(__func__); }
@end

@implementation MPSGraphExecutableExecutionDescriptor
- (MPSGraphExecutableScheduledHandler)scheduledHandler { Stop(__func__); }
- (void)setScheduledHandler:(MPSGraphExecutableScheduledHandler)value { Stop(__func__); }
- (MPSGraphExecutableCompletionHandler)completionHandler { Stop(__func__); }
- (void)setCompletionHandler:(MPSGraphExecutableCompletionHandler)value { Stop(__func__); }
- (BOOL)waitUntilCompleted { Stop(__func__); }
- (void)setWaitUntilCompleted:(BOOL)value { Stop(__func__); }
- (void)waitForEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value { Stop(__func__); }
- (void)signalEvent:(nonnull id<MTLSharedEvent>)event atExecutionEvent:(MPSGraphExecutionStage)executionStage value:(uint64_t)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphExecutableSerializationDescriptor
- (BOOL)append { Stop(__func__); }
- (void)setAppend:(BOOL)value { Stop(__func__); }
- (MPSGraphDeploymentPlatform)deploymentPlatform { Stop(__func__); }
- (void)setDeploymentPlatform:(MPSGraphDeploymentPlatform)value { Stop(__func__); }
- (NSString *)minimumDeploymentTarget { Stop(__func__); }
- (void)setMinimumDeploymentTarget:(NSString *)value { Stop(__func__); }
@end

@implementation MPSGraphExecutionDescriptor
- (MPSGraphScheduledHandler)scheduledHandler { Stop(__func__); }
- (void)setScheduledHandler:(MPSGraphScheduledHandler)value { Stop(__func__); }
- (MPSGraphCompletionHandler)completionHandler { Stop(__func__); }
- (void)setCompletionHandler:(MPSGraphCompletionHandler)value { Stop(__func__); }
- (BOOL)waitUntilCompleted { Stop(__func__); }
- (void)setWaitUntilCompleted:(BOOL)value { Stop(__func__); }
- (MPSGraphCompilationDescriptor *)compilationDescriptor { Stop(__func__); }
- (void)setCompilationDescriptor:(MPSGraphCompilationDescriptor *)value { Stop(__func__); }
- (void)waitForEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value { Stop(__func__); }
- (void)signalEvent:(nonnull id<MTLSharedEvent>)event atExecutionEvent:(MPSGraphExecutionStage)executionStage value:(uint64_t)value { Stop(__func__); }
@end

@implementation MPSGraphFFTDescriptor
- (BOOL)inverse { Stop(__func__); }
- (void)setInverse:(BOOL)value { Stop(__func__); }
- (MPSGraphFFTScalingMode)scalingMode { Stop(__func__); }
- (void)setScalingMode:(MPSGraphFFTScalingMode)value { Stop(__func__); }
- (BOOL)roundToOddHermitean { Stop(__func__); }
- (void)setRoundToOddHermitean:(BOOL)value { Stop(__func__); }
+ (nullable instancetype)descriptor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphGRUDescriptor
- (BOOL)reverse { Stop(__func__); }
- (void)setReverse:(BOOL)value { Stop(__func__); }
- (BOOL)bidirectional { Stop(__func__); }
- (void)setBidirectional:(BOOL)value { Stop(__func__); }
- (BOOL)training { Stop(__func__); }
- (void)setTraining:(BOOL)value { Stop(__func__); }
- (BOOL)resetGateFirst { Stop(__func__); }
- (void)setResetGateFirst:(BOOL)value { Stop(__func__); }
- (BOOL)resetAfter { Stop(__func__); }
- (void)setResetAfter:(BOOL)value { Stop(__func__); }
- (BOOL)flipZ { Stop(__func__); }
- (void)setFlipZ:(BOOL)value { Stop(__func__); }
- (MPSGraphRNNActivation)updateGateActivation { Stop(__func__); }
- (void)setUpdateGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
- (MPSGraphRNNActivation)resetGateActivation { Stop(__func__); }
- (void)setResetGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
- (MPSGraphRNNActivation)outputGateActivation { Stop(__func__); }
- (void)setOutputGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
+ (nullable instancetype)descriptor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphImToColOpDescriptor
- (NSUInteger)kernelWidth { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInX { Stop(__func__); }
- (void)setStrideInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (void)setStrideInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (void)setDilationRateInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (void)setDilationRateInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingLeft { Stop(__func__); }
- (void)setPaddingLeft:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingRight { Stop(__func__); }
- (void)setPaddingRight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingTop { Stop(__func__); }
- (void)setPaddingTop:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingBottom { Stop(__func__); }
- (void)setPaddingBottom:(NSUInteger)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setDataLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
+ (nullable instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphLSTMDescriptor
- (BOOL)reverse { Stop(__func__); }
- (void)setReverse:(BOOL)value { Stop(__func__); }
- (BOOL)bidirectional { Stop(__func__); }
- (void)setBidirectional:(BOOL)value { Stop(__func__); }
- (BOOL)produceCell { Stop(__func__); }
- (void)setProduceCell:(BOOL)value { Stop(__func__); }
- (BOOL)training { Stop(__func__); }
- (void)setTraining:(BOOL)value { Stop(__func__); }
- (BOOL)forgetGateLast { Stop(__func__); }
- (void)setForgetGateLast:(BOOL)value { Stop(__func__); }
- (MPSGraphRNNActivation)inputGateActivation { Stop(__func__); }
- (void)setInputGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
- (MPSGraphRNNActivation)forgetGateActivation { Stop(__func__); }
- (void)setForgetGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
- (MPSGraphRNNActivation)cellGateActivation { Stop(__func__); }
- (void)setCellGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
- (MPSGraphRNNActivation)outputGateActivation { Stop(__func__); }
- (void)setOutputGateActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
- (MPSGraphRNNActivation)activation { Stop(__func__); }
- (void)setActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
+ (nullable instancetype)descriptor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphObject
@end

@implementation MPSGraphOperation
- (NSArray<MPSGraphTensor *> *)inputTensors { Stop(__func__); }
- (NSArray<MPSGraphTensor *> *)outputTensors { Stop(__func__); }
- (NSArray<MPSGraphOperation *> *)controlDependencies { Stop(__func__); }
- (MPSGraph *)graph { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphPooling2DOpDescriptor
- (NSUInteger)kernelWidth { Stop(__func__); }
- (void)setKernelWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (void)setKernelHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInX { Stop(__func__); }
- (void)setStrideInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)strideInY { Stop(__func__); }
- (void)setStrideInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInX { Stop(__func__); }
- (void)setDilationRateInX:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)dilationRateInY { Stop(__func__); }
- (void)setDilationRateInY:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingLeft { Stop(__func__); }
- (void)setPaddingLeft:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingRight { Stop(__func__); }
- (void)setPaddingRight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingTop { Stop(__func__); }
- (void)setPaddingTop:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)paddingBottom { Stop(__func__); }
- (void)setPaddingBottom:(NSUInteger)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setDataLayout:(MPSGraphTensorNamedDataLayout)value { Stop(__func__); }
- (MPSGraphPoolingReturnIndicesMode)returnIndicesMode { Stop(__func__); }
- (void)setReturnIndicesMode:(MPSGraphPoolingReturnIndicesMode)value { Stop(__func__); }
- (MPSDataType)returnIndicesDataType { Stop(__func__); }
- (void)setReturnIndicesDataType:(MPSDataType)value { Stop(__func__); }
- (BOOL)ceilMode { Stop(__func__); }
- (void)setCeilMode:(BOOL)value { Stop(__func__); }
- (BOOL)includeZeroPadToAverage { Stop(__func__); }
- (void)setIncludeZeroPadToAverage:(BOOL)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
+ (nullable instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout { Stop(__func__); }
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphPooling4DOpDescriptor
- (NSArray<NSNumber *> *)kernelSizes { Stop(__func__); }
- (void)setKernelSizes:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)strides { Stop(__func__); }
- (void)setStrides:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)dilationRates { Stop(__func__); }
- (void)setDilationRates:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)paddingValues { Stop(__func__); }
- (void)setPaddingValues:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (BOOL)ceilMode { Stop(__func__); }
- (void)setCeilMode:(BOOL)value { Stop(__func__); }
- (BOOL)includeZeroPadToAverage { Stop(__func__); }
- (void)setIncludeZeroPadToAverage:(BOOL)value { Stop(__func__); }
- (MPSGraphPoolingReturnIndicesMode)returnIndicesMode { Stop(__func__); }
- (void)setReturnIndicesMode:(MPSGraphPoolingReturnIndicesMode)value { Stop(__func__); }
- (MPSDataType)returnIndicesDataType { Stop(__func__); }
- (void)setReturnIndicesDataType:(MPSDataType)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithKernelSizes:(NSArray<NSNumber *> * _Nonnull)kernelSizes strides:(NSArray<NSNumber *> * _Nonnull)strides dilationRates:(NSArray<NSNumber *> * _Nonnull)dilationRates paddingValues:(NSArray<NSNumber *> * _Nonnull)paddingValues paddingStyle:(MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
+ (nullable instancetype)descriptorWithKernelSizes:(NSArray<NSNumber *> * _Nonnull)kernelSizes paddingStyle:(MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphRandomOpDescriptor
- (MPSGraphRandomDistribution)distribution { Stop(__func__); }
- (void)setDistribution:(MPSGraphRandomDistribution)value { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (void)setDataType:(MPSDataType)value { Stop(__func__); }
- (float)min { Stop(__func__); }
- (void)setMin:(float)value { Stop(__func__); }
- (float)max { Stop(__func__); }
- (void)setMax:(float)value { Stop(__func__); }
- (NSInteger)minInteger { Stop(__func__); }
- (void)setMinInteger:(NSInteger)value { Stop(__func__); }
- (NSInteger)maxInteger { Stop(__func__); }
- (void)setMaxInteger:(NSInteger)value { Stop(__func__); }
- (float)mean { Stop(__func__); }
- (void)setMean:(float)value { Stop(__func__); }
- (float)standardDeviation { Stop(__func__); }
- (void)setStandardDeviation:(float)value { Stop(__func__); }
- (MPSGraphRandomNormalSamplingMethod)samplingMethod { Stop(__func__); }
- (void)setSamplingMethod:(MPSGraphRandomNormalSamplingMethod)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithDistribution:(MPSGraphRandomDistribution)distribution dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphSDPADescriptor
- (float)scale { Stop(__func__); }
- (void)setScale:(float)value { Stop(__func__); }
- (MPSGraphTensor *)maskTensor { Stop(__func__); }
- (void)setMaskTensor:(MPSGraphTensor *)value { Stop(__func__); }
- (BOOL)isCausal { Stop(__func__); }
- (void)setIsCausal:(BOOL)value { Stop(__func__); }
- (MPSGraphTensor *)sinksTensor { Stop(__func__); }
- (void)setSinksTensor:(MPSGraphTensor *)value { Stop(__func__); }
+ (nonnull instancetype)descriptorWithScale:(float)scale { Stop(__func__); }
@end

@implementation MPSGraphShapedType
- (MPSShape *)shape { Stop(__func__); }
- (void)setShape:(MPSShape *)value { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (void)setDataType:(MPSDataType)value { Stop(__func__); }
- (nonnull instancetype)initWithShape:(MPSShape * _Nullable)shape dataType:(MPSDataType)dataType { Stop(__func__); }
- (BOOL)isEqualTo:(MPSGraphShapedType * _Nullable)object { Stop(__func__); }
@end

@implementation MPSGraphSingleGateRNNDescriptor
- (BOOL)reverse { Stop(__func__); }
- (void)setReverse:(BOOL)value { Stop(__func__); }
- (BOOL)bidirectional { Stop(__func__); }
- (void)setBidirectional:(BOOL)value { Stop(__func__); }
- (BOOL)training { Stop(__func__); }
- (void)setTraining:(BOOL)value { Stop(__func__); }
- (MPSGraphRNNActivation)activation { Stop(__func__); }
- (void)setActivation:(MPSGraphRNNActivation)value { Stop(__func__); }
+ (nullable instancetype)descriptor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphStencilOpDescriptor
- (MPSGraphReductionMode)reductionMode { Stop(__func__); }
- (void)setReductionMode:(MPSGraphReductionMode)value { Stop(__func__); }
- (MPSShape *)offsets { Stop(__func__); }
- (void)setOffsets:(MPSShape *)value { Stop(__func__); }
- (MPSShape *)strides { Stop(__func__); }
- (void)setStrides:(MPSShape *)value { Stop(__func__); }
- (MPSShape *)dilationRates { Stop(__func__); }
- (void)setDilationRates:(MPSShape *)value { Stop(__func__); }
- (MPSShape *)explicitPadding { Stop(__func__); }
- (void)setExplicitPadding:(MPSShape *)value { Stop(__func__); }
- (MPSGraphPaddingMode)boundaryMode { Stop(__func__); }
- (void)setBoundaryMode:(MPSGraphPaddingMode)value { Stop(__func__); }
- (MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (void)setPaddingStyle:(MPSGraphPaddingStyle)value { Stop(__func__); }
- (float)paddingConstant { Stop(__func__); }
- (void)setPaddingConstant:(float)value { Stop(__func__); }
+ (nullable instancetype)descriptorWithReductionMode:(MPSGraphReductionMode)reductionMode offsets:(nonnull MPSShape *)offsets strides:(nonnull MPSShape *)strides dilationRates:(nonnull MPSShape *)dilationRates explicitPadding:(nonnull MPSShape *)explicitPadding boundaryMode:(MPSGraphPaddingMode)boundaryMode paddingStyle:(MPSGraphPaddingStyle)paddingStyle paddingConstant:(float)paddingConstant { Stop(__func__); }
+ (nullable instancetype)descriptorWithOffsets:(nonnull MPSShape *)offsets explicitPadding:(nonnull MPSShape *)explicitPadding { Stop(__func__); }
+ (nullable instancetype)descriptorWithExplicitPadding:(nonnull MPSShape *)explicitPadding { Stop(__func__); }
+ (nullable instancetype)descriptorWithPaddingStyle:(MPSGraphPaddingStyle)paddingStyle { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphTensor
- (MPSShape *)shape { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (MPSGraphOperation *)operation { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphTensorData
- (MPSShape *)shape { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (MPSGraphDevice *)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull MPSGraphDevice *)device data:(nonnull NSData *)data shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull instancetype)initWithMTLBuffer:(nonnull id<MTLBuffer>)buffer shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType { Stop(__func__); }
- (nonnull instancetype)initWithMTLBuffer:(nonnull id<MTLBuffer>)buffer shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType rowBytes:(NSUInteger)rowBytes { Stop(__func__); }
- (nonnull instancetype)initWithMPSMatrix:(nonnull MPSMatrix *)matrix { Stop(__func__); }
- (nonnull instancetype)initWithMPSMatrix:(nonnull MPSMatrix *)matrix rank:(NSUInteger)rank { Stop(__func__); }
- (nonnull instancetype)initWithMPSVector:(nonnull MPSVector *)vector { Stop(__func__); }
- (nonnull instancetype)initWithMPSVector:(nonnull MPSVector *)vector rank:(NSUInteger)rank { Stop(__func__); }
- (nonnull instancetype)initWithMPSNDArray:(nonnull MPSNDArray *)ndarray { Stop(__func__); }
- (nonnull instancetype)initWithMPSImageBatch:(nonnull MPSImageBatch *)imageBatch { Stop(__func__); }
- (nonnull instancetype)initWithMTLTensor:(nonnull id<MTLTensor>)tensor { Stop(__func__); }
- (nonnull MPSNDArray *)mpsndarray { Stop(__func__); }
@end

@implementation MPSGraphType
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSGraphVariableOp
- (MPSShape *)shape { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
@end
