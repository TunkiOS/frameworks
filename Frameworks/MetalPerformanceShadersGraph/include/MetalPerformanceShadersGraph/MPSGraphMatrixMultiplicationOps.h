#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0))
@interface MPSGraphSDPADescriptor : MPSGraphObject
@property (nonatomic) float scale;
@property (retain, nonatomic, nullable) MPSGraphTensor *maskTensor;
@property (nonatomic) BOOL isCausal;
@property (retain, nonatomic, nullable) MPSGraphTensor *sinksTensor;
+ (nonnull instancetype)descriptorWithScale:(float)scale;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphMatrixMultiplicationOps)
- (nonnull MPSGraphTensor *)matrixMultiplicationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("matrixMultiplication(primary:secondary:name:)")));
- (nonnull MPSGraphTensor *)HammingDistanceWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor resultDataType:(MPSDataType)resultDataType name:(NSString * _Nullable)name __attribute__((swift_name("HammingDistance(primary:secondary:resultDataType:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)scaledDotProductAttentionWithQueryTensor:(nonnull MPSGraphTensor *)queryTensor keyTensor:(nonnull MPSGraphTensor *)keyTensor valueTensor:(nonnull MPSGraphTensor *)valueTensor maskTensor:(MPSGraphTensor * _Nullable)maskTensor scale:(float)scale name:(NSString * _Nullable)name __attribute__((swift_name("scaledDotProductAttention(query:key:value:mask:scale:name:)"))) API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0));
- (nonnull MPSGraphTensor *)scaledDotProductAttentionWithQueryTensor:(nonnull MPSGraphTensor *)queryTensor keyTensor:(nonnull MPSGraphTensor *)keyTensor valueTensor:(nonnull MPSGraphTensor *)valueTensor scale:(float)scale name:(NSString * _Nullable)name __attribute__((swift_name("scaledDotProductAttention(query:key:value:scale:name:)"))) API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0));
- (nonnull MPSGraphTensor *)scaledDotProductAttentionWithQueryTensor:(nonnull MPSGraphTensor *)queryTensor keyTensor:(nonnull MPSGraphTensor *)keyTensor valueTensor:(nonnull MPSGraphTensor *)valueTensor descriptor:(nonnull MPSGraphSDPADescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("scaledDotProductAttention(query:key:value:descriptor:name:)"))) API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0));
@end

#ifdef __cplusplus
}
#endif
