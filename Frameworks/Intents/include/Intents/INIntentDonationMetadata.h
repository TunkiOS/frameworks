#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What else is known of a request when it is remembered.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0), tvos(15.0))
@interface INIntentDonationMetadata : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
