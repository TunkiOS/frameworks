#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Whether the user wants to be left alone.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INFocusStatus : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one with its is focused.
- (nonnull instancetype)initWithIsFocused:(nullable NSNumber *)isFocused __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// Whether the user wants to be left alone, or nil if that isn't known.
@property (readonly, copy, atomic, nullable) NSNumber *isFocused __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
