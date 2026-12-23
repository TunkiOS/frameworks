#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIScrollView.h>
#import <UIKit/UITextEditingSupport.h>

NS_ASSUME_NONNULL_BEGIN

/// What started a web view's load.
typedef NS_ENUM(NSInteger, UIWebViewNavigationType) {
    /// A link was tapped.
    UIWebViewNavigationTypeLinkClicked,
    /// A form was sent.
    UIWebViewNavigationTypeFormSubmitted,
    /// Back or forward.
    UIWebViewNavigationTypeBackForward,
    /// A reload.
    UIWebViewNavigationTypeReload,
    /// A form was sent again.
    UIWebViewNavigationTypeFormResubmitted,
    /// Anything else, such as a load the app asked for.
    UIWebViewNavigationTypeOther
} API_UNAVAILABLE(tvos, watchos);

/// The direction a web view lays its pages out in.
typedef NS_ENUM(NSInteger, UIWebPaginationMode) {
    /// One long page.
    UIWebPaginationModeUnpaginated,
    /// Pages from left to right.
    UIWebPaginationModeLeftToRight,
    /// Pages from top to bottom.
    UIWebPaginationModeTopToBottom,
    /// Pages from bottom to top.
    UIWebPaginationModeBottomToTop,
    /// Pages from right to left.
    UIWebPaginationModeRightToLeft
} API_UNAVAILABLE(tvos, watchos);

/// Whether pagination breaks content as pages or as columns.
typedef NS_ENUM(NSInteger, UIWebPaginationBreakingMode) {
    /// As pages.
    UIWebPaginationBreakingModePage,
    /// As columns.
    UIWebPaginationBreakingModeColumn
} API_UNAVAILABLE(tvos, watchos);

@protocol UIWebViewDelegate;

/// The old web view, which Apple no longer supports. It keeps its settings
/// and the request it was given, and tells its delegate that every load
/// fails: there is no web engine behind it. Use WebKit's WKWebView.
API_DEPRECATED("", ios(2.0, 12.0)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIWebView : UIView <NSCoding, UIScrollViewDelegate>
/// Makes a web view at a frame, with nothing loaded.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Makes a web view with no size; the archive's contents are not read.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The object told about loads; not retained.
@property (nullable, nonatomic, assign) id<UIWebViewDelegate> delegate;
/// The scroll view the content would scroll in.
@property (nonatomic, readonly, strong) UIScrollView *scrollView API_AVAILABLE(ios(5.0));
/// Starts loading a request; the delegate hears that it failed.
- (void)loadRequest:(NSURLRequest *)request;
/// Starts loading HTML; the delegate hears that it failed.
- (void)loadHTMLString:(NSString *)string baseURL:(nullable NSURL *)baseURL;
/// Starts loading data; the delegate hears that it failed.
- (void)loadData:(NSData *)data MIMEType:(NSString *)MIMEType textEncodingName:(NSString *)textEncodingName baseURL:(NSURL *)baseURL;
/// The last request loaded.
@property (nullable, nonatomic, readonly, strong) NSURLRequest *request;
/// Loads the request again.
- (void)reload;
/// Stops a load; there is never one going.
- (void)stopLoading;
/// Goes back; there is no history.
- (void)goBack;
/// Goes forward; there is no history.
- (void)goForward;
/// Whether there is a page to go back to; never.
@property (nonatomic, readonly, getter=canGoBack) BOOL canGoBack;
/// Whether there is a page to go forward to; never.
@property (nonatomic, readonly, getter=canGoForward) BOOL canGoForward;
/// Whether a load is going; never.
@property (nonatomic, readonly, getter=isLoading) BOOL loading;
/// Runs script in the page; nil, as there is no engine to run it.
- (nullable NSString *)stringByEvaluatingJavaScriptFromString:(NSString *)script;
/// Whether pages are scaled to fit the view; no at first.
@property (nonatomic) BOOL scalesPageToFit;
/// The kinds of data the view turns into links; phone numbers at first.
@property (nonatomic) UIDataDetectorTypes dataDetectorTypes API_AVAILABLE(ios(3.0));
/// Whether media plays in the page rather than full screen; yes at first.
@property (nonatomic) BOOL allowsInlineMediaPlayback API_AVAILABLE(ios(4.0));
/// Whether media waits for the user to start it; yes at first.
@property (nonatomic) BOOL mediaPlaybackRequiresUserAction API_AVAILABLE(ios(4.0));
/// Whether media may play through AirPlay; yes at first.
@property (nonatomic) BOOL mediaPlaybackAllowsAirPlay API_AVAILABLE(ios(5.0));
/// Whether a page is drawn only once it has all loaded; no at first.
@property (nonatomic) BOOL suppressesIncrementalRendering API_AVAILABLE(ios(6.0));
/// Whether the keyboard waits for the user to tap a field; yes at first.
@property (nonatomic) BOOL keyboardDisplayRequiresUserAction API_AVAILABLE(ios(6.0));
/// The direction pages are laid out in; unpaginated at first.
@property (nonatomic) UIWebPaginationMode paginationMode API_AVAILABLE(ios(7.0));
/// Whether pages break as pages or columns.
@property (nonatomic) UIWebPaginationBreakingMode paginationBreakingMode API_AVAILABLE(ios(7.0));
/// The length of a page; zero for the view's own.
@property (nonatomic) CGFloat pageLength API_AVAILABLE(ios(7.0));
/// The gap between pages.
@property (nonatomic) CGFloat gapBetweenPages API_AVAILABLE(ios(7.0));
/// The number of pages; none, as nothing loads.
@property (nonatomic, readonly) NSUInteger pageCount API_AVAILABLE(ios(7.0));
/// Whether video may play picture in picture; yes at first.
@property (nonatomic) BOOL allowsPictureInPictureMediaPlayback API_AVAILABLE(ios(9.0));
/// Whether pressing a link previews it; no at first.
@property (nonatomic) BOOL allowsLinkPreview API_AVAILABLE(ios(9.0));
@end

/// What a web view tells its delegate about loads.
API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIWebViewDelegate <NSObject>
@optional
/// Whether the view may load a request.
- (BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType API_DEPRECATED("", ios(2.0, 12.0));
/// A load began.
- (void)webViewDidStartLoad:(UIWebView *)webView API_DEPRECATED("", ios(2.0, 12.0));
/// A load ended.
- (void)webViewDidFinishLoad:(UIWebView *)webView API_DEPRECATED("", ios(2.0, 12.0));
/// A load failed.
- (void)webView:(UIWebView *)webView didFailLoadWithError:(NSError *)error API_DEPRECATED("", ios(2.0, 12.0));
@end

/// The oldest web view setting, apart because Swift cannot see it on Mac
/// Catalyst.
@interface UIWebView (UIWebViewPhoneNumbers)
/// Whether phone numbers become links; yes at first.
@property (nonatomic) BOOL detectsPhoneNumbers API_DEPRECATED("", ios(2.0, 3.0)) API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
