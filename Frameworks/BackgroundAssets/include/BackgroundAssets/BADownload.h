#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BADownloadState : NSInteger;
typedef enum BADownloadState BADownloadState;

/// How far a download is.
enum __attribute__((swift_name("BADownload.State"))) BADownloadState : NSInteger {
    /// It failed.
    BADownloadStateFailed = -1,
    /// It has not been scheduled.
    BADownloadStateCreated = 0,
    /// It waits for its turn.
    BADownloadStateWaiting,
    /// It is going on.
    BADownloadStateDownloading,
    /// The file is here.
    BADownloadStateFinished
};
/// Which downloads come first. Those with a higher number do.
typedef NSInteger BADownloaderPriority __attribute__((swift_wrapper(struct))) __attribute__((swift_name("BADownload.Priority")));
/// The lowest priority.
extern const BADownloaderPriority BADownloaderPriorityMin API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// The priority of a download that says nothing else.
extern const BADownloaderPriority BADownloaderPriorityDefault API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// The highest priority.
extern const BADownloaderPriority BADownloaderPriorityMax API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);

/// A file that is downloaded by the system.
API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BADownload : NSObject <NSCoding, NSSecureCoding, NSCopying>
/// How far it is.
@property (readonly, nonatomic) BADownloadState state API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// What the program calls it.
@property (readonly, nonatomic) NSString *identifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// What tells it from all other downloads.
@property (readonly, nonatomic) NSString *uniqueIdentifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// Which downloads come first.
@property (readonly) BADownloaderPriority priority API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// Whether the program can't be opened without it.
@property (readonly) BOOL isEssential API_AVAILABLE(ios(16.4), macos(13.3), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// The same download, without which the program can be opened.
- (nonnull instancetype)copyAsNonEssential API_AVAILABLE(macos(13.3), ios(16.4), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("removingEssential()")));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
