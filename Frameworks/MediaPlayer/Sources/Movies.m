#import "Internal.h"

// iOS's first movie player, which plays through AVFoundation's. macOS never had it.
#if !TARGET_OS_OSX
#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>

/// What happens to a movie, and the numbers of what has to be done then.
typedef NS_ENUM(NSInteger, MPMovieEvent) {
    MPMovieEventPrepare, MPMovieEventPlay, MPMovieEventPause, MPMovieEventStop, MPMovieEventEnd, MPMovieEventFailure
};
typedef NS_ENUM(NSInteger, MPMovieAction) {
    MPMovieActionLoad, MPMovieActionRun, MPMovieActionHalt, MPMovieActionRewind, MPMovieActionTellState, MPMovieActionTellFinished = 10
};

/// The course of a movie, which the private module follows.
extern HIDDEN id MPMovieCreate(void) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger MPMovieState(id movie);
extern HIDDEN BOOL MPMovieIsLoaded(id movie);
extern HIDDEN void MPMovieSetRepeats(id movie, BOOL repeats);
extern HIDDEN void MPMovieSetAutoplays(id movie, BOOL autoplays);
extern HIDDEN NSArray<NSNumber *> *MPMovieTell(id movie, MPMovieEvent event) NS_RETURNS_RETAINED;

NSString *const MPMoviePlayerScalingModeDidChangeNotification = @"MPMoviePlayerScalingModeDidChangeNotification";
NSString *const MPMoviePlayerPlaybackDidFinishNotification = @"MPMoviePlayerPlaybackDidFinishNotification";
NSString *const MPMoviePlayerPlaybackDidFinishReasonUserInfoKey = @"MPMoviePlayerPlaybackDidFinishReasonUserInfoKey";
NSString *const MPMoviePlayerPlaybackStateDidChangeNotification = @"MPMoviePlayerPlaybackStateDidChangeNotification";
NSString *const MPMoviePlayerLoadStateDidChangeNotification = @"MPMoviePlayerLoadStateDidChangeNotification";
NSString *const MPMoviePlayerNowPlayingMovieDidChangeNotification = @"MPMoviePlayerNowPlayingMovieDidChangeNotification";
NSString *const MPMoviePlayerWillEnterFullscreenNotification = @"MPMoviePlayerWillEnterFullscreenNotification";
NSString *const MPMoviePlayerDidEnterFullscreenNotification = @"MPMoviePlayerDidEnterFullscreenNotification";
NSString *const MPMoviePlayerWillExitFullscreenNotification = @"MPMoviePlayerWillExitFullscreenNotification";
NSString *const MPMoviePlayerDidExitFullscreenNotification = @"MPMoviePlayerDidExitFullscreenNotification";
NSString *const MPMovieDurationAvailableNotification = @"MPMovieDurationAvailableNotification";
NSString *const MPMovieNaturalSizeAvailableNotification = @"MPMovieNaturalSizeAvailableNotification";

/// The view that a movie shows in.
HIDDEN @interface MPMovieLayerView : UIView
@end
@implementation MPMovieLayerView
+ (Class)layerClass { return AVPlayerLayer.class; }
@end

@implementation MPMoviePlayerController {
    id _movie;
    AVPlayer *_player;
    AVPlayerItem *_item;
    MPMovieLayerView *_view;
    UIView *_backgroundView;
    MPMovieLoadState _loadState;
}
- (instancetype)initWithContentURL:(NSURL *)url {
    if ((self = [super init])) {
        _movie = MPMovieCreate();
        _contentURL = [url copy];
        _shouldAutoplay = YES;
        _allowsAirPlay = YES;
        _controlStyle = MPMovieControlStyleDefault;
        _scalingMode = MPMovieScalingModeAspectFit;
        _initialPlaybackTime = _endPlaybackTime = -1;
        _view = [MPMovieLayerView new];
        _backgroundView = [UIView new];
        _backgroundView.backgroundColor = UIColor.blackColor;
        _player = [AVPlayer new];
        ((AVPlayerLayer *)_view.layer).player = _player;
    }
    return self;
}
- (instancetype)init { return [self initWithContentURL:(id _Nonnull)nil]; }
- (void)dealloc { [self unload]; }

- (void)post:(NSNotificationName)name userInfo:(NSDictionary *)info {
    dispatch_async(dispatch_get_main_queue(), ^{ [NSNotificationCenter.defaultCenter postNotificationName:name object:self userInfo:info]; });
}
/// Tells the course of the movie what happened, and does what follows from it.
- (void)tell:(MPMovieEvent)event {
    for (NSNumber *action in MPMovieTell(_movie, event)) {
        switch ((MPMovieAction)action.integerValue) {
        case MPMovieActionLoad: [self load]; break;
        case MPMovieActionRun: [_player play]; break;
        case MPMovieActionHalt: [_player pause]; break;
        case MPMovieActionRewind: [self seek:MAX(_initialPlaybackTime, 0)]; break;
        case MPMovieActionTellState: [self post:MPMoviePlayerPlaybackStateDidChangeNotification userInfo:nil]; break;
        default:
            [self post:MPMoviePlayerPlaybackDidFinishNotification userInfo:@{
                MPMoviePlayerPlaybackDidFinishReasonUserInfoKey: @(action.integerValue - MPMovieActionTellFinished)
            }];
        }
    }
    if (event == MPMovieEventStop || event == MPMovieEventFailure) [self unload];
}
- (void)load {
    [self unload];
    if (!_contentURL) {
        // There is nothing to play, which the program hears later.
        dispatch_async(dispatch_get_main_queue(), ^{ [self tell:MPMovieEventFailure]; });
        return;
    }
    _item = [AVPlayerItem playerItemWithURL:_contentURL];
    if (_endPlaybackTime >= 0) _item.forwardPlaybackEndTime = CMTimeMakeWithSeconds(_endPlaybackTime, 600);
    [_item addObserver:self forKeyPath:@"status" options:0 context:NULL];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(ended) name:AVPlayerItemDidPlayToEndTimeNotification object:_item];
    [_player replaceCurrentItemWithPlayerItem:_item];
    if (_initialPlaybackTime > 0) [self seek:_initialPlaybackTime];
}
- (void)unload {
    if (!_item) return;
    [_item removeObserver:self forKeyPath:@"status"];
    [NSNotificationCenter.defaultCenter removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:_item];
    [_player replaceCurrentItemWithPlayerItem:nil];
    _item = nil;
    _loadState = MPMovieLoadStateUnknown;
}
- (void)seek:(NSTimeInterval)time { [_player seekToTime:CMTimeMakeWithSeconds(time, 600)]; }
- (void)ended { dispatch_async(dispatch_get_main_queue(), ^{ [self tell:MPMovieEventEnd]; }); }
- (void)observeValueForKeyPath:(NSString *)path ofObject:(AVPlayerItem *)item change:(NSDictionary *)change context:(void *)context {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (item != self->_item) return;
        if (item.status == AVPlayerItemStatusFailed) [self tell:MPMovieEventFailure];
        if (item.status != AVPlayerItemStatusReadyToPlay || self->_loadState) return;
        self->_loadState = MPMovieLoadStatePlayable | MPMovieLoadStatePlaythroughOK;
        [self post:MPMovieDurationAvailableNotification userInfo:nil];
        [self post:MPMovieNaturalSizeAvailableNotification userInfo:nil];
        [self post:MPMoviePlayerLoadStateDidChangeNotification userInfo:nil];
        [self post:MPMediaPlaybackIsPreparedToPlayDidChangeNotification userInfo:nil];
    });
}

- (void)setContentURL:(NSURL *)url {
    [self tell:MPMovieEventStop];
    _contentURL = [url copy];
    [self post:MPMoviePlayerNowPlayingMovieDidChangeNotification userInfo:nil];
}
- (UIView *)view { return _view; }
- (UIView *)backgroundView { return _backgroundView; }
- (MPMoviePlaybackState)playbackState { return MPMovieState(_movie); }
- (MPMovieLoadState)loadState { return _loadState; }
- (void)setRepeatMode:(MPMovieRepeatMode)mode {
    _repeatMode = mode;
    MPMovieSetRepeats(_movie, mode == MPMovieRepeatModeOne);
}
- (void)setShouldAutoplay:(BOOL)value {
    _shouldAutoplay = value;
    MPMovieSetAutoplays(_movie, value);
}
- (void)setFullscreen:(BOOL)value { [self setFullscreen:value animated:NO]; }
/// The view stays where the program has it: only the notifications tell of the change.
- (void)setFullscreen:(BOOL)value animated:(BOOL)animated {
    if (value == _fullscreen) return;
    [self post:value ? MPMoviePlayerWillEnterFullscreenNotification : MPMoviePlayerWillExitFullscreenNotification userInfo:nil];
    _fullscreen = value;
    [self post:value ? MPMoviePlayerDidEnterFullscreenNotification : MPMoviePlayerDidExitFullscreenNotification userInfo:nil];
}
- (void)setScalingMode:(MPMovieScalingMode)mode {
    if (mode == _scalingMode) return;
    _scalingMode = mode;
    ((AVPlayerLayer *)_view.layer).videoGravity = mode == MPMovieScalingModeFill ? AVLayerVideoGravityResize
        : mode == MPMovieScalingModeAspectFill ? AVLayerVideoGravityResizeAspectFill : AVLayerVideoGravityResizeAspect;
    [self post:MPMoviePlayerScalingModeDidChangeNotification userInfo:nil];
}
- (BOOL)readyForDisplay { return ((AVPlayerLayer *)_view.layer).readyForDisplay; }
- (BOOL)isAirPlayVideoActive { return NO; }
- (MPMovieMediaTypeMask)movieMediaTypes {
    MPMovieMediaTypeMask types = MPMovieMediaTypeMaskNone;
    for (AVPlayerItemTrack *track in _item.tracks) {
        if ([track.assetTrack.mediaType isEqual:AVMediaTypeVideo]) types |= MPMovieMediaTypeMaskVideo;
        if ([track.assetTrack.mediaType isEqual:AVMediaTypeAudio]) types |= MPMovieMediaTypeMaskAudio;
    }
    return types;
}
static NSTimeInterval Seconds(CMTime time) { return CMTIME_IS_NUMERIC(time) ? CMTimeGetSeconds(time) : 0; }
- (NSTimeInterval)duration { return _item ? Seconds(_item.duration) : 0; }
- (NSTimeInterval)playableDuration {
    NSTimeInterval end = 0;
    for (NSValue *range in _item.loadedTimeRanges) end = MAX(end, Seconds(CMTimeRangeGetEnd(range.CMTimeRangeValue)));
    return end;
}
- (CGSize)naturalSize { return _item ? _item.presentationSize : CGSizeZero; }

- (void)prepareToPlay { [self tell:MPMovieEventPrepare]; }
- (BOOL)isPreparedToPlay { return MPMovieIsLoaded(_movie) && _loadState != MPMovieLoadStateUnknown; }
- (void)play { [self tell:MPMovieEventPlay]; }
- (void)pause { [self tell:MPMovieEventPause]; }
- (void)stop { [self tell:MPMovieEventStop]; }
- (NSTimeInterval)currentPlaybackTime { return _item ? Seconds(_player.currentTime) : 0; }
- (void)setCurrentPlaybackTime:(NSTimeInterval)time { [self seek:time]; }
- (float)currentPlaybackRate { return _player.rate; }
- (void)setCurrentPlaybackRate:(float)rate { _player.rate = rate; }
- (void)beginSeekingForward { if (_item) _player.rate = 2; }
- (void)beginSeekingBackward { if (_item) _player.rate = -2; }
- (void)endSeeking { if (_item) _player.rate = self.playbackState == MPMoviePlaybackStatePlaying ? 1 : 0; }

- (UIImage *)thumbnailImageAtTime:(NSTimeInterval)time timeOption:(MPMovieTimeOption)option {
    if (!_contentURL) return nil;
    AVAssetImageGenerator *generator = [AVAssetImageGenerator assetImageGeneratorWithAsset:[AVURLAsset URLAssetWithURL:_contentURL options:nil]];
    generator.appliesPreferredTrackTransform = YES;
    if (option == MPMovieTimeOptionExact) generator.requestedTimeToleranceBefore = generator.requestedTimeToleranceAfter = kCMTimeZero;
    CGImageRef image = [generator copyCGImageAtTime:CMTimeMakeWithSeconds(time, 600) actualTime:NULL error:NULL];
    if (!image) return nil;
    UIImage *result = [UIImage imageWithCGImage:image];
    CGImageRelease(image);
    return result;
}
@end

@implementation MPMoviePlayerViewController {
    MPMoviePlayerController *_player;
}
- (instancetype)initWithContentURL:(NSURL *)url {
    if ((self = [super initWithNibName:nil bundle:nil])) {
        _player = [[MPMoviePlayerController alloc] initWithContentURL:url];
        _player.controlStyle = MPMovieControlStyleFullscreen;
        // A movie that a program presents is over when it ends.
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(finished) name:MPMoviePlayerPlaybackDidFinishNotification object:_player];
    }
    return self;
}
- (MPMoviePlayerController *)moviePlayer { return _player; }
- (void)loadView { self.view = _player.view; }
- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (_player.shouldAutoplay) [_player prepareToPlay];
}
- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [_player stop];
}
- (void)finished { if (self.presentingViewController) [self.presentingViewController dismissMoviePlayerViewControllerAnimated]; }
@end

@implementation UIViewController (MPMoviePlayerViewController)
- (void)presentMoviePlayerViewControllerAnimated:(MPMoviePlayerViewController *)controller { [self presentViewController:controller animated:YES completion:nil]; }
- (void)dismissMoviePlayerViewControllerAnimated {
    if ([self.presentedViewController isKindOfClass:MPMoviePlayerViewController.class]) [self dismissViewControllerAnimated:YES completion:nil];
}
@end
#endif
