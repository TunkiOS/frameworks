#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A car for rent.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INRentalCar : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithRentalCompanyName:(nonnull NSString *)rentalCompanyName type:(nullable NSString *)type make:(nullable NSString *)make model:(nullable NSString *)model rentalCarDescription:(nullable NSString *)rentalCarDescription __attribute__((objc_designated_initializer));
/// The rental company name.
@property (readonly, copy, atomic) NSString * _Nonnull rentalCompanyName;
/// What kind it is.
@property (readonly, copy, atomic, nullable) NSString *type;
/// The make.
@property (readonly, copy, atomic, nullable) NSString *make;
/// The model.
@property (readonly, copy, atomic, nullable) NSString *model;
/// The rental car description.
@property (readonly, copy, atomic, nullable) NSString *rentalCarDescription;
@end

#ifdef __cplusplus
}
#endif
