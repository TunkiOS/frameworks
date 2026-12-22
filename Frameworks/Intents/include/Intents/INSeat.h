#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INSeat : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithSeatSection:(nullable NSString *)seatSection seatRow:(nullable NSString *)seatRow seatNumber:(nullable NSString *)seatNumber seatingType:(nullable NSString *)seatingType __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *seatSection;
@property (readonly, copy, atomic, nullable) NSString *seatRow;
@property (readonly, copy, atomic, nullable) NSString *seatNumber;
@property (readonly, copy, atomic, nullable) NSString *seatingType;
@end

#ifdef __cplusplus
}
#endif
