#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservationActionType.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INReservationAction : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithType:(INReservationActionType)type validDuration:(nonnull INDateComponentsRange *)validDuration userActivity:(nonnull NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INReservationActionType type;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull validDuration;
@property (readonly, copy, atomic) NSUserActivity * _Nonnull userActivity;
@end

#ifdef __cplusplus
}
#endif
