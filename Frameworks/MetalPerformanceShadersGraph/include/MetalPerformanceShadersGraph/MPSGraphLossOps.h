#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphLossReductionType : uint64_t;
typedef enum MPSGraphLossReductionType MPSGraphLossReductionType;

enum MPSGraphLossReductionType : uint64_t {
    MPSGraphLossReductionTypeNone API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("none"))) = 0L,
    MPSGraphLossReductionTypeAxis API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("axis"))) = MPSGraphLossReductionTypeNone,
    MPSGraphLossReductionTypeSum API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphLossReductionTypeMean API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 2L
};

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphLossOps)
- (nonnull MPSGraphTensor *)softMaxCrossEntropyWithSourceTensor:(nonnull MPSGraphTensor *)sourceTensor labelsTensor:(nonnull MPSGraphTensor *)labelsTensor axis:(NSInteger)axis reductionType:(MPSGraphLossReductionType)reductionType name:(NSString * _Nullable)name __attribute__((swift_name("softMaxCrossEntropy(_:labels:axis:reuctionType:name:)")));
- (nonnull MPSGraphTensor *)softMaxCrossEntropyGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)gradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor labelsTensor:(nonnull MPSGraphTensor *)labelsTensor axis:(NSInteger)axis reductionType:(MPSGraphLossReductionType)reductionType name:(NSString * _Nullable)name __attribute__((swift_name("softMaxCrossEntropyGradient(_:source:labels:axis:reuctionType:name:)")));
@end

#ifdef __cplusplus
}
#endif
