#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKSnapshotConfiguration;
@class WKWebView;
@class WKWebExtensionContext;
@class WKWebExtensionTabConfiguration;
@protocol WKWebExtensionWindow;
@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) WKWebExtensionTabChangedProperties : NSUInteger;
typedef enum WKWebExtensionTabChangedProperties WKWebExtensionTabChangedProperties;

enum __attribute__((swift_name("WKWebExtension.TabChangedProperties"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionTabChangedProperties : NSUInteger {
    WKWebExtensionTabChangedPropertiesNone = 0,
    WKWebExtensionTabChangedPropertiesLoading = 1 << 1,
    WKWebExtensionTabChangedPropertiesMuted = 1 << 2,
    WKWebExtensionTabChangedPropertiesPinned = 1 << 3,
    WKWebExtensionTabChangedPropertiesPlayingAudio = 1 << 4,
    WKWebExtensionTabChangedPropertiesReaderMode = 1 << 5,
    WKWebExtensionTabChangedPropertiesSize = 1 << 6,
    WKWebExtensionTabChangedPropertiesTitle = 1 << 7,
    WKWebExtensionTabChangedPropertiesURL = 1 << 8,
    WKWebExtensionTabChangedPropertiesZoomFactor = 1 << 9
};

API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4))
@protocol WKWebExtensionTab <NSObject>
@optional
- (nullable id<WKWebExtensionWindow>)windowForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("window(for:)")));
- (NSUInteger)indexInWindowForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("indexInWindow(for:)")));
- (nullable id<WKWebExtensionTab>)parentTabForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("parentTab(for:)")));
- (void)setParentTab:(nullable id<WKWebExtensionTab>)parentTab forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setParentTab(_:for:completionHandler:)")));
- (nullable WKWebView *)webViewForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("webView(for:)")));
- (nullable NSString *)titleForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("title(for:)")));
- (BOOL)isPinnedForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isPinned(for:)")));
- (void)setPinned:(BOOL)pinned forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setPinned(_:for:completionHandler:)")));
- (BOOL)isReaderModeAvailableForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isReaderModeAvailable(for:)")));
- (BOOL)isReaderModeActiveForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isReaderModeActive(for:)")));
- (void)setReaderModeActive:(BOOL)active forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setReaderModeActive(_:for:completionHandler:)")));
- (BOOL)isPlayingAudioForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isPlayingAudio(for:)")));
- (BOOL)isMutedForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isMuted(for:)")));
- (void)setMuted:(BOOL)muted forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setMuted(_:for:completionHandler:)")));
- (CGSize)sizeForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("size(for:)")));
- (double)zoomFactorForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("zoomFactor(for:)")));
- (void)setZoomFactor:(double)zoomFactor forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setZoomFactor(_:for:completionHandler:)")));
- (nullable NSURL *)urlForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("url(for:)")));
- (nullable NSURL *)pendingURLForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("pendingURL(for:)")));
- (BOOL)isLoadingCompleteForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isLoadingComplete(for:)")));
- (void)detectWebpageLocaleForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSLocale * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("detectWebpageLocale(for:completionHandler:)")));
- (void)takeSnapshotUsingConfiguration:(nonnull WKSnapshotConfiguration *)configuration forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("takeSnapshot(using:for:completionHandler:)"))) __attribute__((swift_async_name("snapshot(using:for:)")));
- (void)loadURL:(nonnull NSURL *)url forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("loadURL(_:for:completionHandler:)")));
- (void)reloadFromOrigin:(BOOL)fromOrigin forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("reload(fromOrigin:for:completionHandler:)")));
- (void)goBackForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("goBack(for:completionHandler:)")));
- (void)goForwardForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("goForward(for:completionHandler:)")));
- (void)activateForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("activate(for:completionHandler:)")));
- (BOOL)isSelectedForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("isSelected(for:)")));
- (void)setSelected:(BOOL)selected forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("setSelected(_:for:completionHandler:)")));
- (void)duplicateUsingConfiguration:(nonnull WKWebExtensionTabConfiguration *)configuration forWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(id<WKWebExtensionTab> _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("duplicate(using:for:completionHandler:)")));
- (void)closeForWebExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("close(for:completionHandler:)")));
- (BOOL)shouldGrantPermissionsOnUserGestureForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("shouldGrantPermissionsOnUserGesture(for:)")));
- (BOOL)shouldBypassPermissionsForWebExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("shouldBypassPermissions(for:)")));
@end

#ifdef __cplusplus
}
#endif
