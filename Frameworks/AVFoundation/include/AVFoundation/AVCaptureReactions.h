#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <CoreMedia/CoreMedia.h>
#import <Foundation/Foundation.h>

/// An effect that a gesture can start.
typedef NSString *AVCaptureReactionType __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// The effect with this: thumbs up.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeThumbsUp API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: thumbs down.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeThumbsDown API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: balloons.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeBalloons API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: heart.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeHeart API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: fireworks.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeFireworks API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: rain.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeRain API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: confetti.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeConfetti API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The effect with this: lasers.
extern AVCaptureReactionType _Nonnull AVCaptureReactionTypeLasers API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
extern NSString * _Nonnull AVCaptureReactionSystemImageNameForType(AVCaptureReactionType _Nonnull reactionType) __attribute__((swift_name("getter:AVCaptureReactionType.systemImageName(self:)"))) API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureReactionEffectState : NSObject
@property (readonly, nonatomic, nonnull) AVCaptureReactionType reactionType API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CMTime startTime API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) CMTime endTime API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
