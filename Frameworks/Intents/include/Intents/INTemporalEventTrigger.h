#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INTemporalEventTrigger : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithDateComponentsRange:(nonnull INDateComponentsRange *)dateComponentsRange __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull dateComponentsRange;
@end

#ifdef __cplusplus
}
#endif
