#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKitDefines.h>

@class NSImage;
@class AVPictureInPictureControllerContentSource;
@protocol AVPictureInPictureControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.15), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPictureInPictureController : NSObject
+ (BOOL)isPictureInPictureSupported;
@property (readonly, nonatomic, class) NSImage * _Nonnull pictureInPictureButtonStartImage;
@property (readonly, nonatomic, class) NSImage * _Nonnull pictureInPictureButtonStopImage;
- (nonnull instancetype)initWithContentSource:(nonnull AVPictureInPictureControllerContentSource *)contentSource API_AVAILABLE(ios(15.0), tvos(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithPlayerLayer:(nonnull AVPlayerLayer *)playerLayer;
@property (nonatomic, strong, nullable) AVPictureInPictureControllerContentSource *contentSource API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) AVPlayerLayer * _Nonnull playerLayer;
@property (nonatomic, weak, nullable) id<AVPictureInPictureControllerDelegate> delegate;
- (void)startPictureInPicture;
- (void)stopPictureInPicture;
@property (readonly, getter=isPictureInPicturePossible, nonatomic) BOOL pictureInPicturePossible;
@property (readonly, getter=isPictureInPictureActive, nonatomic) BOOL pictureInPictureActive;
@property (readonly, getter=isPictureInPictureSuspended, nonatomic) BOOL pictureInPictureSuspended;
@property (readonly, nonatomic) BOOL canStopPictureInPicture API_AVAILABLE(tvos(14.0)) API_UNAVAILABLE(ios, macos, watchos, visionos);
@property (nonatomic) BOOL requiresLinearPlayback API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL canStartPictureInPictureAutomaticallyFromInline API_AVAILABLE(ios(14.2), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(15.0), tvos(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("AVPictureInPictureController.ContentSource")))
@interface AVPictureInPictureControllerContentSource : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithPlayerLayer:(nonnull AVPlayerLayer *)playerLayer;
@property (readonly, nonatomic, nullable) AVPlayerLayer *playerLayer;
@end

API_AVAILABLE(ios(9.0), macos(10.15), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVPictureInPictureControllerDelegate <NSObject>
@optional
- (void)pictureInPictureControllerWillStartPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
- (void)pictureInPictureControllerDidStartPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController failedToStartPictureInPictureWithError:(nonnull NSError *)error;
- (void)pictureInPictureControllerWillStopPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
- (void)pictureInPictureControllerDidStopPictureInPicture:(nonnull AVPictureInPictureController *)pictureInPictureController;
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
@end

#ifdef __cplusplus
}
#endif
