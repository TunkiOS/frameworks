#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLParameterKey : MLKey
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull learningRate;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull momentum;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull miniBatchSize;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull beta1;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull beta2;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull eps;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull epochs;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull shuffle;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull seed;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull numberOfNeighbors;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

@interface MLParameterKey(MLLinkedModelParameters)
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull linkedModelFileName;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull linkedModelSearchPath;
@end

@interface MLParameterKey(MLNeuralNetworkParameters)
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull weights;
@property (readonly, nonatomic, class) MLParameterKey * _Nonnull biases;
@end

@interface MLParameterKey(MLScopedParameters)
- (nonnull MLParameterKey *)scopedTo:(nonnull NSString *)scope;
@end

#ifdef __cplusplus
}
#endif
