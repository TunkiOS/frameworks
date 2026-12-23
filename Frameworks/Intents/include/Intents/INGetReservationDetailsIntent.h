#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get reservation details.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INGetReservationDetailsIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithReservationContainerReference:(nullable INSpeakableString *)reservationContainerReference reservationItemReferences:(nullable NSArray<INSpeakableString *> *)reservationItemReferences __attribute__((objc_designated_initializer));
/// The reservation container reference.
@property (readonly, copy, atomic, nullable) INSpeakableString *reservationContainerReference;
/// The reservation item references.
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *reservationItemReferences;
@end

#ifdef __cplusplus
}
#endif
