#import "Internal.h"

/// A view that has no engine to show pages with. It takes loads, asks its delegate whether they may start, and tells it that they failed.
@implementation WKWebView {
    WKWebViewConfiguration *_configuration;
    id _page;
    NSColor *_underPageBackgroundColor;
    id _interactionState;
    BOOL _drawsBackground;
}

- (instancetype)initWithFrame:(CGRect)frame configuration:(WKWebViewConfiguration *)configuration {
    if (!configuration) [NSException raise:NSInvalidArgumentException format:@"Configuration cannot be nil"];
    if ((self = [super initWithFrame:frame])) [self setUpWithConfiguration:configuration];
    return self;
}
- (instancetype)initWithFrame:(NSRect)frame { return [self initWithFrame:frame configuration:[WKWebViewConfiguration new]]; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        [self setUpWithConfiguration:[coder decodeObjectOfClass:WKWebViewConfiguration.class forKey:@"configuration"] ?: [WKWebViewConfiguration new]];
        self.allowsBackForwardNavigationGestures = [coder decodeBoolForKey:@"allowsBackForwardNavigationGestures"];
        self.customUserAgent = [coder decodeObjectOfClass:NSString.class forKey:@"customUserAgent"];
        if ([coder containsValueForKey:@"allowsLinkPreview"]) self.allowsLinkPreview = [coder decodeBoolForKey:@"allowsLinkPreview"];
        self.allowsMagnification = [coder decodeBoolForKey:@"allowsMagnification"];
        if ([coder containsValueForKey:@"magnification"]) self.magnification = [coder decodeDoubleForKey:@"magnification"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_configuration forKey:@"configuration"];
    [coder encodeBool:self.allowsBackForwardNavigationGestures forKey:@"allowsBackForwardNavigationGestures"];
    [coder encodeObject:self.customUserAgent forKey:@"customUserAgent"];
    [coder encodeBool:self.allowsLinkPreview forKey:@"allowsLinkPreview"];
    [coder encodeBool:self.allowsMagnification forKey:@"allowsMagnification"];
    [coder encodeDouble:self.magnification forKey:@"magnification"];
}
- (void)setUpWithConfiguration:(WKWebViewConfiguration *)configuration {
    // The parts that aren't there yet are made now, for whoever gave the configuration to have them, too.
    for (NSString *part in @[@"processPool", @"preferences", @"userContentController", @"defaultWebpagePreferences"]) [configuration valueForKey:part];
    _configuration = [configuration copy];
    _page = WKPageMake();
    _backForwardList = [WKBackForwardList new];
    _drawsBackground = [[_configuration valueForKey:@"drawsBackground"] boolValue];
    _allowsLinkPreview = YES;
    _magnification = _pageZoom = 1;
}

/// Always a copy, whose parts are the view's own.
- (WKWebViewConfiguration *)configuration { return [_configuration copy]; }

// MARK: Loading

- (NSURL *)URL {
    NSString *address = WKPageAddress(_page);
    return address ? [NSURL URLWithString:address] : nil;
}
- (BOOL)isLoading { return WKPageIsLoading(_page); }
- (double)estimatedProgress { return WKPageProgress(_page); }
- (NSString *)title { return @""; }

/// Does something to the state of the load, and tells observers about what is different afterwards.
- (void)change:(void (NS_NOESCAPE ^)(id page))change {
    id next = WKPageCopy(_page);
    change(next);
    NSMutableArray<NSString *> *keys = [NSMutableArray new];
    if (WKPageProgress(next) != self.estimatedProgress) [keys addObject:@"estimatedProgress"];
    NSString *was = WKPageAddress(_page), *is = WKPageAddress(next);
    if (was != is && ![was isEqual:is]) [keys addObject:@"URL"];
    if (WKPageIsLoading(next) != self.loading) [keys addObject:@"loading"];
    for (NSString *key in keys) [self willChangeValueForKey:key];
    _page = next;
    for (NSString *key in keys) [self didChangeValueForKey:key];
}

/// Begins to load something, whose address is shown at once. The delegate hears of it later.
- (WKNavigation *)load:(NSURLRequest *)request {
    WKNavigation *navigation = [WKNavigation new];
    WKFrameInfo *frame = [WKFrameInfo mainFrameOfView:self address:nil];
    __block NSInteger number = 0;
    [self change:^(id page) { number = WKPageBegin(page, request.URL.absoluteString); }];
    WKNavigationAction *action = [WKNavigationAction actionWithRequest:request frame:frame navigation:navigation];
    WKLater(^{
        [self askAbout:action navigation:navigation answer:^(WKNavigationActionPolicy policy) {
            __block BOOL starts = NO;
            [self change:^(id page) { starts = WKPageAnswer(page, number, policy == WKNavigationActionPolicyAllow); }];
            if (policy == WKNavigationActionPolicyDownload) [self download:action];
            if (starts) [self start:navigation request:request number:number];
        }];
    });
    return navigation;
}

- (void)askAbout:(WKNavigationAction *)action navigation:(WKNavigation *)navigation answer:(void (^)(WKNavigationActionPolicy))answer {
    id<WKNavigationDelegate> delegate = self.navigationDelegate;
    SEL withPreferences = @selector(webView:decidePolicyForNavigationAction:preferences:decisionHandler:), plain = @selector(webView:decidePolicyForNavigationAction:decisionHandler:);
    SEL asked = [delegate respondsToSelector:withPreferences] ? withPreferences : plain;
    __block BOOL isAnswered = NO;
    NSString *class = NSStringFromClass([(id)delegate class]);
    void (^once)(WKNavigationActionPolicy) = ^(WKNavigationActionPolicy policy) {
        if (isAnswered) {
            [NSException raise:NSInternalInconsistencyException format:@"Completion handler passed to -[%@ %@] was called more than once", class, NSStringFromSelector(asked)];
        }
        isAnswered = YES;
        answer(policy);
    };
    if (asked == withPreferences) {
        [delegate webView:self decidePolicyForNavigationAction:action preferences:[_configuration.defaultWebpagePreferences copy]
            decisionHandler:^(WKNavigationActionPolicy policy, WKWebpagePreferences *preferences) {
                navigation.effectiveContentMode = preferences.preferredContentMode;
                once(policy);
            }];
    } else if ([delegate respondsToSelector:plain]) {
        [delegate webView:self decidePolicyForNavigationAction:action decisionHandler:once];
    } else {
        answer(WKNavigationActionPolicyAllow);
    }
}

- (void)start:(WKNavigation *)navigation request:(NSURLRequest *)request number:(NSInteger)number {
    id<WKNavigationDelegate> delegate = self.navigationDelegate;
    if ([delegate respondsToSelector:@selector(webView:didStartProvisionalNavigation:)]) [delegate webView:self didStartProvisionalNavigation:navigation];
    WKLater(^{
        NSError *error = [self errorOfRequest:request isStopped:WKPageIsStopped(self->_page)];
        __block BOOL fails = NO;
        [self change:^(id page) { fails = WKPageFail(page, number); }];
        id<WKNavigationDelegate> delegate = self.navigationDelegate;
        if (fails && [delegate respondsToSelector:@selector(webView:didFailProvisionalNavigation:withError:)]) {
            [delegate webView:self didFailProvisionalNavigation:navigation withError:error];
        }
        if (fails) [self change:^(id page) { WKPageSettle(page, number); }];
    });
}
- (NSError *)errorOfRequest:(NSURLRequest *)request isStopped:(BOOL)isStopped {
    NSURL *url = request.URL;
    BOOL isKnown = !url.scheme || WKIsNativeScheme(url.scheme) || [_configuration urlSchemeHandlerForURLScheme:url.scheme];
    // Programs know what to do without a connection, which is the nearest to having no engine.
    NSInteger code = isStopped ? NSURLErrorCancelled : isKnown ? NSURLErrorNotConnectedToInternet : NSURLErrorUnsupportedURL;
    NSMutableDictionary *info = [@{NSLocalizedDescriptionKey: isStopped ? @"It was stopped." : isKnown ? @"This page can't be shown." : @"unsupported URL"} mutableCopy];
    info[NSURLErrorFailingURLErrorKey] = url;
    info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString;
    return [NSError errorWithDomain:NSURLErrorDomain code:code userInfo:info];
}

- (WKNavigation *)loadRequest:(NSURLRequest *)request { return [self load:request]; }
- (WKNavigation *)loadURL:(NSURL *)url { return [self load:[NSURLRequest requestWithURL:url]]; }
static void CheckFile(NSURL *url) {
    if (!url.fileURL) [NSException raise:NSInvalidArgumentException format:@"%@ is not a file URL", url];
}
- (WKNavigation *)loadFileURL:(NSURL *)url allowingReadAccessToURL:(NSURL *)readable { return [self loadFileRequest:[NSURLRequest requestWithURL:url] allowingReadAccessToURL:readable]; }
- (WKNavigation *)loadFileRequest:(NSURLRequest *)request allowingReadAccessToURL:(NSURL *)readable {
    CheckFile(request.URL);
    CheckFile(readable);
    return [self load:request];
}
- (WKNavigation *)loadHTMLString:(NSString *)string baseURL:(NSURL *)base { return [self load:[NSURLRequest requestWithURL:base ?: [NSURL URLWithString:@"about:blank"]]]; }
- (WKNavigation *)loadData:(NSData *)data MIMEType:(NSString *)type characterEncodingName:(NSString *)encoding baseURL:(NSURL *)base {
    return [self load:[NSURLRequest requestWithURL:base]];
}
- (WKNavigation *)loadSimulatedRequest:(NSURLRequest *)request response:(NSURLResponse *)response responseData:(NSData *)data { return [self load:request]; }
- (WKNavigation *)loadSimulatedRequest:(NSURLRequest *)request withResponse:(NSURLResponse *)response responseData:(NSData *)data { return [self load:request]; }
- (WKNavigation *)loadSimulatedRequest:(NSURLRequest *)request responseHTMLString:(NSString *)string { return [self load:request]; }
- (WKNavigation *)loadSimulatedRequest:(NSURLRequest *)request withResponseHTMLString:(NSString *)string { return [self load:request]; }

- (void)stopLoading {
    [self change:^(id page) { WKPageStop(page); }];
}
// There is never a page to go back to, or to load again.
- (WKNavigation *)goToBackForwardListItem:(WKBackForwardListItem *)item { return nil; }
- (BOOL)canGoBack { return NO; }
- (BOOL)canGoForward { return NO; }
- (WKNavigation *)goBack { return nil; }
- (WKNavigation *)goForward { return nil; }
- (WKNavigation *)reload { return nil; }
/// QUIRK: unlike -reload, it gives a navigation when there is no page. Observed on macOS 27.0; `testView` pins it.
- (WKNavigation *)reloadFromOrigin { return [WKNavigation new]; }

+ (BOOL)handlesURLScheme:(NSString *)scheme { return WKIsNativeScheme(scheme); }

// MARK: What only pages have

- (void)evaluateJavaScript:(NSString *)script completionHandler:(void (^)(id, NSError *))completionHandler {
    [self evaluateJavaScript:script inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:completionHandler];
}
- (void)evaluateJavaScript:(NSString *)script inFrame:(WKFrameInfo *)frame inContentWorld:(WKContentWorld *)world completionHandler:(void (^)(id, NSError *))completionHandler {
    if (completionHandler) WKLater(^{ completionHandler(nil, WKMakeError(WKErrorUnknown, @"There is no page to run scripts in.")); });
}
- (void)callAsyncJavaScript:(NSString *)body arguments:(NSDictionary<NSString *, id> *)arguments inFrame:(WKFrameInfo *)frame inContentWorld:(WKContentWorld *)world
          completionHandler:(void (^)(id, NSError *))completionHandler {
    [self evaluateJavaScript:body inFrame:frame inContentWorld:world completionHandler:completionHandler];
}

/// Calls a completion handler that may be missing.
static void Finish(void (^completionHandler)(void)) {
    if (completionHandler) WKLater(completionHandler);
}
- (void)closeAllMediaPresentationsWithCompletionHandler:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)closeAllMediaPresentations {}
- (void)pauseAllMediaPlaybackWithCompletionHandler:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)pauseAllMediaPlayback:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)setAllMediaPlaybackSuspended:(BOOL)isSuspended completionHandler:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)resumeAllMediaPlayback:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)suspendAllMediaPlayback:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)requestMediaPlaybackStateWithCompletionHandler:(void (^)(WKMediaPlaybackState))completionHandler {
    WKLater(^{ completionHandler(WKMediaPlaybackStateNone); });
}
- (void)requestMediaPlaybackState:(void (^)(WKMediaPlaybackState))completionHandler { [self requestMediaPlaybackStateWithCompletionHandler:completionHandler]; }
- (void)setCameraCaptureState:(WKMediaCaptureState)state completionHandler:(void (^)(void))completionHandler { Finish(completionHandler); }
- (void)setMicrophoneCaptureState:(WKMediaCaptureState)state completionHandler:(void (^)(void))completionHandler { Finish(completionHandler); }

static NSError *NoPage(void) { return WKMakeError(WKErrorUnknown, @"There is no page."); }
- (void)takeSnapshotWithConfiguration:(WKSnapshotConfiguration *)configuration completionHandler:(void (^)(NSImage *, NSError *))completionHandler {
    WKLater(^{ completionHandler(nil, NoPage()); });
}
- (void)createPDFWithConfiguration:(WKPDFConfiguration *)configuration completionHandler:(void (^)(NSData *, NSError *))completionHandler {
    WKLater(^{ completionHandler(nil, NoPage()); });
}
- (void)createWebArchiveDataWithCompletionHandler:(void (^)(NSData *, NSError *))completionHandler {
    WKLater(^{ completionHandler(nil, NoPage()); });
}
- (void)findString:(NSString *)string withConfiguration:(WKFindConfiguration *)configuration completionHandler:(void (^)(WKFindResult *))completionHandler {
    WKLater(^{ completionHandler([WKFindResult alloc]); });
}
- (NSPrintOperation *)printOperationWithPrintInfo:(NSPrintInfo *)info { return [NSPrintOperation printOperationWithView:self printInfo:info]; }

/// The data of a view without pages: an empty property list.
static NSData *NoData(void) { return [NSPropertyListSerialization dataWithPropertyList:@{} format:NSPropertyListBinaryFormat_v1_0 options:0 error:NULL]; }
- (void)fetchDataOfTypes:(WKWebViewDataType)types completionHandler:(void (^)(NSData *, NSError *))completionHandler {
    WKLater(^{ completionHandler(NoData(), nil); });
}
- (void)restoreData:(NSData *)data completionHandler:(void (^)(NSError *))completionHandler {
    BOOL isData = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL] != nil;
    WKLater(^{ completionHandler(isData ? nil : WKMakeError(WKErrorUnknown, @"This isn't the data of a view.")); });
}
- (id)interactionState { return _interactionState ?: NoData(); }
- (void)setInteractionState:(id)state { _interactionState = [state copy]; }

// MARK: Downloads

/// It starts when whoever gets it had the time to set its delegate.
- (void)begin:(WKDownload *)download then:(void (^)(WKDownload *))completionHandler {
    WKLater(^{
        completionHandler(download);
        [download start];
    });
}
- (void)startDownloadUsingRequest:(NSURLRequest *)request completionHandler:(void (^)(WKDownload *))completionHandler {
    [self begin:[[WKDownload alloc] initWithRequest:request resumeData:nil view:self] then:completionHandler];
}
- (void)resumeDownloadFromResumeData:(NSData *)data completionHandler:(void (^)(WKDownload *))completionHandler {
    [self begin:[[WKDownload alloc] initWithRequest:nil resumeData:data view:self] then:completionHandler];
}
- (void)download:(WKNavigationAction *)action {
    [self startDownloadUsingRequest:action.request completionHandler:^(WKDownload *download) {
        id<WKNavigationDelegate> delegate = self.navigationDelegate;
        if ([delegate respondsToSelector:@selector(webView:navigationAction:didBecomeDownload:)]) [delegate webView:self navigationAction:action didBecomeDownload:download];
    }];
}

// MARK: Looks

/// QUIRK: it is never nil. Observed on macOS 27.0; `testView` pins it.
- (NSString *)customUserAgent { return _customUserAgent ?: @""; }
// QUIRK: programs read and set these two by their names. Observed on macOS 27.0; `testView` pins it, with the text, which doesn't say the real version.
- (NSString *)_userAgent {
    if (self.customUserAgent.length) return self.customUserAgent;
    NSString *common = @"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)", *name = _configuration.applicationNameForUserAgent;
    return name.length ? [NSString stringWithFormat:@"%@ %@", common, name] : common;
}
- (BOOL)_drawsBackground { return _drawsBackground; }
- (void)_setDrawsBackground:(BOOL)draws {
    _drawsBackground = draws;
    self.needsDisplay = YES;
}

- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point { self.magnification = magnification; }
- (NSColor *)underPageBackgroundColor { return _underPageBackgroundColor ?: NSColor.controlBackgroundColor; }
- (void)setUnderPageBackgroundColor:(NSColor *)color { _underPageBackgroundColor = [color copy]; }
- (void)setMinimumViewportInset:(NSEdgeInsets)minimum maximumViewportInset:(NSEdgeInsets)maximum {
    if (minimum.top < 0 || minimum.left < 0 || minimum.bottom < 0 || minimum.right < 0) [NSException raise:NSInvalidArgumentException format:@"minimumViewportInset cannot be negative"];
    if (maximum.top < 0 || maximum.left < 0 || maximum.bottom < 0 || maximum.right < 0) [NSException raise:NSInvalidArgumentException format:@"maximumViewportInset cannot be negative"];
    if (minimum.top + minimum.bottom > maximum.top + maximum.bottom || minimum.left + minimum.right > maximum.left + maximum.right) {
        [NSException raise:NSInvalidArgumentException format:@"minimumViewportInset cannot be larger than maximumViewportInset"];
    }
    _minimumViewportInset = minimum;
    _maximumViewportInset = maximum;
}

- (BOOL)isFlipped { return YES; }
- (BOOL)acceptsFirstResponder { return YES; }
- (BOOL)isOpaque { return _drawsBackground; }
- (void)drawRect:(NSRect)dirtyRect {
    if (!_drawsBackground) return;
    [self.underPageBackgroundColor setFill];
    NSRectFill(dirtyRect);
}

@end

@implementation WKWebView (WKIBActions)

- (void)goBack:(id)sender { [self goBack]; }
- (void)goForward:(id)sender { [self goForward]; }
- (void)reload:(id)sender { [self reload]; }
- (void)reloadFromOrigin:(id)sender { [self reloadFromOrigin]; }
- (void)stopLoading:(id)sender { [self stopLoading]; }
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item {
    if (item.action == @selector(goBack:)) return self.canGoBack;
    if (item.action == @selector(goForward:)) return self.canGoForward;
    return YES;
}

@end

@implementation WKWebView (WKDeprecated)
- (NSArray *)certificateChain { return @[]; }
@end
