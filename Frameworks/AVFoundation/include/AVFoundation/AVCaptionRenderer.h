#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaption.h>
#import <QuartzCore/QuartzCore.h>
#import <AVFoundation/AVTextStyleRule.h>

@class AVCaptionRendererScene;
@class AVCaptionRendererInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(18.0), tvos(26.4), visionos(26.4), macCatalyst(15.0)) API_UNAVAILABLE(watchos)
@interface AVCaptionRenderer : NSObject {
@private
    AVCaptionRendererInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (copy, nonatomic) NSArray<AVCaption *> * _Nonnull captions API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (nonatomic) CGRect bounds API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos);
- (nonnull NSArray<AVCaptionRendererScene *> *)captionSceneChangesInRange:(CMTimeRange)consideredTimeRange API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
- (void)renderInContext:(nonnull CGContextRef)ctx forTime:(CMTime)time API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4)) API_UNAVAILABLE(watchos)
@interface AVCaptionRenderer(AVCaptionRenderer_CaptionPreview)
+ (nonnull NSAttributedString *)captionPreviewForProfileID:(nonnull NSString *)profileID extendedLanguageTag:(nullable NSString *)extendedLanguageTag renderSize:(CGSize)renderSize;
@end

@class AVCaptionRendererSceneInternal;

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaptionRendererScene : NSObject <NSCopying> {
@private
    AVCaptionRendererSceneInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The part of the time that it is about.
@property (readonly, nonatomic) CMTimeRange timeRange;
@property (readonly, nonatomic) BOOL hasActiveCaptions;
@property (readonly, nonatomic) BOOL needsPeriodicRefresh;
@end

#ifdef __cplusplus
}
#endif
