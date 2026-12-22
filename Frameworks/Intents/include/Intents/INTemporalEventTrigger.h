#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// Reminds at a time.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INTemporalEventTrigger : NSObject <NSCopying, NSSecureCoding>
/// Makes one with its date components range.
- (nonnull instancetype)initWithDateComponentsRange:(nonnull INDateComponentsRange *)dateComponentsRange __attribute__((objc_designated_initializer));
/// The date components range.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull dateComponentsRange;
@end

#ifdef __cplusplus
}
#endif
