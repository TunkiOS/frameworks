#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideFareLineItem : NSObject <NSCopying, NSSecureCoding>
- (instancetype)initWithTitle:(NSString *)title price:(NSDecimalNumber *)price currencyCode:(NSString *)currencyCode __attribute__((objc_designated_initializer));
- (instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSString *title;
@property (readonly, nonatomic) NSDecimalNumber *price;
@property (readonly, nonatomic) NSString *currencyCode;
@end

#ifdef __cplusplus
}
#endif
