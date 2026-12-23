#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A line of a price.
API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideFareLineItem : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (instancetype)initWithTitle:(NSString *)title price:(NSDecimalNumber *)price currencyCode:(NSString *)currencyCode __attribute__((objc_designated_initializer));
/// Makes one with nothing in it.
- (instancetype)init __attribute__((unavailable));
/// Its title.
@property (readonly, nonatomic) NSString *title;
/// The price.
@property (readonly, nonatomic) NSDecimalNumber *price;
/// The currency code.
@property (readonly, nonatomic) NSString *currencyCode;
@end

#ifdef __cplusplus
}
#endif
