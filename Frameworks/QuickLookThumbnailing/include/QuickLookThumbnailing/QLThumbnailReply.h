#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a thumbnail extension answers.
API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailReply : NSObject
/// Text for the badge of the thumbnail.
@property (copy, nonatomic) NSString * _Nonnull extensionBadge API_AVAILABLE(ios(15.0), macos(12.0));
/// Not for programs: use one of the class's methods.
- (nonnull instancetype)init __attribute__((unavailable));
/// Answers with a drawing in the context that the block is given. The block returns whether it worked.
+ (nonnull instancetype)replyWithContextSize:(CGSize)contextSize drawingBlock:(nonnull BOOL (^)(CGContextRef _Nonnull))drawingBlock;
/// Answers with a drawing in the current context. The block returns whether it worked.
+ (nonnull instancetype)replyWithContextSize:(CGSize)contextSize currentContextDrawingBlock:(nonnull BOOL (^)(void))drawingBlock;
/// Answers with an image file.
+ (nonnull instancetype)replyWithImageFileURL:(nonnull NSURL *)fileURL;
@end

#ifdef __cplusplus
}
#endif
