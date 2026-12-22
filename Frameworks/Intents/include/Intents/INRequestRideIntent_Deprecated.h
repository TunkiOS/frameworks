#pragma once
#include <os/availability.h>
#import <Intents/INRequestRideIntent.h>

@interface INRequestRideIntent(Deprecated)
- (nonnull instancetype)initWithPickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation rideOptionName:(nullable INSpeakableString *)rideOptionName partySize:(nullable NSNumber *)partySize paymentMethod:(nullable INPaymentMethod *)paymentMethod __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(10.0, 10.3));
@end
