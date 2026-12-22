// Placeholder bodies for what AVKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AVKit/AVKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AVKit: %s is not implemented\n", name);
    abort();
}


@implementation AVCaptureView
- (AVCaptureSession *)session { Stop(__func__); }
- (void)setSession:(nullable AVCaptureSession *)session showVideoPreview:(BOOL)showVideoPreview showAudioPreview:(BOOL)showAudioPreview { Stop(__func__); }
- (AVCaptureFileOutput *)fileOutput { Stop(__func__); }
- (id<AVCaptureViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVCaptureViewDelegate>)value { Stop(__func__); }
- (AVCaptureViewControlsStyle)controlsStyle { Stop(__func__); }
- (void)setControlsStyle:(AVCaptureViewControlsStyle)value { Stop(__func__); }
- (AVLayerVideoGravity)videoGravity { Stop(__func__); }
- (void)setVideoGravity:(AVLayerVideoGravity)value { Stop(__func__); }
@end

@implementation AVLegibleMediaOptionsMenuController
- (nonnull instancetype)initWithPlayer:(nullable AVPlayer *)player { Stop(__func__); }
- (nullable NSMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents { Stop(__func__); }
- (AVPlayer *)player { Stop(__func__); }
- (void)setPlayer:(AVPlayer *)value { Stop(__func__); }
- (id<AVLegibleMediaOptionsMenuControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVLegibleMediaOptionsMenuControllerDelegate>)value { Stop(__func__); }
- (AVLegibleMediaOptionsMenuState)menuState { Stop(__func__); }
@end

@implementation AVPictureInPictureController
+ (BOOL)isPictureInPictureSupported { Stop(__func__); }
+ (NSImage *)pictureInPictureButtonStartImage { Stop(__func__); }
+ (NSImage *)pictureInPictureButtonStopImage { Stop(__func__); }
- (nonnull instancetype)initWithContentSource:(nonnull AVPictureInPictureControllerContentSource *)contentSource { Stop(__func__); }
- (nullable instancetype)initWithPlayerLayer:(nonnull AVPlayerLayer *)playerLayer { Stop(__func__); }
- (AVPictureInPictureControllerContentSource *)contentSource { Stop(__func__); }
- (void)setContentSource:(AVPictureInPictureControllerContentSource *)value { Stop(__func__); }
- (AVPlayerLayer *)playerLayer { Stop(__func__); }
- (id<AVPictureInPictureControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVPictureInPictureControllerDelegate>)value { Stop(__func__); }
- (void)startPictureInPicture { Stop(__func__); }
- (void)stopPictureInPicture { Stop(__func__); }
- (BOOL)isPictureInPicturePossible { Stop(__func__); }
- (BOOL)isPictureInPictureActive { Stop(__func__); }
- (BOOL)isPictureInPictureSuspended { Stop(__func__); }
- (BOOL)requiresLinearPlayback { Stop(__func__); }
- (void)setRequiresLinearPlayback:(BOOL)value { Stop(__func__); }
- (void)invalidatePlaybackState { Stop(__func__); }
@end

@implementation AVPictureInPictureControllerContentSource
- (nonnull instancetype)initWithPlayerLayer:(nonnull AVPlayerLayer *)playerLayer { Stop(__func__); }
- (AVPlayerLayer *)playerLayer { Stop(__func__); }
- (nonnull instancetype)initWithSampleBufferDisplayLayer:(nonnull AVSampleBufferDisplayLayer *)sampleBufferDisplayLayer playbackDelegate:(nonnull id<AVPictureInPictureSampleBufferPlaybackDelegate>)playbackDelegate { Stop(__func__); }
- (AVSampleBufferDisplayLayer *)sampleBufferDisplayLayer { Stop(__func__); }
- (id<AVPictureInPictureSampleBufferPlaybackDelegate>)sampleBufferPlaybackDelegate { Stop(__func__); }
@end

@implementation AVPlaybackSpeed
+ (NSArray<AVPlaybackSpeed *> *)systemDefaultSpeeds { Stop(__func__); }
- (nonnull instancetype)initWithRate:(float)rate localizedName:(nonnull NSString *)localizedName { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)localizedNumericName { Stop(__func__); }
@end

@implementation AVPlayerView
- (AVPlayer *)player { Stop(__func__); }
- (void)setPlayer:(AVPlayer *)value { Stop(__func__); }
- (AVPlayerViewControlsStyle)controlsStyle { Stop(__func__); }
- (void)setControlsStyle:(AVPlayerViewControlsStyle)value { Stop(__func__); }
- (AVLayerVideoGravity)videoGravity { Stop(__func__); }
- (void)setVideoGravity:(AVLayerVideoGravity)value { Stop(__func__); }
- (BOOL)isReadyForDisplay { Stop(__func__); }
- (NSRect)videoBounds { Stop(__func__); }
- (NSView *)contentOverlayView { Stop(__func__); }
- (BOOL)updatesNowPlayingInfoCenter { Stop(__func__); }
- (void)setUpdatesNowPlayingInfoCenter:(BOOL)value { Stop(__func__); }
- (id<AVPlayerViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVPlayerViewDelegate>)value { Stop(__func__); }
- (NSArray<AVPlaybackSpeed *> *)speeds { Stop(__func__); }
- (void)setSpeeds:(NSArray<AVPlaybackSpeed *> *)value { Stop(__func__); }
- (AVPlaybackSpeed *)selectedSpeed { Stop(__func__); }
- (void)selectSpeed:(nonnull AVPlaybackSpeed *)speed { Stop(__func__); }
- (BOOL)allowsVideoFrameAnalysis { Stop(__func__); }
- (void)setAllowsVideoFrameAnalysis:(BOOL)value { Stop(__func__); }
- (AVVideoFrameAnalysisType)videoFrameAnalysisTypes { Stop(__func__); }
- (void)setVideoFrameAnalysisTypes:(AVVideoFrameAnalysisType)value { Stop(__func__); }
- (BOOL)allowsMagnification { Stop(__func__); }
- (void)setAllowsMagnification:(BOOL)value { Stop(__func__); }
- (CGFloat)magnification { Stop(__func__); }
- (void)setMagnification:(CGFloat)value { Stop(__func__); }
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point { Stop(__func__); }
- (AVDisplayDynamicRange)preferredDisplayDynamicRange { Stop(__func__); }
- (void)setPreferredDisplayDynamicRange:(AVDisplayDynamicRange)value { Stop(__func__); }
- (BOOL)showsFrameSteppingButtons { Stop(__func__); }
- (void)setShowsFrameSteppingButtons:(BOOL)value { Stop(__func__); }
- (BOOL)showsSharingServiceButton { Stop(__func__); }
- (void)setShowsSharingServiceButton:(BOOL)value { Stop(__func__); }
- (NSMenu *)actionPopUpButtonMenu { Stop(__func__); }
- (void)setActionPopUpButtonMenu:(NSMenu *)value { Stop(__func__); }
- (BOOL)showsFullScreenToggleButton { Stop(__func__); }
- (void)setShowsFullScreenToggleButton:(BOOL)value { Stop(__func__); }
- (BOOL)showsTimecodes { Stop(__func__); }
- (void)setShowsTimecodes:(BOOL)value { Stop(__func__); }
- (BOOL)canBeginTrimming { Stop(__func__); }
- (void)beginTrimmingWithCompletionHandler:(nullable void (^)(AVPlayerViewTrimResult))handler { Stop(__func__); }
- (void)flashChapterNumber:(NSUInteger)chapterNumber chapterTitle:(nullable NSString *)chapterTitle { Stop(__func__); }
- (BOOL)allowsPictureInPicturePlayback { Stop(__func__); }
- (void)setAllowsPictureInPicturePlayback:(BOOL)value { Stop(__func__); }
- (id<AVPlayerViewPictureInPictureDelegate>)pictureInPictureDelegate { Stop(__func__); }
- (void)setPictureInPictureDelegate:(id<AVPlayerViewPictureInPictureDelegate>)value { Stop(__func__); }
@end

@implementation AVRoutePickerView
- (id<AVRoutePickerViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVRoutePickerViewDelegate>)value { Stop(__func__); }
- (AVPlayer *)player { Stop(__func__); }
- (void)setPlayer:(AVPlayer *)value { Stop(__func__); }
- (nonnull NSColor *)routePickerButtonColorForState:(AVRoutePickerViewButtonState)state { Stop(__func__); }
- (void)setRoutePickerButtonColor:(nullable NSColor *)color forState:(AVRoutePickerViewButtonState)state { Stop(__func__); }
- (BOOL)isRoutePickerButtonBordered { Stop(__func__); }
- (void)setRoutePickerButtonBordered:(BOOL)value { Stop(__func__); }
@end
