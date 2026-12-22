#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantOffer : NSObject <NSSecureCoding, NSCopying>
@property (copy, atomic) NSString * _Nonnull offerTitleText;
@property (copy, atomic) NSString * _Nonnull offerDetailText;
@property (copy, atomic) NSString * _Nonnull offerIdentifier;
@end

#ifdef __cplusplus
}
#endif
