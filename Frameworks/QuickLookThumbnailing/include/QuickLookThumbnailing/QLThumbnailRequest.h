#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a thumbnail extension is asked for.
API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLFileThumbnailRequest : NSObject
/// The largest size in points.
@property (readonly, nonatomic) CGSize maximumSize;
/// The smallest size in points.
@property (readonly, nonatomic) CGSize minimumSize;
/// How many pixels there are to a point.
@property (readonly, nonatomic) CGFloat scale;
/// The file.
@property (readonly, copy, nonatomic) NSURL * _Nonnull fileURL;
@end

#ifdef __cplusplus
}
#endif
