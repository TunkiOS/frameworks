#import "Internal.h"

// What views tell their delegates about.

@implementation WKSecurityOrigin
@synthesize protocol = _protocol, host = _host, port = _port;
@end

@implementation WKFrameInfo

+ (instancetype)mainFrameOfView:(WKWebView *)view address:(NSURL *)address {
    WKFrameInfo *frame = [self alloc];
    frame->_mainFrame = YES;
    frame->_request = [NSURLRequest requestWithURL:address ?: [NSURL URLWithString:@"about:blank"]];
    frame->_webView = view;
    WKSecurityOrigin *origin = frame->_securityOrigin = [WKSecurityOrigin alloc];
    // A page of no site has empty names.
    BOOL hasSite = address.host.length > 0;
    origin.protocol = hasSite ? address.scheme : @"";
    origin.host = hasSite ? address.host : @"";
    origin.port = address.port.integerValue;
    return frame;
}
- (id)copyWithZone:(NSZone *)zone { return self; }

@end

@implementation WKNavigation
@synthesize effectiveContentMode = _effectiveContentMode;
@end

@implementation WKNavigationAction

+ (instancetype)actionWithRequest:(NSURLRequest *)request frame:(WKFrameInfo *)frame navigation:(WKNavigation *)navigation {
    WKNavigationAction *action = [self new];
    action->_request = [request copy];
    action->_sourceFrame = action->_targetFrame = frame;
    action->_navigationType = WKNavigationTypeOther;
    action->_mainFrameNavigation = navigation;
    return action;
}

@end

@implementation WKNavigationResponse
@end

@implementation WKBackForwardListItem
@end

/// The pages a view was on. It has none until an engine shows some.
@implementation WKBackForwardList
- (WKBackForwardListItem *)itemAtIndex:(NSInteger)index { return nil; }
- (NSArray<WKBackForwardListItem *> *)backList { return @[]; }
- (NSArray<WKBackForwardListItem *> *)forwardList { return @[]; }
@end
