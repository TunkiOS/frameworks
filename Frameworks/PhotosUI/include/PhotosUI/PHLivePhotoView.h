#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>
#import <Photos/PHLivePhoto.h>

@protocol PHLivePhotoViewDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.12)) PHLivePhotoViewPlaybackStyle : NSInteger;
typedef enum PHLivePhotoViewPlaybackStyle PHLivePhotoViewPlaybackStyle API_AVAILABLE(macos(10.12));

enum API_AVAILABLE(macos(10.12)) PHLivePhotoViewPlaybackStyle : NSInteger {
    PHLivePhotoViewPlaybackStyleUndefined API_AVAILABLE(macos(10.12)) = 0,
    PHLivePhotoViewPlaybackStyleFull API_AVAILABLE(macos(10.12)),
    PHLivePhotoViewPlaybackStyleHint API_AVAILABLE(macos(10.12))
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.12)) PHLivePhotoViewContentMode : NSInteger;
typedef enum PHLivePhotoViewContentMode PHLivePhotoViewContentMode API_AVAILABLE(macos(10.12));

enum API_AVAILABLE(macos(10.12)) PHLivePhotoViewContentMode : NSInteger {
    PHLivePhotoViewContentModeAspectFit API_AVAILABLE(macos(10.12)),
    PHLivePhotoViewContentModeAspectFill API_AVAILABLE(macos(10.12))
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface PHLivePhotoView : NSView
@property (readwrite, nonatomic, weak, nullable) id<PHLivePhotoViewDelegate> delegate;
@property (readwrite, nonatomic, strong, nullable) PHLivePhoto *livePhoto;
@property (assign, readwrite, nonatomic) PHLivePhotoViewContentMode contentMode;
@property (nonatomic) CGRect contentsRect API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (assign, readwrite, nonatomic) float audioVolume;
@property (getter=isMuted, assign, readwrite, nonatomic) BOOL muted;
- (void)startPlaybackWithStyle:(PHLivePhotoViewPlaybackStyle)playbackStyle API_AVAILABLE(macos(10.12));
- (void)stopPlayback API_AVAILABLE(macos(10.12));
- (void)stopPlaybackAnimated:(BOOL)animated API_AVAILABLE(macos(10.12));
@property (readonly, nonatomic, strong, nullable) NSView *livePhotoBadgeView;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@protocol PHLivePhotoViewDelegate <NSObject>
@optional
- (BOOL)livePhotoView:(nonnull PHLivePhotoView *)livePhotoView canBeginPlaybackWithStyle:(PHLivePhotoViewPlaybackStyle)playbackStyle API_AVAILABLE(macos(10.12));
- (void)livePhotoView:(nonnull PHLivePhotoView *)livePhotoView willBeginPlaybackWithStyle:(PHLivePhotoViewPlaybackStyle)playbackStyle API_AVAILABLE(macos(10.12));
- (void)livePhotoView:(nonnull PHLivePhotoView *)livePhotoView didEndPlaybackWithStyle:(PHLivePhotoViewPlaybackStyle)playbackStyle API_AVAILABLE(macos(10.12));
@end

#ifdef __cplusplus
}
#endif
