#pragma once
#include <os/availability.h>
#import <MPSCore/MPSState.h>

@class MPSCNNKernel;
@class MPSCNNBinaryKernel;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNGradientState : MPSState
@end

typedef NSArray<MPSNNGradientState *> MPSNNGradientStateBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNBinaryGradientState : MPSState
@end

typedef NSArray<MPSNNBinaryGradientState *> MPSNNBinaryGradientStateBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNMultiaryGradientState : MPSState
@end

typedef NSArray<MPSNNMultiaryGradientState *> MPSNNMultiaryGradientStateBatch API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0));

#ifdef __cplusplus
}
#endif
