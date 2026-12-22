#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKWebExtensionContext;
@protocol WKWebExtensionTab;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKWebExtensionWindowType : NSInteger;
typedef enum WKWebExtensionWindowType WKWebExtensionWindowType;

enum __attribute__((swift_name("WKWebExtension.WindowType"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionWindowType : NSInteger {
    WKWebExtensionWindowTypeNormal,
    WKWebExtensionWindowTypePopup
};
enum __attribute__((enum_extensibility(open))) WKWebExtensionWindowState : NSInteger;
typedef enum WKWebExtensionWindowState WKWebExtensionWindowState;

enum __attribute__((swift_name("WKWebExtension.WindowState"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionWindowState : NSInteger {
    WKWebExtensionWindowStateNormal,
    WKWebExtensionWindowStateMinimized,
    WKWebExtensionWindowStateMaximized,
    WKWebExtensionWindowStateFullscreen
};

API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4))
@protocol WKWebExtensionWindow <NSObject>
@optional
- (nonnull NSArray<id<WKWebExtensionTab>> *)tabsForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("tabs(for:)")));
- (nullable id<WKWebExtensionTab>)activeTabForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("activeTab(for:)")));
- (WKWebExtensionWindowType)windowTypeForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("windowType(for:)")));
- (WKWebExtensionWindowState)windowStateForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("windowState(for:)")));
- (void)setWindowState:(WKWebExtensionWindowState)state forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setWindowState(_:for:completionHandler:)")));
- (BOOL)isPrivateForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isPrivate(for:)")));
- (CGRect)screenFrameForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("screenFrame(for:)")));
- (CGRect)frameForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("frame(for:)")));
- (void)setFrame:(CGRect)frame forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setFrame(_:for:completionHandler:)")));
- (void)focusForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("focus(for:completionHandler:)")));
- (void)closeForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("close(for:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
