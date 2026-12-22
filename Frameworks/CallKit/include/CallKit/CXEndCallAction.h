#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

/// To end a call.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXEndCallAction : CXCallAction
/// Says when the call was ended.
- (void)fulfillWithDateEnded:(nonnull NSDate *)dateEnded;
@end

#ifdef __cplusplus
}
#endif
