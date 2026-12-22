#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INSpatialEvent.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSpatialEventTrigger : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithPlacemark:(nonnull CLPlacemark *)placemark event:(INSpatialEvent)event __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) CLPlacemark * _Nonnull placemark;
@property (readonly, assign, atomic) INSpatialEvent event;
@end

#ifdef __cplusplus
}
#endif
