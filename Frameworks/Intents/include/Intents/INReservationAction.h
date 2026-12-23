#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservationActionType.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can be done with a reservation.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INReservationAction : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithType:(INReservationActionType)type validDuration:(nonnull INDateComponentsRange *)validDuration userActivity:(nonnull NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What kind it is.
@property (readonly, assign, atomic) INReservationActionType type;
/// The valid duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull validDuration;
/// What the app opens with.
@property (readonly, copy, atomic) NSUserActivity * _Nonnull userActivity;
@end

#ifdef __cplusplus
}
#endif
