#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageTranspose : MPSUnaryImageKernel
@end

#ifdef __cplusplus
}
#endif
