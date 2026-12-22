#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKFrameInfo;
@class WKNavigation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKNavigationResponse : NSObject
@property (readonly, getter=isForMainFrame, nonatomic) BOOL forMainFrame;
@property (readonly, copy, nonatomic) NSURLResponse * _Nonnull response;
@property (readonly, nonatomic) BOOL canShowMIMEType;
@property (readonly, nonatomic, nullable) WKNavigation *mainFrameNavigation API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
