#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKDownload;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKDownloadRedirectPolicy : NSInteger;
typedef enum WKDownloadRedirectPolicy WKDownloadRedirectPolicy;

enum __attribute__((swift_name("WKDownload.RedirectPolicy"))) API_AVAILABLE(macos(11.3), ios(14.5)) WKDownloadRedirectPolicy : NSInteger {
    WKDownloadRedirectPolicyCancel,
    WKDownloadRedirectPolicyAllow
};
enum __attribute__((enum_extensibility(open))) WKDownloadPlaceholderPolicy : NSInteger;
typedef enum WKDownloadPlaceholderPolicy WKDownloadPlaceholderPolicy;

enum __attribute__((swift_name("WKDownload.PlaceholderPolicy"))) API_AVAILABLE(ios(18.2), visionos(2.2)) WKDownloadPlaceholderPolicy : NSInteger {
    WKDownloadPlaceholderPolicyDisable,
    WKDownloadPlaceholderPolicyEnable
};

@protocol WKDownloadDelegate <NSObject>
- (void)download:(nonnull WKDownload *)download decideDestinationUsingResponse:(nonnull NSURLResponse *)response suggestedFilename:(nonnull NSString *)suggestedFilename completionHandler:(nonnull void (^)(NSURL * _Nullable))completionHandler;
@optional
- (void)download:(nonnull WKDownload *)download willPerformHTTPRedirection:(nonnull NSHTTPURLResponse *)response newRequest:(nonnull NSURLRequest *)request decisionHandler:(nonnull void (^)(WKDownloadRedirectPolicy))decisionHandler __attribute__((swift_async_name("download(_:decidedPolicyForHTTPRedirection:newRequest:)"))) __attribute__((swift_async(not_swift_private, 4)));
- (void)download:(nonnull WKDownload *)download didReceiveAuthenticationChallenge:(nonnull NSURLAuthenticationChallenge *)challenge completionHandler:(nonnull void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler __attribute__((swift_async_name("download(_:respondTo:)")));
- (void)downloadDidFinish:(nonnull WKDownload *)download;
- (void)download:(nonnull WKDownload *)download didFailWithError:(nonnull NSError *)error resumeData:(nullable NSData *)resumeData;
- (void)download:(nonnull WKDownload *)download decidePlaceholderPolicy:(nonnull void (^)(WKDownloadPlaceholderPolicy, NSURL * _Nullable))completionHandler __attribute__((swift_async_name("placeholderPolicy(forDownload:)"))) API_AVAILABLE(ios(18.2), visionos(2.2));
- (void)download:(nonnull WKDownload *)download didReceivePlaceholderURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(ios(18.2), visionos(2.2));
- (void)download:(nonnull WKDownload *)download didReceiveFinalURL:(nonnull NSURL *)url API_AVAILABLE(ios(18.2), visionos(2.2));
@end

#ifdef __cplusplus
}
#endif
