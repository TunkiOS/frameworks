#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <Foundation/NSURLDownload.h>

@class NSWindow;
@class WebDownloadInternal;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface WebDownload : NSURLDownload {
@private
    WebDownloadInternal *_webInternal;
}
@end

API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@protocol WebDownloadDelegate <NSURLDownloadDelegate>
@optional
- (NSWindow *)downloadWindowForAuthenticationSheet:(WebDownload *)download;
@end

#ifdef __cplusplus
}
#endif
