#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraphCore.h>
#import <MetalPerformanceShadersGraph/MPSGraphDevice.h>
#import <MetalPerformanceShadersGraph/MPSGraphTensor.h>
#import <MetalPerformanceShadersGraph/MPSGraphTensorData.h>
#import <MetalPerformanceShadersGraph/MPSGraphOperation.h>

@class MPSGraphExecutable;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphOptions : uint64_t;
typedef enum MPSGraphOptions MPSGraphOptions;

enum MPSGraphOptions : uint64_t {
    MPSGraphOptionsNone API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("none"))) = 0,
    MPSGraphOptionsSynchronizeResults API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphOptionsVerbose API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 2L,
    MPSGraphOptionsDefault API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = MPSGraphOptionsSynchronizeResults
};
enum __attribute__((enum_extensibility(open))) MPSGraphOptimization : uint64_t;
typedef enum MPSGraphOptimization MPSGraphOptimization;

enum MPSGraphOptimization : uint64_t {
    MPSGraphOptimizationLevel0 API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("level0"))) = 0,
    MPSGraphOptimizationLevel1 API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 1L
};
enum __attribute__((enum_extensibility(open))) MPSGraphOptimizationProfile : uint64_t;
typedef enum MPSGraphOptimizationProfile MPSGraphOptimizationProfile;

enum MPSGraphOptimizationProfile : uint64_t {
    MPSGraphOptimizationProfilePerformance API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("performance"))) = 0,
    MPSGraphOptimizationProfilePowerEfficiency API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 1L
};
enum __attribute__((enum_extensibility(open))) MPSGraphExecutionStage : uint64_t;
typedef enum MPSGraphExecutionStage MPSGraphExecutionStage;

enum MPSGraphExecutionStage : uint64_t {
    MPSGraphExecutionStageCompleted API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("completed"))) = 0L
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSGraphReducedPrecisionFastMath : NSUInteger;
typedef enum MPSGraphReducedPrecisionFastMath MPSGraphReducedPrecisionFastMath;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MPSGraphReducedPrecisionFastMath : NSUInteger {
    MPSGraphReducedPrecisionFastMathNone __attribute__((swift_name("none"))) = 0,
    MPSGraphReducedPrecisionFastMathAllowFP16Conv2DWinogradTransformIntermediate = 1 << 1,
    MPSGraphReducedPrecisionFastMathAllowConvertingOperandsFromFP32ToFP19 = 1 << 2,
    MPSGraphReducedPrecisionFastMathAllowFP16Intermediates = MPSGraphReducedPrecisionFastMathAllowFP16Conv2DWinogradTransformIntermediate,
    MPSGraphReducedPrecisionFastMathDefault = MPSGraphReducedPrecisionFastMathNone
};
typedef NSDictionary<MPSGraphTensor *,MPSGraphTensorData *> MPSGraphTensorDataDictionary API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
typedef NSDictionary<MPSGraphTensor *,MPSGraphShapedType *> MPSGraphTensorShapedTypeDictionary API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
typedef void (^MPSGraphCompletionHandler)(MPSGraphTensorDataDictionary * _Nonnull __strong, NSError * _Nullable);
typedef void (^MPSGraphScheduledHandler)(MPSGraphTensorDataDictionary * _Nonnull __strong, NSError * _Nullable);
typedef void (^MPSGraphCompilationCompletionHandler)(MPSGraphExecutable * _Nonnull __strong, NSError * _Nullable);
typedef NSDictionary<NSString *,MPSGraphExecutable *> MPSGraphCallableMap API_AVAILABLE(macos(14.1), ios(17.1), tvos(17.1));

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphCompilationDescriptor : MPSGraphObject <NSCopying>
- (void)disableTypeInference;
- (void)convertLayoutToNHWC API_DEPRECATED("No longer supported.", macos(26.4, 27.0), ios(26.4, 27.0), tvos(26.4, 27.0));
- (void)disableAutoLayoutConversion API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0));
@property (readwrite, nonatomic) MPSGraphOptimization optimizationLevel API_AVAILABLE(ios(15.4), macos(12.3), tvos(15.4));
@property (readwrite, nonatomic) BOOL waitForCompilationCompletion API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readwrite, atomic) MPSGraphCompilationCompletionHandler _Nonnull compilationCompletionHandler API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readwrite, retain, atomic) dispatch_queue_t _Nonnull dispatchQueue API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readwrite, nonatomic) MPSGraphOptimizationProfile optimizationProfile API_DEPRECATED("No longer supported.", ios(15.4, 17.0), macos(12.3, 14.0), tvos(15.4, 17.0));
@property (readwrite, atomic, nullable) MPSGraphCallableMap *callables API_AVAILABLE(ios(17.1), macos(14.1), tvos(17.1));
@property (readwrite, atomic) MPSGraphReducedPrecisionFastMath reducedPrecisionFastMath API_AVAILABLE(ios(26.0), macos(26.0));
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphExecutionDescriptor : MPSGraphObject
@property (readwrite, atomic) MPSGraphScheduledHandler _Nonnull scheduledHandler;
@property (readwrite, atomic) MPSGraphCompletionHandler _Nonnull completionHandler;
@property (readwrite, atomic) BOOL waitUntilCompleted;
@property (readwrite, copy, atomic, nullable) MPSGraphCompilationDescriptor *compilationDescriptor API_AVAILABLE(ios(15.4), macos(12.3), tvos(15.4));
- (void)waitForEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (void)signalEvent:(nonnull id<MTLSharedEvent>)event atExecutionEvent:(MPSGraphExecutionStage)executionStage value:(uint64_t)value API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraph : MPSGraphObject
@property (readwrite, atomic) MPSGraphOptions options;
+ (nonnull instancetype)new;
- (nonnull instancetype)init;
@property (readonly, nonatomic, nonnull) NSArray<MPSGraphTensor *> *placeholderTensors;
- (nonnull MPSGraphExecutable *)compileWithDevice:(MPSGraphDevice * _Nullable)device feeds:(nonnull MPSGraphTensorShapedTypeDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensorDataDictionary *)runWithFeeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations __attribute__((swift_name("run(feeds:targetTensors:targetOperations:)")));
- (nonnull MPSGraphTensorDataDictionary *)runWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations __attribute__((swift_name("run(with:feeds:targetTensors:targetOperations:)")));
- (void)runWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary __attribute__((swift_name("run(with:feeds:targetOperations:resultsDictionary:)")));
- (nonnull MPSGraphTensorDataDictionary *)runAsyncWithFeeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(feeds:targetTensors:targetOperations:executionDescriptor:)")));
- (nonnull MPSGraphTensorDataDictionary *)runAsyncWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(with:feeds:targetTensors:targetOperations:executionDescriptor:)")));
- (void)runAsyncWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(with:feeds:targetOperations:resultsDictionary:executionDescriptor:)")));
- (nonnull MPSGraphTensorDataDictionary *)runAsyncWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(on:feeds:targetTensors:targetOperations:executionDescriptor:)"))) API_AVAILABLE(macos(27.0), ios(27.0));
- (void)runAsyncWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(on:feeds:targetOperations:resultsDictionary:executionDescriptor:)"))) API_AVAILABLE(macos(27.0), ios(27.0));
- (nonnull MPSGraphTensorDataDictionary *)encodeToCommandBuffer:(nonnull MPSCommandBuffer *)commandBuffer feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetTensors:(nonnull NSArray<MPSGraphTensor *> *)targetTensors targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("encode(to:feeds:targetTensors:targetOperations:executionDescriptor:)")));
- (void)encodeToCommandBuffer:(nonnull MPSCommandBuffer *)commandBuffer feeds:(nonnull MPSGraphTensorDataDictionary *)feeds targetOperations:(NSArray<MPSGraphOperation *> * _Nullable)targetOperations resultsDictionary:(nonnull MPSGraphTensorDataDictionary *)resultsDictionary executionDescriptor:(MPSGraphExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("encode(to:feeds:targetOperations:resultsDictionary:executionDescriptor:)")));
@end

#ifdef __cplusplus
}
#endif
