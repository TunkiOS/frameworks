#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0))
@interface MPSGraph(MPSGraphTopKOps)
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source k:(NSUInteger)k name:(NSString * _Nullable)name __attribute__((swift_name("topK(_:k:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name __attribute__((swift_name("topK(_:kTensor:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name __attribute__((swift_name("topK(_:axis:k:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull NSArray<MPSGraphTensor *> *)bottomKWithSourceTensor:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name __attribute__((swift_name("bottomK(_:axis:k:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull NSArray<MPSGraphTensor *> *)topKWithSourceTensor:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name __attribute__((swift_name("topK(_:axisTensor:kTensor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull NSArray<MPSGraphTensor *> *)bottomKWithSourceTensor:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name __attribute__((swift_name("bottomK(_:axisTensor:kTensor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@end

@interface MPSGraph(MPSGraphTopKGradientOps)
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source k:(NSUInteger)k name:(NSString * _Nullable)name __attribute__((swift_name("topKGradient(_:input:k:name:)")));
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name __attribute__((swift_name("topKGradient(_:source:axis:k:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)bottomKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis k:(NSUInteger)k name:(NSString * _Nullable)name __attribute__((swift_name("bottomKGradient(_:source:axis:k:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name __attribute__((swift_name("topKGradient(_:input:kTensor:name:)")));
- (nonnull MPSGraphTensor *)topKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name __attribute__((swift_name("topKGradient(_:source:axisTensor:kTensor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)bottomKWithGradientTensor:(nonnull MPSGraphTensor *)gradient source:(nonnull MPSGraphTensor *)source axisTensor:(nonnull MPSGraphTensor *)axisTensor kTensor:(nonnull MPSGraphTensor *)kTensor name:(NSString * _Nullable)name __attribute__((swift_name("bottomKGradient(_:source:axisTensor:kTensor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
