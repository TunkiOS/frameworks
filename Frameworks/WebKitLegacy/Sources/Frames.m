#import "Internal.h"

@implementation WebDataSource {
    __weak WebFrame *_webFrame;
    NSMutableArray<WebResource *> *_subresources;
}
@synthesize initialRequest = _initialRequest, request = _request, unreachableURL = _unreachableURL, loading = _loading;

- (instancetype)initWithRequest:(NSURLRequest *)request {
    if ((self = [super init])) {
        _initialRequest = [request copy];
        _subresources = [NSMutableArray new];
    }
    return self;
}
- (instancetype)initWithRequest:(NSURLRequest *)request frame:(WebFrame *)frame unreachableURL:(NSURL *)url {
    if ((self = [self initWithRequest:request])) {
        _webFrame = frame;
        _request = [request mutableCopy];
        _unreachableURL = url;
    }
    return self;
}

- (WebFrame *)webFrame { return _webFrame; }

// Nothing comes of a load, so there are only the resources that somebody adds.
- (NSData *)data { return nil; }
- (NSURLResponse *)response { return nil; }
- (id<WebDocumentRepresentation>)representation { return nil; }
- (NSString *)pageTitle { return nil; }
- (NSString *)textEncodingName { return nil; }
- (WebResource *)mainResource { return nil; }
- (WebArchive *)webArchive { return nil; }
- (NSArray *)subresources { return [_subresources copy]; }
- (WebResource *)subresourceForURL:(NSURL *)url {
    for (WebResource *resource in _subresources) if ([resource.URL isEqual:url]) return resource;
    return nil;
}
- (void)addSubresource:(WebResource *)resource {
    if (resource) [_subresources addObject:resource];
}

@end

/// Takes a policy delegate's answer, once.
__attribute__((visibility("hidden")))
@interface WLPolicyListener : NSObject <WebPolicyDecisionListener>
@property (nonatomic, copy) void (^answer)(BOOL isLoaded);
@end

@implementation WLPolicyListener

- (void)answer:(BOOL)isLoaded {
    void (^answer)(BOOL) = self.answer;
    self.answer = nil;
    if (answer) answer(isLoaded);
}
- (void)use { [self answer:YES]; }
/// Nothing comes of a download either.
- (void)download { [self answer:NO]; }
- (void)ignore { [self answer:NO]; }

@end

/// Asks the policy delegate about loads, starts them, and says that they failed: there is no engine to show a page. The order of the calls
/// and notifications is as Apple's for a load that fails, on macOS 27.0; `testLoading` pins it.
@implementation WebFrame {
    WLPolicyListener *_listener;
    WebScriptObject *_window;
    __weak WebView *_webView;
}
@synthesize name = _name, frameView = _frameView, provisionalDataSource = _provisionalDataSource;

- (instancetype)initWithName:(NSString *)name webFrameView:(WebFrameView *)view webView:(WebView *)webView {
    if ((self = [super init])) {
        _name = [name copy] ?: @"";
        _frameView = view;
        _webView = webView;
        _window = [[WebScriptObject alloc] initForWindow];
        [view attachToFrame:self];
    }
    return self;
}

- (WebView *)webView { return _webView; }

- (void)loadRequest:(NSURLRequest *)request {
    if (request.URL) [self load:request type:WebNavigationTypeOther unreachableURL:nil];
}
/// Loads what the program has the data of.
- (void)loadContentAt:(NSURL *)url unreachableURL:(NSURL *)unreachable {
    [self load:[NSURLRequest requestWithURL:url ?: [NSURL URLWithString:@"about:blank"]] type:WebNavigationTypeOther unreachableURL:unreachable];
}
- (void)loadData:(NSData *)data MIMEType:(NSString *)type textEncodingName:(NSString *)encoding baseURL:(NSURL *)url { [self loadContentAt:url unreachableURL:nil]; }
- (void)loadHTMLString:(NSString *)string baseURL:(NSURL *)url { [self loadContentAt:url unreachableURL:nil]; }
- (void)loadAlternateHTMLString:(NSString *)string baseURL:(NSURL *)url forUnreachableURL:(NSURL *)unreachable { [self loadContentAt:url unreachableURL:unreachable]; }
- (void)loadArchive:(WebArchive *)archive { [self loadContentAt:archive.mainResource.URL unreachableURL:nil]; }

- (void)load:(NSURLRequest *)request type:(WebNavigationType)type unreachableURL:(NSURL *)unreachable {
    [self stopLoading];
    WebView *webView = self.webView;
    id<WebPolicyDelegate> delegate = webView.policyDelegate;
    if (![delegate respondsToSelector:@selector(webView:decidePolicyForNavigationAction:request:frame:decisionListener:)]) {
        [self start:request unreachableURL:unreachable];
        return;
    }
    WLPolicyListener *listener = [WLPolicyListener new];
    __weak WebFrame *weakSelf = self;
    listener.answer = ^(BOOL isLoaded) {
        WebFrame *frame = weakSelf;
        if (!frame) return;
        frame->_listener = nil;
        if (isLoaded) [frame start:request unreachableURL:unreachable];
    };
    _listener = listener;
    NSDictionary *action = @{WebActionNavigationTypeKey: @(type), WebActionModifierFlagsKey: @0, WebActionOriginalURLKey: request.URL};
    [delegate webView:webView decidePolicyForNavigationAction:action request:request frame:self decisionListener:listener];
}

static NSError *Failure(NSString *domain, NSInteger code, NSString *text, NSURL *url) {
    return [NSError errorWithDomain:domain code:code userInfo:@{NSLocalizedDescriptionKey: text, NSURLErrorFailingURLErrorKey: url, NSURLErrorFailingURLStringErrorKey: url.absoluteString}];
}
/// Whether something here loads addresses like this one.
static BOOL CanLoad(NSURLRequest *request) {
    return [@[@"about", @"data"] containsObject:request.URL.scheme.lowercaseString ?: @""] || [NSURLConnection canHandleRequest:request];
}

- (void)start:(NSURLRequest *)request unreachableURL:(NSURL *)unreachable {
    WebView *webView = self.webView;
    if (!CanLoad(request)) {
        // QUIRK: only the policy delegate hears of it. Observed on macOS 27.0; `testLoading` pins it.
        id<WebPolicyDelegate> delegate = webView.policyDelegate;
        if ([delegate respondsToSelector:@selector(webView:unableToImplementPolicyWithError:frame:)])
            [delegate webView:webView unableToImplementPolicyWithError:Failure(WebKitErrorDomain, WebKitErrorCannotShowURL, @"The URL can\u2019t be shown", request.URL) frame:self];
        return;
    }
    WebDataSource *source = [[WebDataSource alloc] initWithRequest:request frame:self unreachableURL:unreachable];
    _provisionalDataSource = source;
    [webView setProgress:0.1 notification:WebViewProgressStartedNotification];
    id<WebFrameLoadDelegate> delegate = webView.frameLoadDelegate;
    if ([delegate respondsToSelector:@selector(webView:didStartProvisionalLoadForFrame:)]) [delegate webView:webView didStartProvisionalLoadForFrame:self];
    if (_provisionalDataSource != source) return;
    source.loading = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        dispatch_block_t fail = ^{ [self fail:source error:Failure(NSURLErrorDomain, NSURLErrorNotConnectedToInternet, @"Web views can\u2019t load pages here.", request.URL)]; };
        WebView *view = self.webView;
        if (view) [view whenCallbacksAreAllowed:fail];
        else fail();
    });
}
- (void)fail:(WebDataSource *)source error:(NSError *)error {
    if (!source || _provisionalDataSource != source) return;
    WebView *webView = self.webView;
    source.loading = NO;
    id<WebFrameLoadDelegate> delegate = webView.frameLoadDelegate;
    if ([delegate respondsToSelector:@selector(webView:didFailProvisionalLoadWithError:forFrame:)]) [delegate webView:webView didFailProvisionalLoadWithError:error forFrame:self];
    if (_provisionalDataSource != source) return;
    _provisionalDataSource = nil;
    [webView setProgress:1 notification:WebViewProgressEstimateChangedNotification];
    [webView setProgress:0 notification:WebViewProgressFinishedNotification];
}
- (void)stopLoading {
    _listener.answer = nil;
    _listener = nil;
    NSURL *url = _provisionalDataSource.initialRequest.URL;
    if (url) [self fail:_provisionalDataSource error:[NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCancelled userInfo:@{NSURLErrorFailingURLErrorKey: url, NSURLErrorFailingURLStringErrorKey: url.absoluteString}]];
}

// There is never a page, so there is none to load again, and none with other frames or scripts.
- (void)reload {}
- (void)reloadFromOrigin {}
- (WebDataSource *)dataSource { return nil; }
- (DOMDocument *)DOMDocument { return nil; }
- (DOMHTMLElement *)frameElement { return nil; }
- (WebFrame *)parentFrame { return nil; }
- (NSArray *)childFrames { return @[]; }
- (JSGlobalContextRef)globalContext { return NULL; }
- (JSContext *)javaScriptContext { return nil; }
- (WebScriptObject *)windowObject { return _window; }

- (WebFrame *)findFrameNamed:(NSString *)name {
    BOOL isThis = !name.length || [@[@"_self", @"_top", @"_parent", self.name] containsObject:name];
    return isThis ? self : nil;
}

@end

@implementation WebFrameView {
    __weak WebFrame *_frame;
}
@synthesize allowsScrolling = _allowsScrolling;

- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) _allowsScrolling = YES;
    return self;
}
- (void)attachToFrame:(WebFrame *)frame { _frame = frame; }
- (WebFrame *)webFrame { return _frame; }

- (NSView<WebDocumentView> *)documentView { return nil; }
- (BOOL)canPrintHeadersAndFooters { return YES; }
- (BOOL)documentViewShouldHandlePrint { return NO; }
- (void)printDocumentView {}
- (NSPrintOperation *)printOperationWithPrintInfo:(NSPrintInfo *)info { return nil; }

@end
