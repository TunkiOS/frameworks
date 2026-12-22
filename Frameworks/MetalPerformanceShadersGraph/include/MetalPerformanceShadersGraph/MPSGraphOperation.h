#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraphCore.h>
#import <MetalPerformanceShadersGraph/MPSGraphTensor.h>

@class MPSGraph;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphOperation : MPSGraphObject <NSCopying>
@property (readonly, nonatomic, nonnull) NSArray<MPSGraphTensor *> *inputTensors;
@property (readonly, nonatomic, nonnull) NSArray<MPSGraphTensor *> *outputTensors;
@property (readonly, nonatomic, nonnull) NSArray<MPSGraphOperation *> *controlDependencies;
@property (readonly, nonatomic) MPSGraph * _Nonnull graph;
@property (readonly, nonatomic, nonnull) NSString *name;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
