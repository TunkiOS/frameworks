#pragma once
#include <os/availability.h>
#import <MPSCore/MPSState.h>

@class MPSNDArrayMultiaryKernel;
@class MPSNDArrayMultiaryGradientKernel;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayGradientState : MPSState
@end

#ifdef __cplusplus
}
#endif
