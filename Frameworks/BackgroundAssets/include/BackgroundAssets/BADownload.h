#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BADownloadState : NSInteger;
typedef enum BADownloadState BADownloadState;

enum __attribute__((swift_name("BADownload.State"))) BADownloadState : NSInteger {
    BADownloadStateFailed = -1,
    BADownloadStateCreated = 0,
    BADownloadStateWaiting,
    BADownloadStateDownloading,
    BADownloadStateFinished
};
typedef NSInteger BADownloaderPriority __attribute__((swift_wrapper(struct))) __attribute__((swift_name("BADownload.Priority")));
extern const BADownloaderPriority BADownloaderPriorityMin API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
extern const BADownloaderPriority BADownloaderPriorityDefault API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
extern const BADownloaderPriority BADownloaderPriorityMax API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BADownload : NSObject <NSCoding, NSSecureCoding, NSCopying>
@property (readonly, nonatomic) BADownloadState state API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSString *identifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSString *uniqueIdentifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
@property (readonly) BADownloaderPriority priority API_AVAILABLE(ios(16.1), macos(13.0), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
@property (readonly) BOOL isEssential API_AVAILABLE(ios(16.4), macos(13.3), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)copyAsNonEssential API_AVAILABLE(macos(13.3), ios(16.4), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) __attribute__((swift_name("removingEssential()")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
