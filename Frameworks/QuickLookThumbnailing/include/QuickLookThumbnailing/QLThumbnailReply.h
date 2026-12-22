#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailReply : NSObject
@property (copy, nonatomic) NSString * _Nonnull extensionBadge API_AVAILABLE(ios(15.0), macos(12.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)replyWithContextSize:(CGSize)contextSize drawingBlock:(nonnull BOOL (^)(CGContextRef _Nonnull))drawingBlock;
+ (nonnull instancetype)replyWithContextSize:(CGSize)contextSize currentContextDrawingBlock:(nonnull BOOL (^)(void))drawingBlock;
+ (nonnull instancetype)replyWithImageFileURL:(nonnull NSURL *)fileURL;
@end

#ifdef __cplusplus
}
#endif
