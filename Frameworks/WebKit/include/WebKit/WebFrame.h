#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <JavaScriptCore/JSBase.h>
#import <WebKit/WebKitAvailability.h>

@class DOMDocument;
@class DOMHTMLElement;
@class JSContext;
@class NSURLRequest;
@class WebArchive;
@class WebDataSource;
@class WebFramePrivate;
@class WebFrameView;
@class WebScriptObject;
@class WebView;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebFrame : NSObject {
@private
    WebFramePrivate *_private;
}
- (instancetype)initWithName:(NSString *)name webFrameView:(WebFrameView *)view webView:(WebView *)webView;
@property (readonly, copy, nonatomic) NSString *name;
@property (readonly, nonatomic, strong) WebView *webView;
@property (readonly, nonatomic, strong) WebFrameView *frameView;
@property (readonly, nonatomic, strong) DOMDocument *DOMDocument;
@property (readonly, nonatomic, strong) DOMHTMLElement *frameElement;
- (void)loadRequest:(NSURLRequest *)request;
- (void)loadData:(NSData *)data MIMEType:(NSString *)MIMEType textEncodingName:(NSString *)encodingName baseURL:(NSURL *)URL;
- (void)loadHTMLString:(NSString *)string baseURL:(NSURL *)URL;
- (void)loadAlternateHTMLString:(NSString *)string baseURL:(NSURL *)baseURL forUnreachableURL:(NSURL *)unreachableURL;
- (void)loadArchive:(WebArchive *)archive;
@property (readonly, nonatomic, strong) WebDataSource *dataSource;
@property (readonly, nonatomic, strong) WebDataSource *provisionalDataSource;
- (void)stopLoading;
- (void)reload;
- (void)reloadFromOrigin;
- (WebFrame *)findFrameNamed:(NSString *)name;
@property (readonly, nonatomic, strong) WebFrame *parentFrame;
@property (readonly, copy, nonatomic) NSArray *childFrames;
@property (readonly, nonatomic, strong) WebScriptObject *windowObject;
@property (readonly, nonatomic) JSGlobalContextRef globalContext;
@property (readonly, nonatomic, strong) JSContext *javaScriptContext;
@end

#ifdef __cplusplus
}
#endif
