#pragma once
#include <os/availability.h>
#import <Intents/INRequestRideIntent.h>

/// Older ways to make a request to request ride.
@interface INRequestRideIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithPickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation rideOptionName:(nullable INSpeakableString *)rideOptionName partySize:(nullable NSNumber *)partySize paymentMethod:(nullable INPaymentMethod *)paymentMethod __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(10.0, 10.3));
@end
