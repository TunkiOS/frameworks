#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos)
@protocol BADownloaderExtension <NSObject>
@optional
- (nonnull NSSet<BADownload *> *)downloadsForRequest:(BAContentRequest)contentRequest manifestURL:(nonnull NSURL *)manifestURL extensionInfo:(nonnull BAAppExtensionInfo *)extensionInfo;
- (void)backgroundDownload:(nonnull BADownload *)download didReceiveChallenge:(nonnull NSURLAuthenticationChallenge *)challenge completionHandler:(nonnull void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler;
- (void)backgroundDownload:(nonnull BADownload *)download failedWithError:(nonnull NSError *)error;
- (void)backgroundDownload:(nonnull BADownload *)download finishedWithFileURL:(nonnull NSURL *)fileURL;
- (void)extensionWillTerminate API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
