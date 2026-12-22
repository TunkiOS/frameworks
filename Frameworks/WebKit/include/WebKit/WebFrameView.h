#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

@class WebDataSource;
@class WebFrame;
@class WebFrameViewPrivate;
@protocol WebDocumentView;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebFrameView : NSView {
@private
    WebFrameViewPrivate *_private;
}
@property (readonly, nonatomic, strong) WebFrame *webFrame;
@property (readonly, nonatomic, strong) NSView<WebDocumentView> *documentView;
@property (nonatomic) BOOL allowsScrolling;
@property (readonly, nonatomic) BOOL canPrintHeadersAndFooters;
- (NSPrintOperation *)printOperationWithPrintInfo:(NSPrintInfo *)printInfo;
@property (readonly, nonatomic) BOOL documentViewShouldHandlePrint;
- (void)printDocumentView;
@end

#ifdef __cplusplus
}
#endif
