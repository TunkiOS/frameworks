#import "Speeds.h"
#if TARGET_OS_IPHONE

/// A view whose layer shows a player's video.
__attribute__((visibility("hidden")))
@interface AVKitVideoView : UIView
@end

@implementation AVKitVideoView
+ (Class)layerClass { return AVPlayerLayer.class; }
@end

@implementation AVPlayerViewController {
    AVKitVideoView *_videoView;
    UIView *_bar;
    UIButton *_play;
    UISlider *_slider;
    UILabel *_time;
    AVKitSpeedChoice *_choice;
    AVLayerVideoGravity _videoGravity;
    UIAction *_lookup;
    id _observer;
}

@synthesize player = _player, contentOverlayView = _contentOverlayView;

+ (NSArray<AVMediaCharacteristic> *)mediaCharacteristicsForSupportedCustomMediaSelectionSchemes { return @[ AVMediaCharacteristicAudible ]; }

- (void)setUp {
    _choice = [AVKitSpeedChoice new];
    _videoGravity = AVLayerVideoGravityResizeAspect;
    _showsPlaybackControls = _allowsPictureInPicturePlayback = _allowsVideoFrameAnalysis = _updatesNowPlayingInfoCenter = YES;
    _videoFrameAnalysisTypes = AVVideoFrameAnalysisTypeDefault;
}

- (instancetype)initWithNibName:(NSString *)name bundle:(NSBundle *)bundle {
    if ((self = [super initWithNibName:name bundle:bundle])) [self setUp];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self setUp];
    return self;
}

- (void)dealloc { [self stopObserving]; }

// MARK: What it shows

- (AVPlayerLayer *)playerLayer { return (AVPlayerLayer *)_videoView.layer; }

- (void)loadView {
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 180)];
    view.backgroundColor = UIColor.blackColor;
    UIViewAutoresizing fills = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _videoView = [[AVKitVideoView alloc] initWithFrame:view.bounds];
    _videoView.autoresizingMask = fills;
    self.playerLayer.videoGravity = _videoGravity;
    self.playerLayer.player = _player;
    [view addSubview:_videoView];
    _contentOverlayView = [[UIView alloc] initWithFrame:view.bounds];
    _contentOverlayView.autoresizingMask = fills;
    [view addSubview:_contentOverlayView];

    _bar = [UIView new];
    _bar.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6];
    _bar.hidden = !_showsPlaybackControls;
    _play = [UIButton buttonWithType:UIButtonTypeSystem];
    _play.tintColor = UIColor.whiteColor;
    [_play addTarget:self action:@selector(togglePlaying) forControlEvents:UIControlEventTouchUpInside];
    _slider = [UISlider new];
    [_slider addTarget:self action:@selector(seek) forControlEvents:UIControlEventValueChanged];
    _time = [UILabel new];
    _time.textColor = UIColor.whiteColor;
    _time.font = [UIFont systemFontOfSize:12];
    _time.textAlignment = NSTextAlignmentRight;
    for (UIView *control in @[ _play, _slider, _time ]) [_bar addSubview:control];
    [view addSubview:_bar];
    self.view = view;
    [self updateControls];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect room = UIEdgeInsetsInsetRect(self.view.bounds, self.view.safeAreaInsets);
    CGFloat height = 44, text = 56, width = CGRectGetWidth(room);
    _bar.frame = CGRectMake(CGRectGetMinX(room), CGRectGetMaxY(room) - height, width, height);
    _play.frame = CGRectMake(0, 0, height, height);
    _slider.frame = CGRectMake(height + 4, 0, MAX(width - height - text - 20, 0), height);
    _time.frame = CGRectMake(width - text - 8, 0, text, height);
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self startObserving];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [self stopObserving];
}

- (void)startObserving {
    if (_observer || !_player) return;
    __weak typeof(self) weakSelf = self;
    _observer = [_player addPeriodicTimeObserverForInterval:CMTimeMake(1, 4) queue:dispatch_get_main_queue() usingBlock:^(CMTime time) { [weakSelf updateControls]; }];
    [self updateControls];
}

- (void)stopObserving {
    if (_observer) [_player removeTimeObserver:_observer];
    _observer = nil;
}

- (AVPlayer *)player { return _player; }

- (void)setPlayer:(AVPlayer *)player {
    if (player == _player) return;
    [self stopObserving];
    _player = player;
    self.playerLayer.player = player;
    [self updateControls];
    if (self.viewIfLoaded.window) [self startObserving];
}

- (AVLayerVideoGravity)videoGravity { return _videoGravity; }

- (void)setVideoGravity:(AVLayerVideoGravity)gravity {
    _videoGravity = [gravity copy];
    self.playerLayer.videoGravity = _videoGravity;
}

- (BOOL)isReadyForDisplay { return self.playerLayer.readyForDisplay; }
- (CGRect)videoBounds { return self.readyForDisplay ? self.playerLayer.videoRect : CGRectZero; }

- (UIView *)contentOverlayView {
    [self loadViewIfNeeded];
    return _contentOverlayView;
}

// MARK: Controls

- (void)setShowsPlaybackControls:(BOOL)shows {
    _showsPlaybackControls = shows;
    _bar.hidden = !shows;
}

- (double)duration {
    AVPlayerItem *item = _player.currentItem;
    return item ? CMTimeGetSeconds(item.duration) : NAN;
}

- (void)updateControls {
    if (!_bar) return;
    BOOL playing = _player.rate != 0;
    NSString *label = playing ? @"Pause" : @"Play";
    if (![_play.accessibilityLabel isEqual:label]) {
        _play.accessibilityLabel = label;
        UIImage *image = [UIImage systemImageNamed:playing ? @"pause.fill" : @"play.fill"];
        [_play setImage:image forState:UIControlStateNormal];
        [_play setTitle:image ? nil : label forState:UIControlStateNormal];
    }
    double duration = [self duration], now = _player ? CMTimeGetSeconds(_player.currentTime) : NAN;
    BOOL known = isfinite(duration) && duration > 0;
    _play.enabled = _player.currentItem != nil;
    _slider.enabled = known && !_requiresLinearPlayback;
    if (known && !_slider.tracking) _slider.value = now / duration;
    _time.text = AVKitTimeText(_player.currentItem ? now : NAN);
}

- (void)togglePlaying {
    if (_player.rate != 0) {
        [_player pause];
    } else {
        // What has ended starts again.
        double duration = [self duration];
        if (isfinite(duration) && CMTimeGetSeconds(_player.currentTime) >= duration) [_player seekToTime:kCMTimeZero];
        [_player play];
    }
    [self updateControls];
}

- (void)seek {
    double duration = [self duration];
    if (!isfinite(duration)) return;
    [_player seekToTime:CMTimeMakeWithSeconds(_slider.value * duration, 600) toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero];
}

- (void)setRequiresLinearPlayback:(BOOL)requires {
    _requiresLinearPlayback = requires;
    [self updateControls];
}

- (NSArray<AVPlaybackSpeed *> *)speeds { return _choice.speeds; }
- (void)setSpeeds:(NSArray<AVPlaybackSpeed *> *)speeds { _choice.speeds = speeds; }
- (AVPlaybackSpeed *)selectedSpeed { return _choice.selected; }
- (void)selectSpeed:(AVPlaybackSpeed *)speed { [_choice select:speed player:_player]; }

- (UIAction *)toggleLookupAction {
    if (!_lookup) {
        _lookup = [UIAction actionWithTitle:@"Look Up" image:[UIImage systemImageNamed:@"info.circle.and.sparkles"] identifier:nil handler:^(UIAction *action) {}];
        _lookup.attributes = UIMenuElementAttributesDisabled;
    }
    return _lookup;
}

@end

#endif
