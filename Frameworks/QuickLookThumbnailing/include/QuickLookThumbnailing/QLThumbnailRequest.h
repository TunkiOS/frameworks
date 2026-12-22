#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLFileThumbnailRequest : NSObject
@property (readonly, nonatomic) CGSize maximumSize;
@property (readonly, nonatomic) CGSize minimumSize;
@property (readonly, nonatomic) CGFloat scale;
@property (readonly, copy, nonatomic) NSURL * _Nonnull fileURL;
@end

#ifdef __cplusplus
}
#endif
