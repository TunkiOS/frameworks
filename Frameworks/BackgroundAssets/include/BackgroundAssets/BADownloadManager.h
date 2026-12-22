#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos)
@protocol BADownloadManagerDelegate <NSObject>
@optional
- (void)downloadDidBegin:(nonnull BADownload *)download;
- (void)downloadDidPause:(nonnull BADownload *)download;
- (void)download:(nonnull BADownload *)download didWriteBytes:(int64_t)bytesWritten totalBytesWritten:(int64_t)totalBytesWritten totalBytesExpectedToWrite:(int64_t)totalExpectedBytes;
- (void)download:(nonnull BADownload *)download didReceiveChallenge:(nonnull NSURLAuthenticationChallenge *)challenge completionHandler:(nonnull void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler;
- (void)download:(nonnull BADownload *)download failedWithError:(nonnull NSError *)error;
- (void)download:(nonnull BADownload *)download finishedWithFileURL:(nonnull NSURL *)fileURL;
@end

API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BADownloadManager : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, strong, class) BADownloadManager *sharedManager __attribute__((swift_name("shared"))) API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
@property (weak, nullable) id<BADownloadManagerDelegate> delegate API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
- (nullable NSArray<BADownload *> *)fetchCurrentDownloads:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.3), ios(16.4), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
- (void)fetchCurrentDownloadsWithCompletionHandler:(nonnull void (^)(NSArray<BADownload *> * _Nonnull __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("fetchCurrentDownloads(completionHandler:)"))) __attribute__((swift_async_name("getter:currentDownloads()")));
- (BOOL)scheduleDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
- (void)performWithExclusiveControl:(nonnull void (^)(BOOL, NSError * _Nullable))performHandler API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("withExclusiveControl(_:)"))) __attribute__((swift_async(none)));
- (void)performWithExclusiveControlBeforeDate:(nonnull NSDate *)date performHandler:(nonnull void (^)(BOOL, NSError * _Nullable))performHandler API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("withExclusiveControl(beforeDate:perform:)"))) __attribute__((swift_async(none)));
- (BOOL)startForegroundDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
- (BOOL)cancelDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
