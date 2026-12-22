#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservationStatus.h>

@class INReservationAction;
@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INReservation : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, atomic) INSpeakableString * _Nonnull itemReference;
@property (readonly, copy, atomic, nullable) NSString *reservationNumber;
@property (readonly, copy, atomic, nullable) NSDate *bookingTime;
@property (readonly, assign, atomic) INReservationStatus reservationStatus;
@property (readonly, copy, atomic, nullable) NSString *reservationHolderName;
@property (readonly, copy, atomic, nullable) NSArray<INReservationAction *> *actions;
@property (readonly, copy, atomic, nullable) NSURL *URL API_AVAILABLE(ios(14.0), watchos(7.0));
@end

#ifdef __cplusplus
}
#endif
