#import "Speeds.h"
#if TARGET_OS_OSX

/// The bar with the controls of a player's view.
__attribute__((visibility("hidden")))
@interface AVKitControlBar : NSView
@property (nonatomic, weak) AVPlayer *player;
@property (nonatomic) BOOL showsFrameStepping;
- (void)update;
- (void)togglePlaying;
@end

@implementation AVKitControlBar {
    NSButton *_play, *_back, *_forward;
    NSSlider *_slider;
    NSTextField *_time;
}

- (NSButton *)buttonNamed:(NSString *)symbol label:(NSString *)label action:(SEL)action {
    NSButton *button = [NSButton buttonWithTitle:label target:self action:action];
    NSImage *image = [NSImage imageWithSystemSymbolName:symbol accessibilityDescription:label];
    if (image) {
        button.image = image;
        button.imagePosition = NSImageOnly;
    }
    button.bordered = NO;
    button.contentTintColor = NSColor.whiteColor;
    [self addSubview:button];
    return button;
}

- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.wantsLayer = YES;
        self.layer.backgroundColor = [NSColor colorWithWhite:0 alpha:0.6].CGColor;
        _play = [self buttonNamed:@"play.fill" label:@"Play" action:@selector(togglePlaying)];
        _back = [self buttonNamed:@"backward.frame.fill" label:@"Back" action:@selector(stepBack)];
        _forward = [self buttonNamed:@"forward.frame.fill" label:@"Forward" action:@selector(stepForward)];
        _slider = [NSSlider sliderWithValue:0 minValue:0 maxValue:1 target:self action:@selector(seek)];
        [self addSubview:_slider];
        _time = [NSTextField labelWithString:AVKitTimeText(NAN)];
        _time.textColor = NSColor.whiteColor;
        _time.alignment = NSTextAlignmentRight;
        [self addSubview:_time];
        [self update];
    }
    return self;
}

- (void)setShowsFrameStepping:(BOOL)shows {
    _showsFrameStepping = shows;
    self.needsLayout = YES;
}

- (void)layout {
    [super layout];
    CGFloat height = NSHeight(self.bounds), left = 4;
    for (NSButton *button in @[ _play, _back, _forward ]) {
        button.hidden = button != _play && !_showsFrameStepping;
        if (button.hidden) continue;
        button.frame = NSMakeRect(left, 0, height, height);
        left += height;
    }
    CGFloat text = 64, right = NSWidth(self.bounds) - text - 8;
    _time.frame = NSMakeRect(right, (height - 17) / 2, text, 17);
    _slider.frame = NSMakeRect(left + 4, 0, MAX(right - left - 8, 0), height);
}

- (double)duration {
    AVPlayerItem *item = _player.currentItem;
    return item ? CMTimeGetSeconds(item.duration) : NAN;
}

- (void)update {
    BOOL playing = _player.rate != 0;
    NSString *label = playing ? @"Pause" : @"Play";
    if (![_play.title isEqual:label]) {
        _play.title = label;
        NSImage *image = [NSImage imageWithSystemSymbolName:playing ? @"pause.fill" : @"play.fill" accessibilityDescription:label];
        if (image) _play.image = image;
    }
    double duration = [self duration], now = _player ? CMTimeGetSeconds(_player.currentTime) : NAN;
    BOOL known = isfinite(duration) && duration > 0;
    _play.enabled = _back.enabled = _forward.enabled = _player.currentItem != nil;
    _slider.enabled = known;
    if (known && !_slider.highlighted) _slider.doubleValue = now / duration;
    _time.stringValue = AVKitTimeText(_player.currentItem ? now : NAN);
}

- (void)togglePlaying {
    AVPlayer *player = _player;
    if (player.rate != 0) {
        [player pause];
    } else {
        // What has ended starts again.
        double duration = [self duration];
        if (isfinite(duration) && CMTimeGetSeconds(player.currentTime) >= duration) [player seekToTime:kCMTimeZero];
        [player play];
    }
    [self update];
}

- (void)seek {
    double duration = [self duration];
    if (!isfinite(duration)) return;
    [_player seekToTime:CMTimeMakeWithSeconds(_slider.doubleValue * duration, 600) toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero];
}

- (void)stepBack { [_player.currentItem stepByCount:-1]; }
- (void)stepForward { [_player.currentItem stepByCount:1]; }

@end

@implementation AVPlayerView {
    AVPlayerLayer *_playerLayer;
    NSView *_videoView;
    AVKitControlBar *_bar;
    AVKitSpeedChoice *_choice;
    id _observer;
    CGPoint _center;
    AVPlayerViewControlsStyle _controlsStyle;
    BOOL _showsFrameSteppingButtons, _showsSharingServiceButton, _showsFullScreenToggleButton, _showsTimecodes, _allowsPictureInPicturePlayback;
    NSMenu *_actionPopUpButtonMenu;
    __weak id<AVPlayerViewPictureInPictureDelegate> _pictureInPictureDelegate;
}

@synthesize player = _player, contentOverlayView = _contentOverlayView, magnification = _magnification;

- (void)setUp {
    _playerLayer = [AVPlayerLayer playerLayerWithPlayer:nil];
    _choice = [AVKitSpeedChoice new];
    _controlsStyle = AVPlayerViewControlsStyleDefault;
    _updatesNowPlayingInfoCenter = _allowsVideoFrameAnalysis = YES;
    _videoFrameAnalysisTypes = AVVideoFrameAnalysisTypeDefault;
    _magnification = 1;
}

- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) [self setUp];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self setUp];
    return self;
}

- (void)dealloc { [self stopObserving]; }

// MARK: What it shows

- (void)viewDidMoveToWindow {
    [super viewDidMoveToWindow];
    if (!self.window) return [self stopObserving];
    if (!_videoView) {
        self.wantsLayer = YES;
        self.layer.backgroundColor = NSColor.blackColor.CGColor;
        self.layer.masksToBounds = YES;
        _videoView = [[NSView alloc] initWithFrame:self.bounds];
        _videoView.wantsLayer = YES;
        [_videoView.layer addSublayer:_playerLayer];
        [self addSubview:_videoView positioned:NSWindowBelow relativeTo:nil];
        _bar = [[AVKitControlBar alloc] initWithFrame:NSZeroRect];
        _bar.player = _player;
        _bar.showsFrameStepping = _showsFrameSteppingButtons;
        _bar.hidden = _controlsStyle == AVPlayerViewControlsStyleNone;
        [self addSubview:_bar];
    }
    [self startObserving];
    self.needsLayout = YES;
}

- (void)layout {
    [super layout];
    NSRect bounds = self.bounds;
    _videoView.frame = _contentOverlayView.frame = bounds;
    _bar.frame = NSMakeRect(0, 0, NSWidth(bounds), MIN(32, NSHeight(bounds)));
    [CATransaction begin];
    CATransaction.disableActions = YES;
    // The point that was zoomed in on stays where it is.
    _playerLayer.frame = CGRectMake(_center.x * (1 - _magnification), _center.y * (1 - _magnification), NSWidth(bounds) * _magnification,
                                    NSHeight(bounds) * _magnification);
    [CATransaction commit];
}

- (void)startObserving {
    if (_observer || !_player || !self.window) return;
    __weak AVKitControlBar *bar = _bar;
    _observer = [_player addPeriodicTimeObserverForInterval:CMTimeMake(1, 4) queue:dispatch_get_main_queue() usingBlock:^(CMTime time) { [bar update]; }];
    [_bar update];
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
    _playerLayer.player = player;
    _bar.player = player;
    [_bar update];
    [self startObserving];
}

- (AVLayerVideoGravity)videoGravity { return _playerLayer.videoGravity; }
- (void)setVideoGravity:(AVLayerVideoGravity)gravity { _playerLayer.videoGravity = gravity; }
- (BOOL)isReadyForDisplay { return _playerLayer.readyForDisplay; }
- (NSRect)videoBounds { return _playerLayer.readyForDisplay ? [_playerLayer convertRect:_playerLayer.videoRect toLayer:self.layer] : NSZeroRect; }

- (NSView *)contentOverlayView {
    if (!_contentOverlayView) {
        _contentOverlayView = [[NSView alloc] initWithFrame:self.bounds];
        if (_bar) [self addSubview:_contentOverlayView positioned:NSWindowBelow relativeTo:_bar];
        else [self addSubview:_contentOverlayView];
    }
    return _contentOverlayView;
}

// MARK: Controls

- (AVPlayerViewControlsStyle)controlsStyle { return _controlsStyle; }

- (void)setControlsStyle:(AVPlayerViewControlsStyle)style {
    _controlsStyle = style;
    _bar.hidden = style == AVPlayerViewControlsStyleNone;
}

- (BOOL)showsFrameSteppingButtons { return _showsFrameSteppingButtons; }

- (void)setShowsFrameSteppingButtons:(BOOL)shows {
    _showsFrameSteppingButtons = shows;
    _bar.showsFrameStepping = shows;
}

- (BOOL)acceptsFirstResponder { return YES; }

- (void)keyDown:(NSEvent *)event {
    BOOL space = [event.charactersIgnoringModifiers isEqual:@" "];
    if (space && _bar && _controlsStyle != AVPlayerViewControlsStyleNone && _player.currentItem) [_bar togglePlaying];
    else [super keyDown:event];
}

- (NSArray<AVPlaybackSpeed *> *)speeds { return _choice.speeds; }
- (void)setSpeeds:(NSArray<AVPlaybackSpeed *> *)speeds { _choice.speeds = speeds; }
- (AVPlaybackSpeed *)selectedSpeed { return _choice.selected; }
- (void)selectSpeed:(AVPlaybackSpeed *)speed { [_choice select:speed player:_player]; }

// MARK: Zooming

- (CGFloat)magnification { return _magnification; }
- (void)setMagnification:(CGFloat)magnification { [self setMagnification:magnification centeredAtPoint:CGPointMake(NSMidX(self.bounds), NSMidY(self.bounds))]; }

- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point {
    _magnification = MIN(MAX(magnification, 1), 64);
    _center = point;
    self.needsLayout = YES;
}

- (void)magnifyWithEvent:(NSEvent *)event {
    if (!_allowsMagnification) return [super magnifyWithEvent:event];
    [self setMagnification:_magnification * (1 + event.magnification) centeredAtPoint:[self convertPoint:event.locationInWindow fromView:nil]];
}

// MARK: What there is none of

- (BOOL)showsSharingServiceButton { return _showsSharingServiceButton; }
- (void)setShowsSharingServiceButton:(BOOL)shows { _showsSharingServiceButton = shows; }
- (BOOL)showsFullScreenToggleButton { return _showsFullScreenToggleButton; }
- (void)setShowsFullScreenToggleButton:(BOOL)shows { _showsFullScreenToggleButton = shows; }
- (BOOL)showsTimecodes { return _showsTimecodes; }
- (void)setShowsTimecodes:(BOOL)shows { _showsTimecodes = shows; }
- (NSMenu *)actionPopUpButtonMenu { return _actionPopUpButtonMenu; }
- (void)setActionPopUpButtonMenu:(NSMenu *)menu { _actionPopUpButtonMenu = menu; }
- (BOOL)allowsPictureInPicturePlayback { return _allowsPictureInPicturePlayback; }
- (void)setAllowsPictureInPicturePlayback:(BOOL)allows { _allowsPictureInPicturePlayback = allows; }
- (id<AVPlayerViewPictureInPictureDelegate>)pictureInPictureDelegate { return _pictureInPictureDelegate; }
- (void)setPictureInPictureDelegate:(id<AVPlayerViewPictureInPictureDelegate>)delegate { _pictureInPictureDelegate = delegate; }

- (BOOL)canBeginTrimming { return NO; }

- (void)beginTrimmingWithCompletionHandler:(void (^)(AVPlayerViewTrimResult))handler {
    if (handler) dispatch_async(dispatch_get_main_queue(), ^{ handler(AVPlayerViewTrimCancelButton); });
}

- (void)flashChapterNumber:(NSUInteger)chapterNumber chapterTitle:(NSString *)chapterTitle {}

@end

#endif
