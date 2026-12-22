#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INGetReservationDetailsIntent : INIntent
- (nonnull instancetype)initWithReservationContainerReference:(nullable INSpeakableString *)reservationContainerReference reservationItemReferences:(nullable NSArray<INSpeakableString *> *)reservationItemReferences __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *reservationContainerReference;
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *reservationItemReferences;
@end

#ifdef __cplusplus
}
#endif
