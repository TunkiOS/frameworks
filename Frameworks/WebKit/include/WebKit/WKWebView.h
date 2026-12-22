#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <AppKit/AppKit.h>

@class WKBackForwardList;
@class WKBackForwardListItem;
@class WKContentWorld;
@class WKDownload;
@class WKFindConfiguration;
@class WKFindResult;
@class WKFrameInfo;
@class WKImmersiveEnvironment;
@class WKNavigation;
@class WKPDFConfiguration;
@class WKSnapshotConfiguration;
@class WKWebViewConfiguration;
@class NSRefreshController;
@protocol WKImmersiveEnvironmentDelegate;
@protocol WKNavigationDelegate;
@protocol WKUIDelegate;
@class WKWebView;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKMediaPlaybackState : NSInteger;
typedef enum WKMediaPlaybackState WKMediaPlaybackState;

enum API_AVAILABLE(macos(11.3), ios(14.5)) WKMediaPlaybackState : NSInteger {
    WKMediaPlaybackStateNone,
    WKMediaPlaybackStatePlaying,
    WKMediaPlaybackStatePaused,
    WKMediaPlaybackStateSuspended
};
enum __attribute__((enum_extensibility(open))) WKMediaCaptureState : NSInteger;
typedef enum WKMediaCaptureState WKMediaCaptureState;

enum API_AVAILABLE(macos(12.0), ios(15.0)) WKMediaCaptureState : NSInteger {
    WKMediaCaptureStateNone,
    WKMediaCaptureStateActive,
    WKMediaCaptureStateMuted
};
enum __attribute__((enum_extensibility(open))) WKFullscreenState : NSInteger;
typedef enum WKFullscreenState WKFullscreenState;

enum __attribute__((swift_name("WKWebView.FullscreenState"))) API_AVAILABLE(macos(13.0), ios(16.0)) WKFullscreenState : NSInteger {
    WKFullscreenStateNotInFullscreen,
    WKFullscreenStateEnteringFullscreen,
    WKFullscreenStateInFullscreen,
    WKFullscreenStateExitingFullscreen
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) WKWebViewDataType : NSUInteger;
typedef enum WKWebViewDataType WKWebViewDataType;

enum API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) WKWebViewDataType : NSUInteger {
    WKWebViewDataTypeSessionStorage = 1 << 0
};

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKWebView : NSView
@property (readonly, copy, nonatomic) WKWebViewConfiguration * _Nonnull configuration;
@property (nonatomic, weak, nullable) id<WKNavigationDelegate> navigationDelegate;
@property (nonatomic, weak, nullable) id<WKUIDelegate> UIDelegate;
@property (readonly, nonatomic, strong) WKBackForwardList * _Nonnull backForwardList;
- (nonnull instancetype)initWithFrame:(CGRect)frame configuration:(nonnull WKWebViewConfiguration *)configuration __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
- (nullable WKNavigation *)loadRequest:(nonnull NSURLRequest *)request;
- (nullable WKNavigation *)loadURL:(nonnull NSURL *)url __attribute__((swift_name("load(_:)"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
- (nullable WKNavigation *)loadFileURL:(nonnull NSURL *)URL allowingReadAccessToURL:(nonnull NSURL *)readAccessURL API_AVAILABLE(macos(10.11), ios(9.0));
- (nullable WKNavigation *)loadHTMLString:(nonnull NSString *)string baseURL:(nullable NSURL *)baseURL;
- (nullable WKNavigation *)loadData:(nonnull NSData *)data MIMEType:(nonnull NSString *)MIMEType characterEncodingName:(nonnull NSString *)characterEncodingName baseURL:(nonnull NSURL *)baseURL API_AVAILABLE(macos(10.11), ios(9.0));
- (nullable WKNavigation *)goToBackForwardListItem:(nonnull WKBackForwardListItem *)item;
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic, nullable) NSURL *URL;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@property (readonly, nonatomic) double estimatedProgress;
@property (readonly, nonatomic) BOOL hasOnlySecureContent;
@property (readonly, nonatomic, nullable) SecTrustRef serverTrust API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly, nonatomic, nullable) SecTrustRef qualifiedServerTrust API_AVAILABLE(macos(27.3)) API_UNAVAILABLE(ios, visionos);
@property (readonly, nonatomic) BOOL canGoBack;
@property (readonly, nonatomic) BOOL canGoForward;
- (nullable WKNavigation *)goBack;
- (nullable WKNavigation *)goForward;
- (nullable WKNavigation *)reload;
- (nullable WKNavigation *)reloadFromOrigin;
- (void)stopLoading;
- (void)evaluateJavaScript:(nonnull NSString *)javaScriptString completionHandler:(void (^ _Nullable)(id _Nullable_result __strong, NSError * _Nullable))completionHandler;
- (void)evaluateJavaScript:(nonnull NSString *)javaScriptString inFrame:(nullable WKFrameInfo *)frame inContentWorld:(nonnull WKContentWorld *)contentWorld completionHandler:(void (^ _Nullable)(id _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) API_AVAILABLE(macos(11.0), ios(14.0));
- (void)callAsyncJavaScript:(nonnull NSString *)functionBody arguments:(nullable NSDictionary<NSString *,id> *)arguments inFrame:(nullable WKFrameInfo *)frame inContentWorld:(nonnull WKContentWorld *)contentWorld completionHandler:(void (^ _Nullable)(id _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) API_AVAILABLE(macos(11.0), ios(14.0));
- (void)closeAllMediaPresentationsWithCompletionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (void)closeAllMediaPresentations API_DEPRECATED("No longer supported.", macos(11.3, 12.0), ios(14.5, 15.0));
- (void)pauseAllMediaPlaybackWithCompletionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (void)pauseAllMediaPlayback:(void (^ _Nullable)(void))completionHandler API_DEPRECATED("No longer supported.", macos(11.3, 12.0), ios(14.5, 15.0));
- (void)setAllMediaPlaybackSuspended:(BOOL)suspended completionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (void)resumeAllMediaPlayback:(void (^ _Nullable)(void))completionHandler API_DEPRECATED("No longer supported.", macos(11.3, 12.0), ios(14.5, 15.0));
- (void)suspendAllMediaPlayback:(void (^ _Nullable)(void))completionHandler API_DEPRECATED("No longer supported.", macos(11.3, 12.0), ios(14.5, 15.0));
- (void)requestMediaPlaybackStateWithCompletionHandler:(nonnull void (^)(WKMediaPlaybackState))completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (void)requestMediaPlaybackState:(nonnull void (^)(WKMediaPlaybackState))completionHandler API_DEPRECATED("No longer supported.", macos(11.3, 12.0), ios(14.5, 15.0));
@property (readonly, nonatomic) WKMediaCaptureState cameraCaptureState API_AVAILABLE(ios(15.0), macos(12.0));
@property (readonly, nonatomic) WKMediaCaptureState microphoneCaptureState API_AVAILABLE(ios(15.0), macos(12.0));
- (void)setCameraCaptureState:(WKMediaCaptureState)state completionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (void)setMicrophoneCaptureState:(WKMediaCaptureState)state completionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (void)takeSnapshotWithConfiguration:(nullable WKSnapshotConfiguration *)snapshotConfiguration completionHandler:(nonnull void (^)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("takeSnapshot(configuration:)"))) API_AVAILABLE(macos(10.13));
- (void)createPDFWithConfiguration:(nullable WKPDFConfiguration *)pdfConfiguration completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) API_AVAILABLE(macos(11.0), ios(14.0));
- (void)createWebArchiveDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) API_AVAILABLE(macos(11.0), ios(14.0));
@property (nonatomic) BOOL allowsBackForwardNavigationGestures;
@property (copy, nonatomic, nullable) NSString *customUserAgent API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL allowsLinkPreview API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL allowsMagnification;
@property (nonatomic) CGFloat magnification;
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point;
@property (nonatomic) CGFloat pageZoom API_AVAILABLE(ios(14.0), macos(11.0));
- (void)findString:(nonnull NSString *)string withConfiguration:(nullable WKFindConfiguration *)configuration completionHandler:(nonnull void (^)(WKFindResult * _Nonnull))completionHandler __attribute__((swift_private)) API_AVAILABLE(macos(11.0), ios(14.0));
+ (BOOL)handlesURLScheme:(nonnull NSString *)urlScheme API_AVAILABLE(macos(10.13), ios(11.0));
- (void)startDownloadUsingRequest:(nonnull NSURLRequest *)request completionHandler:(nonnull void (^)(WKDownload * _Nonnull))completionHandler API_AVAILABLE(macos(11.3), ios(14.5));
- (void)resumeDownloadFromResumeData:(nonnull NSData *)resumeData completionHandler:(nonnull void (^)(WKDownload * _Nonnull))completionHandler API_AVAILABLE(macos(11.3), ios(14.5));
@property (copy, nonatomic, nullable) NSString *mediaType API_AVAILABLE(ios(14.0), macos(11.0));
@property (copy, nonatomic, nullable) id interactionState API_AVAILABLE(ios(15.0), macos(12.0));
@property (readonly, nonatomic) BOOL isBlockedByScreenTime API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(visionos);
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request response:(nonnull NSURLResponse *)response responseData:(nonnull NSData *)data API_AVAILABLE(macos(12.0), ios(15.0));
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request withResponse:(nonnull NSURLResponse *)response responseData:(nonnull NSData *)data API_DEPRECATED("No longer supported.", macos(12.0, 12.0), ios(15.0, 15.0));
- (nonnull WKNavigation *)loadFileRequest:(nonnull NSURLRequest *)request allowingReadAccessToURL:(nonnull NSURL *)readAccessURL API_AVAILABLE(macos(12.0), ios(15.0));
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request responseHTMLString:(nonnull NSString *)string __attribute__((swift_name("loadSimulatedRequest(_:responseHTML:)"))) API_AVAILABLE(macos(12.0), ios(15.0));
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request withResponseHTMLString:(nonnull NSString *)string __attribute__((swift_name("loadSimulatedRequest(_:withResponseHTML:)"))) API_DEPRECATED("No longer supported.", macos(12.0, 12.0), ios(15.0, 15.0));
- (nonnull NSPrintOperation *)printOperationWithPrintInfo:(nonnull NSPrintInfo *)printInfo API_AVAILABLE(macos(11.0));
@property (readonly, nonatomic, nullable) NSColor *themeColor API_AVAILABLE(macos(12.0));
@property (copy, nonatomic, null_resettable) NSColor *underPageBackgroundColor API_AVAILABLE(macos(12.0));
@property (readonly, nonatomic) WKFullscreenState fullscreenState API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nonatomic) NSEdgeInsets minimumViewportInset API_AVAILABLE(macos(13.0));
@property (readonly, nonatomic) NSEdgeInsets maximumViewportInset API_AVAILABLE(macos(13.0));
- (void)setMinimumViewportInset:(NSEdgeInsets)minimumViewportInset maximumViewportInset:(NSEdgeInsets)maximumViewportInset API_AVAILABLE(macos(13.0));
@property (getter=isInspectable, nonatomic) BOOL inspectable __attribute__((swift_name("isInspectable"))) API_AVAILABLE(ios(16.4), macos(13.3));
@property (readonly, getter=isWritingToolsActive, nonatomic) BOOL writingToolsActive API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.4));
- (void)fetchDataOfTypes:(WKWebViewDataType)dataTypes completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("fetchData(of:completionHandler:)"))) API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0));
- (void)restoreData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("restoreData(_:completionHandler:)"))) API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0));
@property (nonatomic) NSEdgeInsets obscuredContentInsets API_AVAILABLE(macos(26.0));
@end

@interface WKWebView(WKIBActions) <NSUserInterfaceValidations>
- (void)goBack:(nullable id)sender __attribute__((ibaction));
- (void)goForward:(nullable id)sender __attribute__((ibaction));
- (void)reload:(nullable id)sender __attribute__((ibaction));
- (void)reloadFromOrigin:(nullable id)sender __attribute__((ibaction));
- (void)stopLoading:(nullable id)sender __attribute__((ibaction));
@end

API_AVAILABLE(macos(10.15.4))
@interface WKWebView(WKNSTextFinderClient) <NSTextFinderClient>
@end

@interface WKWebView(WKDeprecated)
@property (readonly, copy, nonatomic) NSArray * _Nonnull certificateChain API_DEPRECATED("No longer supported.", ios(9.0, 10.0), macos(10.11, 10.12));
@end

#ifdef __cplusplus
}
#endif
