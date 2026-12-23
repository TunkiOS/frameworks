#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that a restaurant offers.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantOffer : NSObject <NSSecureCoding, NSCopying>
/// The offer title text.
@property (copy, atomic) NSString * _Nonnull offerTitleText;
/// The offer detail text.
@property (copy, atomic) NSString * _Nonnull offerDetailText;
/// The offer identifier.
@property (copy, atomic) NSString * _Nonnull offerIdentifier;
@end

#ifdef __cplusplus
}
#endif
