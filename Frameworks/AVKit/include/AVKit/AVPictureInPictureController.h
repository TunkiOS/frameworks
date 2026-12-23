#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKitDefines.h>

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
@class UITraitCollection;
#endif
@class AVPictureInPictureControllerContentSource;
@protocol AVPictureInPictureControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Shows a video in a small window above all others. There is no such window here, which
/// `isPictureInPictureSupported` says.
API_AVAILABLE(ios(9.0), macos(10.15), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPictureInPictureController : NSObject
/// Whether there is picture in picture. There is none.
+ (BOOL)isPictureInPictureSupported;
#if TARGET_OS_OSX
/// The image of a button that starts it.
@property (readonly, nonatomic, class) NSImage * _Nonnull pictureInPictureButtonStartImage;
/// The image of a button that stops it.
@property (readonly, nonatomic, class) NSImage * _Nonnull pictureInPictureButtonStopImage;
#else
/// The image of a button that starts it.
+ (nonnull UIImage *)pictureInPictureButtonStartImageCompatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection;
/// The image of a button that stops it.
+ (nonnull UIImage *)pictureInPictureButtonStopImageCompatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection;
/// The image of a button that starts it.
@property (readonly, nonatomic, class) UIImage * _Nonnull pictureInPictureButtonStartImage API_AVAILABLE(ios(13.0), tvos(14.0), visionos(1.0));
/// The image of a button that stops it.
@property (readonly, nonatomic, class) UIImage * _Nonnull pictureInPictureButtonStopImage API_AVAILABLE(ios(13.0), tvos(14.0), visionos(1.0));
#endif
/// Makes a controller for a source.
- (nonnull instancetype)initWithContentSource:(nonnull AVPictureInPictureControllerContentSource *)contentSource API_AVAILABLE(ios(15.0), tvos(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((objc_designated_initializer));
/// Makes one for the layer of a player.
- (nullable instancetype)initWithPlayerLayer:(nonnull AVPlayerLayer *)playerLayer;
/// What is shown.
@property (nonatomic, strong, nullable) AVPictureInPictureControllerContentSource *contentSource API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The layer, if the video is a player's.
@property (readonly, nonatomic) AVPlayerLayer * _Nonnull playerLayer;
/// What hears how it goes.
@property (nonatomic, weak, nullable) id<AVPictureInPictureControllerDelegate> delegate;
/// Starts it. Here it fails, which the delegate is told.
- (void)startPictureInPicture;
/// Stops it.
- (void)stopPictureInPicture;
/// Whether it could start now. It can't.
@property (readonly, getter=isPictureInPicturePossible, nonatomic) BOOL pictureInPicturePossible;
/// Whether the small window is there.
@property (readonly, getter=isPictureInPictureActive, nonatomic) BOOL pictureInPictureActive;
/// Whether the small window is there and hidden.
@property (readonly, getter=isPictureInPictureSuspended, nonatomic) BOOL pictureInPictureSuspended;
/// Whether another program's can be stopped.
@property (readonly, nonatomic) BOOL canStopPictureInPicture API_AVAILABLE(tvos(14.0)) API_UNAVAILABLE(ios, macos, watchos, visionos);
/// Whether the user is kept from skipping.
@property (nonatomic) BOOL requiresLinearPlayback API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether picture in picture starts when the program goes to the background. It never does here.
@property (nonatomic) BOOL canStartPictureInPictureAutomaticallyFromInline API_AVAILABLE(ios(14.2), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

/// What picture in picture shows.
API_AVAILABLE(ios(15.0), tvos(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("AVPictureInPictureController.ContentSource")))
@interface AVPictureInPictureControllerContentSource : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes one for the layer of a player.
- (nonnull instancetype)initWithPlayerLayer:(nonnull AVPlayerLayer *)playerLayer;
/// The layer, if the video is a player's.
@property (readonly, nonatomic, nullable) AVPlayerLayer *playerLayer;
@end

/// What hears how picture in picture goes.
API_AVAILABLE(ios(9.0), macos(10.15), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVPictureInPictureControllerDelegate <NSObject>
@optional
/// It is about to start.
- (void)pictureInPictureControllerWillStartPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
/// It has started.
- (void)pictureInPictureControllerDidStartPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
/// It could not start.
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController failedToStartPictureInPictureWithError:(nonnull NSError *)error;
/// It is about to stop.
- (void)pictureInPictureControllerWillStopPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
/// It has stopped.
- (void)pictureInPictureControllerDidStopPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
/// It stops: bring back what was there, and say whether that worked.
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
@end

#ifdef __cplusplus
}
#endif
