#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INSpatialEvent.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

/// Reminds at a place.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSpatialEventTrigger : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithPlacemark:(nonnull CLPlacemark *)placemark event:(INSpatialEvent)event __attribute__((objc_designated_initializer));
/// The placemark.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull placemark;
/// The event.
@property (readonly, assign, atomic) INSpatialEvent event;
@end

#ifdef __cplusplus
}
#endif
