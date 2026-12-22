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

API_AVAILABLE(macos(10.9))
@interface AVPlayerView : NSView
@property (strong, nullable) AVPlayer *player;
@property AVPlayerViewControlsStyle controlsStyle;
@property (copy) AVLayerVideoGravity videoGravity API_AVAILABLE(macos(10.10));
@property (readonly, getter=isReadyForDisplay) BOOL readyForDisplay API_AVAILABLE(macos(10.10));
@property (readonly) NSRect videoBounds API_AVAILABLE(macos(10.10));
@property (readonly, nullable) NSView *contentOverlayView API_AVAILABLE(macos(10.10));
@property BOOL updatesNowPlayingInfoCenter API_AVAILABLE(macos(10.13));
@property (readwrite, nonatomic, weak, nullable) id<AVPlayerViewDelegate> delegate API_AVAILABLE(macos(12.0));
@property (copy) NSArray<AVPlaybackSpeed *> *speeds API_AVAILABLE(macos(13.0));
@property (readonly, nullable) AVPlaybackSpeed *selectedSpeed API_AVAILABLE(macos(13.0));
- (void)selectSpeed:(nonnull AVPlaybackSpeed *)speed API_AVAILABLE(macos(13.0));
@property (nonatomic) BOOL allowsVideoFrameAnalysis API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (nonatomic) AVVideoFrameAnalysisType videoFrameAnalysisTypes API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (nonatomic, setter=setAllowsMagnification:) BOOL allowsMagnification API_AVAILABLE(macos(13.0));
@property (nonatomic, setter=setMagnification:) CGFloat magnification API_AVAILABLE(macos(13.0));
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point API_AVAILABLE(macos(13.0));
@property (assign, readwrite, nonatomic) AVDisplayDynamicRange preferredDisplayDynamicRange API_AVAILABLE(macos(26.0));
@end

@interface AVPlayerView(AVPlayerViewCustomization)
@property BOOL showsFrameSteppingButtons;
@property BOOL showsSharingServiceButton;
@property (nullable) NSMenu *actionPopUpButtonMenu;
@property BOOL showsFullScreenToggleButton;
@property BOOL showsTimecodes API_AVAILABLE(macos(10.15));
@end

enum __attribute__((enum_extensibility(open))) AVPlayerViewTrimResult : NSInteger;
typedef enum AVPlayerViewTrimResult AVPlayerViewTrimResult;

enum API_AVAILABLE(macos(10.9)) AVPlayerViewTrimResult : NSInteger {
    AVPlayerViewTrimOKButton,
    AVPlayerViewTrimCancelButton
};

@interface AVPlayerView(AVPlayerViewTrimming)
@property (readonly) BOOL canBeginTrimming;
- (void)beginTrimmingWithCompletionHandler:(nullable void (^)(AVPlayerViewTrimResult))handler;
@end

@interface AVPlayerView(AVPlayerViewChapterIndicator)
- (void)flashChapterNumber:(NSUInteger)chapterNumber chapterTitle:(nullable NSString *)chapterTitle;
@end

@interface AVPlayerView(AVPlayerViewPictureInPictureSupport)
@property (nonatomic) BOOL allowsPictureInPicturePlayback API_AVAILABLE(macos(10.15));
@property (nonatomic, weak, nullable) id<AVPlayerViewPictureInPictureDelegate> pictureInPictureDelegate API_AVAILABLE(macos(10.15));
@end

API_AVAILABLE(macos(12.0))
@protocol AVPlayerViewDelegate <NSObject>
@optional
- (void)playerViewWillEnterFullScreen:(nonnull AVPlayerView *)playerView;
- (void)playerViewDidEnterFullScreen:(nonnull AVPlayerView *)playerView;
- (void)playerViewWillExitFullScreen:(nonnull AVPlayerView *)playerView;
- (void)playerViewDidExitFullScreen:(nonnull AVPlayerView *)playerView;
- (void)playerView:(nonnull AVPlayerView *)playerView restoreUserInterfaceForFullScreenExitWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
@end

API_AVAILABLE(macos(10.15))
@protocol AVPlayerViewPictureInPictureDelegate <NSObject>
@optional
- (void)playerViewWillStartPictureInPicture:(nonnull AVPlayerView *)playerView;
- (void)playerViewDidStartPictureInPicture:(nonnull AVPlayerView *)playerView;
- (void)playerView:(nonnull AVPlayerView *)playerView failedToStartPictureInPictureWithError:(nonnull NSError *)error;
- (void)playerViewWillStopPictureInPicture:(nonnull AVPlayerView *)playerView;
- (void)playerViewDidStopPictureInPicture:(nonnull AVPlayerView *)playerView;
- (void)playerView:(nonnull AVPlayerView *)playerView restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler;
- (BOOL)playerViewShouldAutomaticallyDismissAtPictureInPictureStart:(nonnull AVPlayerView *)playerView;
@end

#ifdef __cplusplus
}
#endif
