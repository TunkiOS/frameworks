#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <MediaPlayer/MediaPlayerDefines.h>

#if !TARGET_OS_OSX
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <MediaPlayer/MPMediaPlayback.h>

@class UIImage;
@class UIView;

#ifdef __cplusplus
extern "C" {
#endif

/// How a movie fills its view.
enum __attribute__((enum_extensibility(open))) MPMovieScalingMode : NSInteger;
typedef enum MPMovieScalingMode MPMovieScalingMode;
/// How a movie fits its view.
enum API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieScalingMode : NSInteger {
    /// It has its own size.
    MPMovieScalingModeNone,
    /// All of it can be seen.
    MPMovieScalingModeAspectFit,
    /// The view is full.
    MPMovieScalingModeAspectFill,
    /// The view is full, and the movie is stretched.
    MPMovieScalingModeFill
};

/// What a movie player is doing.
enum __attribute__((enum_extensibility(open))) MPMoviePlaybackState : NSInteger;
typedef enum MPMoviePlaybackState MPMoviePlaybackState;
/// What a movie does.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMoviePlaybackState : NSInteger {
    /// It has stopped.
    MPMoviePlaybackStateStopped,
    /// It plays.
    MPMoviePlaybackStatePlaying,
    /// It has stopped for now.
    MPMoviePlaybackStatePaused,
    /// The system has stopped it.
    MPMoviePlaybackStateInterrupted,
    /// It goes forward fast.
    MPMoviePlaybackStateSeekingForward,
    /// It goes backward fast.
    MPMoviePlaybackStateSeekingBackward
};

/// How much of a movie is there to be played.
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPMovieLoadState : NSUInteger;
typedef enum MPMovieLoadState MPMovieLoadState;
/// How much of a movie is here.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieLoadState : NSUInteger {
    /// It isn't known.
    MPMovieLoadStateUnknown = 0,
    /// Enough to start.
    MPMovieLoadStatePlayable = 1 << 0,
    /// Enough to play to the end.
    MPMovieLoadStatePlaythroughOK = 1 << 1,
    /// Not enough to go on.
    MPMovieLoadStateStalled = 1 << 2
};

/// Whether a movie begins again at its end.
enum __attribute__((enum_extensibility(open))) MPMovieRepeatMode : NSInteger;
typedef enum MPMovieRepeatMode MPMovieRepeatMode;
/// What happens at the end.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieRepeatMode : NSInteger {
    /// It stops.
    MPMovieRepeatModeNone,
    /// It starts again.
    MPMovieRepeatModeOne
};

/// The controls over a movie.
enum __attribute__((enum_extensibility(open))) MPMovieControlStyle : NSInteger;
typedef enum MPMovieControlStyle MPMovieControlStyle;
/// Which controls there are.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieControlStyle : NSInteger {
    /// None.
    MPMovieControlStyleNone,
    /// Those for a small view.
    MPMovieControlStyleEmbedded,
    /// Those for the whole screen.
    MPMovieControlStyleFullscreen,
    /// Those that fit.
    MPMovieControlStyleDefault = MPMovieControlStyleEmbedded
};

/// Why a movie finished.
enum __attribute__((enum_extensibility(open))) MPMovieFinishReason : NSInteger;
typedef enum MPMovieFinishReason MPMovieFinishReason;
/// Why a movie has ended.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieFinishReason : NSInteger {
    /// It was over.
    MPMovieFinishReasonPlaybackEnded,
    /// Something went wrong.
    MPMovieFinishReasonPlaybackError,
    /// The user has ended it.
    MPMovieFinishReasonUserExited
};

/// What a movie consists of.
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPMovieMediaTypeMask : NSUInteger;
typedef enum MPMovieMediaTypeMask MPMovieMediaTypeMask;
/// What is in a movie.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieMediaTypeMask : NSUInteger {
    /// Nothing.
    MPMovieMediaTypeMaskNone = 0,
    /// Images.
    MPMovieMediaTypeMaskVideo = 1 << 0,
    /// Sound.
    MPMovieMediaTypeMaskAudio = 1 << 1
};

/// Where a movie comes from.
enum __attribute__((enum_extensibility(open))) MPMovieSourceType : NSInteger;
typedef enum MPMovieSourceType MPMovieSourceType;
/// Where a movie comes from.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieSourceType : NSInteger {
    /// It isn't known.
    MPMovieSourceTypeUnknown,
    /// A file.
    MPMovieSourceTypeFile,
    /// Something that has no end, or is sent in pieces.
    MPMovieSourceTypeStreaming
};

/// Which picture stands for a time.
enum __attribute__((enum_extensibility(open))) MPMovieTimeOption : NSInteger;
typedef enum MPMovieTimeOption MPMovieTimeOption;
/// Which image to take at a time.
enum API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos) MPMovieTimeOption : NSInteger {
    /// The nearest that is quick to get.
    MPMovieTimeOptionNearestKeyFrame,
    /// The one at that time.
    MPMovieTimeOptionExact
};

/// Plays a movie in a view.
API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MPMoviePlayerController : NSObject <MPMediaPlayback>
/// A player for the movie at a URL, which is loaded when it is prepared or played.
- (instancetype)initWithContentURL:(NSURL *)url __attribute__((objc_designated_initializer));
/// The movie. Another one stops the player.
@property (nonatomic, copy) NSURL *contentURL;
/// The view that the movie shows in, which the program places and sizes.
@property (nonatomic, readonly) UIView *view;
/// A view for what is behind the movie.
@property (nonatomic, readonly) UIView *backgroundView;
/// What the player is doing.
@property (nonatomic, readonly) MPMoviePlaybackState playbackState;
/// How much of the movie is there to be played.
@property (nonatomic, readonly) MPMovieLoadState loadState;
/// The controls over the movie.
@property (nonatomic) MPMovieControlStyle controlStyle;
/// Whether the movie begins again at its end.
@property (nonatomic) MPMovieRepeatMode repeatMode;
/// Whether the movie plays by itself once it is prepared.
@property (nonatomic) BOOL shouldAutoplay;
/// Whether the movie fills the screen.
@property (nonatomic, getter=isFullscreen) BOOL fullscreen;
/// Lets the movie fill the screen, or ends that.
- (void)setFullscreen:(BOOL)fullscreen animated:(BOOL)animated;
/// How the movie fills its view.
@property (nonatomic) MPMovieScalingMode scalingMode;
/// Whether there is a picture to show.
@property (nonatomic, readonly) BOOL readyForDisplay API_AVAILABLE(ios(6.0));
/// What the movie consists of, once that is known.
@property (nonatomic, readonly) MPMovieMediaTypeMask movieMediaTypes;
/// Where the movie comes from, as the program says.
@property (nonatomic) MPMovieSourceType movieSourceType;
/// How long the movie is, in seconds, or 0 until that is known.
@property (nonatomic, readonly) NSTimeInterval duration;
/// Up to where the movie could be played at once.
@property (nonatomic, readonly) NSTimeInterval playableDuration;
/// The size of the movie's picture.
@property (nonatomic, readonly) CGSize naturalSize;
/// Where the movie begins, or -1 for its beginning.
@property (nonatomic) NSTimeInterval initialPlaybackTime;
/// Where the movie ends, or -1 for its end.
@property (nonatomic) NSTimeInterval endPlaybackTime;
/// Whether the movie may be shown by another device.
@property (nonatomic) BOOL allowsAirPlay API_AVAILABLE(ios(4.3));
/// Whether another device shows the movie.
@property (nonatomic, readonly, getter=isAirPlayVideoActive) BOOL airPlayVideoActive API_AVAILABLE(ios(5.0));
@end

/// Pictures of a movie.
@interface MPMoviePlayerController (MPMoviePlayerThumbnailGeneration)
/// The picture at a time, or nil if there is none.
- (UIImage *)thumbnailImageAtTime:(NSTimeInterval)playbackTime timeOption:(MPMovieTimeOption)option API_DEPRECATED("Use AVFoundation.", ios(3.2, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

/// Another way to fill the view was chosen.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerScalingModeDidChangeNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// A movie finished; the user info says why.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerPlaybackDidFinishNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The key of an MPMovieFinishReason.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerPlaybackDidFinishReasonUserInfoKey API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The player began, paused or stopped.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerPlaybackStateDidChangeNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// More or less of the movie is there to be played.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerLoadStateDidChangeNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The player has another movie.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerNowPlayingMovieDidChangeNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The movie is about to fill the screen.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerWillEnterFullscreenNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The movie fills the screen.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerDidEnterFullscreenNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The movie is about to leave the full screen.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerWillExitFullscreenNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The movie has left the full screen.
__attribute__((visibility("default"))) extern NSString *const MPMoviePlayerDidExitFullscreenNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The length of the movie is known.
__attribute__((visibility("default"))) extern NSString *const MPMovieDurationAvailableNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The size of the picture is known.
__attribute__((visibility("default"))) extern NSString *const MPMovieNaturalSizeAvailableNotification API_DEPRECATED("Use AVFoundation.", ios(2.0, 9.0)) API_UNAVAILABLE(macos, tvos, watchos);

#ifdef __cplusplus
}
#endif
#endif
