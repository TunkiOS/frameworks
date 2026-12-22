#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INFocusStatus : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithIsFocused:(nullable NSNumber *)isFocused __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *isFocused __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
