#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKitTypes.h>

@class AVPlaybackSpeed;
@protocol AVPlayerViewDelegate;
@protocol AVPlayerViewPictureInPictureDelegate;
@class AVPlayerView;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVPlayerViewControlsStyle : NSInteger;
typedef enum AVPlayerViewControlsStyle AVPlayerViewControlsStyle;

enum API_AVAILABLE(macos(10.9)) AVPlayerViewControlsStyle : NSInteger {
    AVPlayerViewControlsStyleNone,
    AVPlayerViewControlsStyleInline,
    AVPlayerViewControlsStyleFloating,
    AVPlayerViewControlsStyleMinimal,
    AVPlayerViewControlsStyleDefault = AVPlayerViewControlsStyleInline
};

/// Shows what a player plays, with controls.
API_AVAILABLE(macos(10.9))
@interface AVPlayerView : NSView
/// What plays.
@property (strong, nullable) AVPlayer *player;
/// How the controls look. Here they are the same bar in every style but none.
@property AVPlayerViewControlsStyle controlsStyle;
/// How the video fits the view.
@property (copy) AVLayerVideoGravity videoGravity API_AVAILABLE(macos(10.10));
/// Whether there is a picture to show.
@property (readonly, getter=isReadyForDisplay) BOOL readyForDisplay API_AVAILABLE(macos(10.10));
/// Where the picture is in the view. Empty if there is none.
@property (readonly) NSRect videoBounds API_AVAILABLE(macos(10.10));
/// A view between the video and the controls, for the program's own views.
@property (readonly, nullable) NSView *contentOverlayView API_AVAILABLE(macos(10.10));
/// Whether what plays is told to the system. It is only kept here.
@property BOOL updatesNowPlayingInfoCenter API_AVAILABLE(macos(10.13));
/// What hears about the full screen.
@property (readwrite, nonatomic, weak, nullable) id<AVPlayerViewDelegate> delegate API_AVAILABLE(macos(12.0));
/// The speeds to choose from. An empty list leaves no choice.
@property (copy) NSArray<AVPlaybackSpeed *> *speeds API_AVAILABLE(macos(13.0));
/// The speed that was chosen, or nil if there is no choice.
@property (readonly, nullable) AVPlaybackSpeed *selectedSpeed API_AVAILABLE(macos(13.0));
/// Chooses one of `speeds`, which becomes the player's default rate. Others are ignored.
- (void)selectSpeed:(nonnull AVPlaybackSpeed *)speed API_AVAILABLE(macos(13.0));
/// Whether text and the like may be looked for in a paused picture. Nothing looks here.
@property (nonatomic) BOOL allowsVideoFrameAnalysis API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
/// What may be looked for in a paused picture.
@property (nonatomic) AVVideoFrameAnalysisType videoFrameAnalysisTypes API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
/// Whether the user can zoom.
@property (nonatomic, setter=setAllowsMagnification:) BOOL allowsMagnification API_AVAILABLE(macos(13.0));
/// How far it is zoomed in, from 1 to 64.
@property (nonatomic, setter=setMagnification:) CGFloat magnification API_AVAILABLE(macos(13.0));
/// Zooms in on a point of the view.
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point API_AVAILABLE(macos(13.0));
/// How bright the picture may get. It is only kept here.
@property (assign, readwrite, nonatomic) AVDisplayDynamicRange preferredDisplayDynamicRange API_AVAILABLE(macos(26.0));
@end

/// What the controls have.
@interface AVPlayerView(AVPlayerViewCustomization)
/// Whether there are buttons that go one frame back and forward.
@property BOOL showsFrameSteppingButtons;
/// Whether there is a button to share. It is only kept here.
@property BOOL showsSharingServiceButton;
/// The menu of the actions button. It is only kept here.
@property (nullable) NSMenu *actionPopUpButtonMenu;
/// Whether there is a button for the full screen. It is only kept here.
@property BOOL showsFullScreenToggleButton;
/// Whether timecodes are shown when there are any. It is only kept here.
@property BOOL showsTimecodes API_AVAILABLE(macos(10.15));
@end

enum __attribute__((enum_extensibility(open))) AVPlayerViewTrimResult : NSInteger;
typedef enum AVPlayerViewTrimResult AVPlayerViewTrimResult;

enum API_AVAILABLE(macos(10.9)) AVPlayerViewTrimResult : NSInteger {
    AVPlayerViewTrimOKButton,
    AVPlayerViewTrimCancelButton
};

/// Cutting off the beginning and the end.
@interface AVPlayerView(AVPlayerViewTrimming)
/// Whether what plays can be cut. It can't here.
@property (readonly) BOOL canBeginTrimming;
/// Lets the user cut. Here it is cancelled at once.
- (void)beginTrimmingWithCompletionHandler:(nullable void (^)(AVPlayerViewTrimResult))handler;
@end

/// Chapters.
@interface AVPlayerView(AVPlayerViewChapterIndicator)
/// Shows a chapter's number and title for a moment. Nothing is shown here.
- (void)flashChapterNumber:(NSUInteger)chapterNumber chapterTitle:(nullable NSString *)chapterTitle;
@end

/// Picture in picture.
@interface AVPlayerView(AVPlayerViewPictureInPictureSupport)
/// Whether picture in picture may be used. There is none here.
@property (nonatomic) BOOL allowsPictureInPicturePlayback API_AVAILABLE(macos(10.15));
/// What hears about picture in picture.
@property (nonatomic, weak, nullable) id<AVPlayerViewPictureInPictureDelegate> pictureInPictureDelegate API_AVAILABLE(macos(10.15));
@end

/// What hears about the full screen.
API_AVAILABLE(macos(12.0))
@protocol AVPlayerViewDelegate <NSObject>
@optional
/// The view is about to fill the screen.
- (void)playerViewWillEnterFullScreen:(nonnull AVPlayerView *)playerView;
/// The view fills the screen.
- (void)playerViewDidEnterFullScreen:(nonnull AVPlayerView *)playerView;
/// The view is about to leave the full screen.
- (void)playerViewWillExitFullScreen:(nonnull AVPlayerView *)playerView;
/// The view has left the full screen.
- (void)playerViewDidExitFullScreen:(nonnull AVPlayerView *)playerView;
/// The full screen ends: bring back what was there, and say whether that worked.
- (void)playerView:(nonnull AVPlayerView *)playerView restoreUserInterfaceForFullScreenExitWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
@end

/// What hears about picture in picture.
API_AVAILABLE(macos(10.15))
@protocol AVPlayerViewPictureInPictureDelegate <NSObject>
@optional
/// It is about to start.
- (void)playerViewWillStartPictureInPicture:(nonnull AVPlayerView *)playerView;
/// It has started.
- (void)playerViewDidStartPictureInPicture:(nonnull AVPlayerView *)playerView;
/// It could not start.
- (void)playerView:(nonnull AVPlayerView *)playerView failedToStartPictureInPictureWithError:(nonnull NSError *)error;
/// It is about to stop.
- (void)playerViewWillStopPictureInPicture:(nonnull AVPlayerView *)playerView;
/// It has stopped.
- (void)playerViewDidStopPictureInPicture:(nonnull AVPlayerView *)playerView;
/// It stops: bring back what was there, and say whether that worked.
- (void)playerView:(nonnull AVPlayerView *)playerView restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
/// Whether the view goes away when it starts.
- (BOOL)playerViewShouldAutomaticallyDismissAtPictureInPictureStart:(nonnull AVPlayerView *)playerView;
@end

#ifdef __cplusplus
}
#endif
