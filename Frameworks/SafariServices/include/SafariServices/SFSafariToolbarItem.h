#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariToolbarItem : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)setEnabled:(BOOL)enabled withBadgeText:(nullable NSString *)badgeText API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
- (void)setEnabled:(BOOL)enabled API_AVAILABLE(macos(10.12.4));
- (void)setBadgeText:(nullable NSString *)badgeText API_AVAILABLE(macos(10.12.4));
- (void)setImage:(nullable NSImage *)image API_AVAILABLE(macos(10.12.4));
- (void)setLabel:(nullable NSString *)label API_AVAILABLE(macos(10.13));
- (void)showPopover API_AVAILABLE(macos(10.14.4));
@end

#endif

#ifdef __cplusplus
}
#endif
