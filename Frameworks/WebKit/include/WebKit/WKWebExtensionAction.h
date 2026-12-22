#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKWebView;
@class WKWebExtensionContext;
@protocol WKWebExtensionTab;
@class NSImage;
@class NSMenuItem;
@class NSPopover;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.Action")))
@interface WKWebExtensionAction : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, weak) WKWebExtensionContext * _Nullable webExtensionContext;
@property (readonly, nonatomic, weak, nullable) id<WKWebExtensionTab> associatedTab;
- (nullable NSImage *)iconForSize:(CGSize)size;
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
@property (readonly, copy, nonatomic) NSString * _Nonnull badgeText;
@property (nonatomic) BOOL hasUnreadBadgeText;
@property (copy, nonatomic, nullable) NSString *inspectionName;
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled;
@property (readonly, copy, nonatomic) NSArray<NSMenuItem *> * _Nonnull menuItems;
@property (readonly, nonatomic) BOOL presentsPopup;
@property (readonly, nonatomic, nullable) NSPopover *popupPopover;
@property (readonly, nonatomic, nullable) WKWebView *popupWebView;
- (void)closePopup;
@end

#ifdef __cplusplus
}
#endif
