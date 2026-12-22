#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A seat.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INSeat : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithSeatSection:(nullable NSString *)seatSection seatRow:(nullable NSString *)seatRow seatNumber:(nullable NSString *)seatNumber seatingType:(nullable NSString *)seatingType __attribute__((objc_designated_initializer));
/// The seat section.
@property (readonly, copy, atomic, nullable) NSString *seatSection;
/// The seat row.
@property (readonly, copy, atomic, nullable) NSString *seatRow;
/// The seat number.
@property (readonly, copy, atomic, nullable) NSString *seatNumber;
/// The seating type.
@property (readonly, copy, atomic, nullable) NSString *seatingType;
@end

#ifdef __cplusplus
}
#endif
