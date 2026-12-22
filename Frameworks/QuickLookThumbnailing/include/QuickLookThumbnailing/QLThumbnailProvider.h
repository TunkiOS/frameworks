#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class QLFileThumbnailRequest;
@class QLThumbnailReply;

#ifdef __cplusplus
extern "C" {
#endif

/// The main object of a thumbnail extension.
API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailProvider : NSObject
/// Answers a request with a thumbnail or an error. Subclasses override it.
- (void)provideThumbnailForFileRequest:(nonnull QLFileThumbnailRequest *)request completionHandler:(nonnull void (^)(QLThumbnailReply * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_name("provideThumbnail(for:_:)")));
@end

#ifdef __cplusplus
}
#endif
