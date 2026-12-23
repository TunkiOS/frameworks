#import <WebKit/WebKit.h>

// What the classes share, and the functions of Bridge.swift.

#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

#define HIDDEN __attribute__((visibility("hidden")))

/// An error of WKErrorDomain.
extern HIDDEN NSError *WKMakeError(WKErrorCode code, NSString *description);
/// Does something in a later turn of the main thread.
extern HIDDEN void WKLater(dispatch_block_t work);
/// The folder where this program's web data is, which may not be there.
extern HIDDEN NSURL *WKDataFolder(void);

@interface WKSecurityOrigin ()
@property (nonatomic, copy) NSString *protocol, *host;
@property (nonatomic) NSInteger port;
@end

@interface WKFrameInfo ()
/// The main frame of a view, with the address of what it shows.
+ (instancetype)mainFrameOfView:(WKWebView *)view address:(NSURL *)address;
@end

@interface WKNavigation ()
@property (nonatomic) WKContentMode effectiveContentMode;
@end

@interface WKNavigationAction ()
+ (instancetype)actionWithRequest:(NSURLRequest *)request frame:(WKFrameInfo *)frame navigation:(WKNavigation *)navigation;
@end

@interface WKDownload ()
/// A download that begins with -start. One of the first two is given.
- (instancetype)initWithRequest:(NSURLRequest *)request resumeData:(NSData *)resumeData view:(WKWebView *)view;
- (void)start;
@end

@interface WKHTTPCookieStore ()
/// A store that keeps its cookies in a file, if there is one.
- (instancetype)initWithFile:(NSURL *)file;
@property (nonatomic, readonly) NSArray<NSHTTPCookie *> *cookies;
/// Removes the cookies that a test finds, which gets the date when they were set, too.
- (void)removeCookiesPassing:(BOOL (^)(NSHTTPCookie *cookie, NSDate *date))test;
@end

// Bridge.swift: the state of a load, which is what WKPageMake gives.

extern HIDDEN id WKPageMake(void);
extern HIDDEN id WKPageCopy(id page);
extern HIDDEN NSInteger WKPageBegin(id page, NSString *address);
extern HIDDEN BOOL WKPageAnswer(id page, NSInteger number, BOOL isAllowed);
extern HIDDEN BOOL WKPageFail(id page, NSInteger number);
extern HIDDEN void WKPageSettle(id page, NSInteger number);
extern HIDDEN void WKPageStop(id page);
extern HIDDEN BOOL WKPageIsStopped(id page);
extern HIDDEN NSString *WKPageAddress(id page);
extern HIDDEN BOOL WKPageIsLoading(id page);
extern HIDDEN double WKPageProgress(id page);

extern HIDDEN BOOL WKIsNativeScheme(NSString *scheme);
extern HIDDEN BOOL WKIsValidScheme(NSString *scheme);
/// The part of a host's name that somebody registered.
extern HIDDEN NSString *WKRegisteredName(NSString *host);
extern HIDDEN BOOL WKSendsCookie(NSHTTPCookie *cookie, NSURL *url);
/// What is wrong with a list of rules, or nil.
extern HIDDEN NSString *WKMistakeInRules(NSString *text);
