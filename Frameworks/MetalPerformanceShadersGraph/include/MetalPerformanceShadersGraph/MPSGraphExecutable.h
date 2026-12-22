#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

typedef void (^MPSGraphExecutableCompletionHandler)(NSArray<MPSGraphTensorData *> * _Nonnull __strong, NSError * _Nullable) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
typedef void (^MPSGraphExecutableScheduledHandler)(NSArray<MPSGraphTensorData *> * _Nonnull __strong, NSError * _Nullable) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphExecutableExecutionDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, atomic) MPSGraphExecutableScheduledHandler _Nonnull scheduledHandler;
@property (readwrite, atomic) MPSGraphExecutableCompletionHandler _Nonnull completionHandler;
@property (readwrite, atomic) BOOL waitUntilCompleted;
- (void)waitForEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (void)signalEvent:(nonnull id<MTLSharedEvent>)event atExecutionEvent:(MPSGraphExecutionStage)executionStage value:(uint64_t)value API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
@end

enum __attribute__((enum_extensibility(open))) MPSGraphDeploymentPlatform : uint64_t;
typedef enum MPSGraphDeploymentPlatform MPSGraphDeploymentPlatform;

enum MPSGraphDeploymentPlatform : uint64_t {
    MPSGraphDeploymentPlatformMacOS API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("macOS"))) = 0L,
    MPSGraphDeploymentPlatformIOS API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("iOS"))) = 1L,
    MPSGraphDeploymentPlatformTvOS API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("tvOS"))) = 2L,
    MPSGraphDeploymentPlatformVisionOS API_AVAILABLE(macos(14.4), ios(17.4), macCatalyst(17.4), tvos(17.4)) __attribute__((swift_name("visionOS"))) = 3L
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface MPSGraphExecutableSerializationDescriptor : MPSGraphObject
@property (readwrite, atomic) BOOL append;
@property (readwrite, atomic) MPSGraphDeploymentPlatform deploymentPlatform;
@property (readwrite, copy, atomic) NSString * _Nonnull minimumDeploymentTarget;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphExecutable : MPSGraphObject
@property (readwrite, atomic) MPSGraphOptions options;
@property (readonly, atomic, nullable) NSArray<MPSGraphTensor *> *feedTensors;
@property (readonly, atomic, nullable) NSArray<MPSGraphTensor *> *targetTensors;
- (void)specializeWithDevice:(MPSGraphDevice * _Nullable)device inputTypes:(nonnull NSArray<MPSGraphType *> *)inputTypes compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor;
- (NSArray<MPSGraphShapedType *> * _Nullable)getOutputTypesWithDevice:(MPSGraphDevice * _Nullable)device inputTypes:(nonnull NSArray<MPSGraphType *> *)inputTypes compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3));
- (nonnull NSArray<MPSGraphTensorData *> *)runWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("run(with:inputs:results:executionDescriptor:)")));
- (nonnull NSArray<MPSGraphTensorData *> *)runAsyncWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(with:inputs:results:executionDescriptor:)")));
- (nonnull NSArray<MPSGraphTensorData *> *)runWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("run(on:inputs:results:executionDescriptor:)"))) API_AVAILABLE(macos(27.0), ios(27.0));
- (nonnull NSArray<MPSGraphTensorData *> *)runAsyncWithMTL4CommandQueue:(nonnull id<MTL4CommandQueue>)commandQueue inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("runAsync(on:inputs:results:executionDescriptor:)"))) API_AVAILABLE(macos(27.0), ios(27.0));
- (nonnull NSArray<MPSGraphTensorData *> *)encodeToCommandBuffer:(nonnull MPSCommandBuffer *)commandBuffer inputsArray:(nonnull NSArray<MPSGraphTensorData *> *)inputsArray resultsArray:(NSArray<MPSGraphTensorData *> * _Nullable)resultsArray executionDescriptor:(MPSGraphExecutableExecutionDescriptor * _Nullable)executionDescriptor __attribute__((swift_name("encode(to:inputs:results:executionDescriptor:)")));
- (void)serializeToMPSGraphPackageAtURL:(nonnull NSURL *)url descriptor:(MPSGraphExecutableSerializationDescriptor * _Nullable)descriptor __attribute__((swift_name("serialize(package:descriptor:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull instancetype)initWithMPSGraphPackageAtURL:(nonnull NSURL *)mpsgraphPackageURL compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor __attribute__((swift_name("init(package:descriptor:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull instancetype)initWithCoreMLPackageAtURL:(nonnull NSURL *)coreMLPackageURL compilationDescriptor:(MPSGraphCompilationDescriptor * _Nullable)compilationDescriptor __attribute__((swift_name("init(coreMLPackageAtURL:descriptor:)"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0));
@end

#ifdef __cplusplus
}
#endif
