#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

/// To answer an incoming call.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXAnswerCallAction : CXCallAction
/// Says that the call was answered, and when it was connected.
- (void)fulfillWithDateConnected:(nonnull NSDate *)dateConnected;
@end

#ifdef __cplusplus
}
#endif
