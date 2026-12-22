#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCTensor;
@class MLCTensorParameter;
@class MLCLayer;
@class MLCDevice;
@class MLCOptimizer;
@class MLCGraph;
@class MLCTensorData;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCTrainingGraph : MLCGraph
@property (readonly, retain, nonatomic, nullable) MLCOptimizer *optimizer;
@property (readonly, nonatomic) NSUInteger deviceMemorySize;
+ (nonnull instancetype)graphWithGraphObjects:(nonnull NSArray<MLCGraph *> *)graphObjects lossLayer:(MLCLayer * _Nullable)lossLayer optimizer:(MLCOptimizer * _Nullable)optimizer;
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs lossLabels:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabels;
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs lossLabels:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabels lossLabelWeights:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabelWeights;
- (BOOL)addOutputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)outputs;
- (BOOL)stopGradientForTensors:(nonnull NSArray<MLCTensor *> *)tensors;
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device;
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device inputTensors:(NSDictionary<NSString *,MLCTensor *> * _Nullable)inputTensors inputTensorsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)inputTensorsData API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
- (BOOL)compileOptimizer:(nonnull MLCOptimizer *)optimizer;
- (BOOL)linkWithGraphs:(nonnull NSArray<MLCTrainingGraph *> *)graphs;
- (MLCTensor * _Nullable)gradientTensorForInput:(nonnull MLCTensor *)input;
- (nonnull NSArray<MLCTensor *> *)sourceGradientTensorsForLayer:(nonnull MLCLayer *)layer;
- (nonnull NSArray<MLCTensor *> *)resultGradientTensorsForLayer:(nonnull MLCLayer *)layer;
- (NSData * _Nullable)gradientDataForParameter:(nonnull MLCTensor *)parameter layer:(nonnull MLCLayer *)layer;
- (MLCTensor * _Nullable)allocateUserGradientForTensor:(nonnull MLCTensor *)tensor;
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("execute(inputsData:lossLabelsData:lossLabelWeightsData:batchSize:options:completionHandler:)")));
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("execute(inputsData:lossLabelsData:lossLabelWeightsData:outputsData:batchSize:options:completionHandler:)")));
- (BOOL)executeForwardWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("executeForward(batchSize:options:completionHandler:)")));
- (BOOL)executeForwardWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("executeForward(batchSize:options:outputsData:completionHandler:)")));
- (BOOL)executeGradientWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("executeGradient(batchSize:options:completionHandler:)")));
- (BOOL)executeGradientWithBatchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("executeGradient(batchSize:options:outputsData:completionHandler:)")));
- (BOOL)executeOptimizerUpdateWithOptions:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("executeOptimizerUpdate(options:completionHandler:)")));
- (void)synchronizeUpdates;
- (BOOL)setTrainingTensorParameters:(nonnull NSArray<MLCTensorParameter *> *)parameters __attribute__((swift_name("setTrainingTensorParameters(_:)")));
- (BOOL)bindOptimizerData:(nonnull NSArray<MLCTensorData *> *)data deviceData:(NSArray<MLCTensorOptimizerDeviceData *> * _Nullable)deviceData withTensor:(nonnull MLCTensor *)tensor;
@end

#ifdef __cplusplus
}
#endif
