#pragma once
#include <os/availability.h>
#import <Intents/INImage.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INDefaultCardTemplate : NSObject <NSCopying, NSSecureCoding>
@property (copy, atomic) NSString * _Nonnull title;
@property (copy, atomic, nullable) NSString *subtitle;
@property (copy, atomic, nullable) INImage *image;
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
