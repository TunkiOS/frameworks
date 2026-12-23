#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservationStatus.h>

@class INReservationAction;
@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation. The subclasses are the kinds.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INReservation : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// The item reference.
@property (readonly, copy, atomic) INSpeakableString * _Nonnull itemReference;
/// The reservation number.
@property (readonly, copy, atomic, nullable) NSString *reservationNumber;
/// The booking time.
@property (readonly, copy, atomic, nullable) NSDate *bookingTime;
/// The reservation status.
@property (readonly, assign, atomic) INReservationStatus reservationStatus;
/// The reservation holder name.
@property (readonly, copy, atomic, nullable) NSString *reservationHolderName;
/// The actions.
@property (readonly, copy, atomic, nullable) NSArray<INReservationAction *> *actions;
/// A page about it.
@property (readonly, copy, atomic, nullable) NSURL *URL API_AVAILABLE(ios(14.0), watchos(7.0));
@end

#ifdef __cplusplus
}
#endif
