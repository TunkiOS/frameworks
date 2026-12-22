#pragma once
#include <os/availability.h>
#import <Intents/INImage.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a small card says.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INDefaultCardTemplate : NSObject <NSCopying, NSSecureCoding>
/// Its title.
@property (copy, atomic) NSString * _Nonnull title;
/// The subtitle.
@property (copy, atomic, nullable) NSString *subtitle;
/// The image.
@property (copy, atomic, nullable) INImage *image;
/// Makes one with its title.
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title __attribute__((objc_designated_initializer));
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
