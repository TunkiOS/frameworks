#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INRentalCar : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRentalCompanyName:(nonnull NSString *)rentalCompanyName type:(nullable NSString *)type make:(nullable NSString *)make model:(nullable NSString *)model rentalCarDescription:(nullable NSString *)rentalCarDescription __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) NSString * _Nonnull rentalCompanyName;
@property (readonly, copy, atomic, nullable) NSString *type;
@property (readonly, copy, atomic, nullable) NSString *make;
@property (readonly, copy, atomic, nullable) NSString *model;
@property (readonly, copy, atomic, nullable) NSString *rentalCarDescription;
@end

#ifdef __cplusplus
}
#endif
