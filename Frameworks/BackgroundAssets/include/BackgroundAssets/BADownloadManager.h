#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

/// Follows downloads.
API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos)
@protocol BADownloadManagerDelegate <NSObject>
@optional
/// It has started.
- (void)downloadDidBegin:(nonnull BADownload *)download;
/// It has stopped for now.
- (void)downloadDidPause:(nonnull BADownload *)download;
/// More of the file is here.
- (void)download:(nonnull BADownload *)download didWriteBytes:(int64_t)bytesWritten totalBytesWritten:(int64_t)totalBytesWritten totalBytesExpectedToWrite:(int64_t)totalExpectedBytes;
/// The server wants to know who asks.
- (void)download:(nonnull BADownload *)download didReceiveChallenge:(nonnull NSURLAuthenticationChallenge *)challenge completionHandler:(nonnull void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler;
/// It failed.
- (void)download:(nonnull BADownload *)download failedWithError:(nonnull NSError *)error;
/// The file is here. It has to be moved before the method returns.
- (void)download:(nonnull BADownload *)download finishedWithFileURL:(nonnull NSURL *)fileURL;
@end

/// Schedules downloads and starts them.
API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BADownloadManager : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The manager of the program and its extension.
@property (readonly, strong, class) BADownloadManager *sharedManager __attribute__((swift_name("shared"))) API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// Follows the downloads.
@property (weak, nullable) id<BADownloadManagerDelegate> delegate API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// The downloads that are scheduled or going on.
- (nullable NSArray<BADownload *> *)fetchCurrentDownloads:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.3), ios(16.4), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// Finds the downloads that are scheduled or going on.
- (void)fetchCurrentDownloadsWithCompletionHandler:(nonnull void (^)(NSArray<BADownload *> * _Nonnull __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("fetchCurrentDownloads(completionHandler:)"))) __attribute__((swift_async_name("getter:currentDownloads()")));
/// Leaves it to the system when to download, and returns whether that worked.
- (BOOL)scheduleDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// Calls a block while neither the program nor its extension can do the same.
- (void)performWithExclusiveControl:(nonnull void (^)(BOOL, NSError * _Nullable))performHandler API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("withExclusiveControl(_:)"))) __attribute__((swift_async(none)));
/// Calls a block while neither the program nor its extension can do the same, or with an error if a date passes first.
- (void)performWithExclusiveControlBeforeDate:(nonnull NSDate *)date performHandler:(nonnull void (^)(BOOL, NSError * _Nullable))performHandler API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("withExclusiveControl(beforeDate:perform:)"))) __attribute__((swift_async(none)));
/// Downloads right away, and returns whether that worked. Only the program can, not its extension.
- (BOOL)startForegroundDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// Stops a download, and returns whether that worked.
- (BOOL)cancelDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
