#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>

@class NSURL;
@class UTType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_name("BEDownloadMonitor.Location"))) API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, watchos, tvos, visionos) __attribute__((visibility("default")))
@interface BEDownloadMonitorLocation : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) NSURL * _Nonnull url;
@property (readonly) NSData * _Nonnull bookmarkData;
@end

__attribute__((swift_private)) API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, watchos, tvos, visionos) __attribute__((visibility("default")))
@interface BEDownloadMonitor : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithSourceURL:(nonnull NSURL *)sourceURL destinationURL:(nonnull NSURL *)destinationURL observedProgress:(nonnull NSProgress *)observedProgress liveActivityAccessToken:(nonnull NSData *)liveActivityAccessToken;
- (void)useDownloadsFolderWithPlaceholderType:(nullable UTType *)type finalFileCreatedHandler:(nonnull void (^)(BEDownloadMonitorLocation * _Nullable))finalFileCreatedHandler;
- (void)beginMonitoring:(nonnull void (^)(BEDownloadMonitorLocation * _Nullable __strong, NSError * _Nullable))completion;
- (void)resumeMonitoring:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@property (readonly) NSUUID *identifier NS_SWIFT_NAME(id) __attribute__((swift_name("id")));
@property (readonly) NSURL * _Nonnull sourceURL;
@property (readonly) NSURL * _Nonnull destinationURL;
+ (nullable NSData *)createAccessToken;
@end

#ifdef __cplusplus
}
#endif
