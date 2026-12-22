#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCTensor;
@class MLCLayer;
@class MLCDevice;
@class MLCTensorData;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCInferenceGraph : MLCGraph
@property (readonly, nonatomic) NSUInteger deviceMemorySize;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)graphWithGraphObjects:(nonnull NSArray<MLCGraph *> *)graphObjects;
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs;
- (BOOL)addInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputs lossLabels:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabels lossLabelWeights:(NSDictionary<NSString *,MLCTensor *> * _Nullable)lossLabelWeights;
- (BOOL)addOutputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)outputs;
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device;
- (BOOL)compileWithOptions:(MLCGraphCompilationOptions)options device:(nonnull MLCDevice *)device inputTensors:(NSDictionary<NSString *,MLCTensor *> * _Nullable)inputTensors inputTensorsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)inputTensorsData API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
- (BOOL)linkWithGraphs:(nonnull NSArray<MLCInferenceGraph *> *)graphs __attribute__((swift_name("link(with:)")));
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("execute(inputsData:batchSize:options:completionHandler:)")));
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("execute(inputsData:outputsData:batchSize:options:completionHandler:)")));
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("execute(inputsData:lossLabelsData:lossLabelWeightsData:batchSize:options:completionHandler:)")));
- (BOOL)executeWithInputsData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData lossLabelsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelsData lossLabelWeightsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)lossLabelWeightsData outputsData:(NSDictionary<NSString *,MLCTensorData *> * _Nullable)outputsData batchSize:(NSUInteger)batchSize options:(MLCExecutionOptions)options completionHandler:(MLCGraphCompletionHandler _Nullable)completionHandler __attribute__((swift_name("execute(inputsData:lossLabelsData:lossLabelWeightsData:outputsData:batchSize:options:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
