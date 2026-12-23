#import <AVKit/AVKit.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>

NSString *const AVKitErrorDomain = @"AVKitErrorDomain";

@implementation AVPictureInPictureVideoCallViewController
@end
#endif

// There is no window above all others to show a video in. A controller keeps what it is given, and says that it can't start.

@implementation AVPictureInPictureControllerContentSource {
    AVSampleBufferDisplayLayer *_sampleBufferDisplayLayer;
    __weak id<AVPictureInPictureSampleBufferPlaybackDelegate> _sampleBufferPlaybackDelegate;
#if !TARGET_OS_OSX
    __weak UIView *_callView;
    AVPictureInPictureVideoCallViewController *_callController;
#endif
}

- (AVSampleBufferDisplayLayer *)sampleBufferDisplayLayer { return _sampleBufferDisplayLayer; }
- (id<AVPictureInPictureSampleBufferPlaybackDelegate>)sampleBufferPlaybackDelegate { return _sampleBufferPlaybackDelegate; }

- (instancetype)initWithPlayerLayer:(AVPlayerLayer *)playerLayer {
    NSParameterAssert(playerLayer != nil);
    if ((self = [super init])) _playerLayer = playerLayer;
    return self;
}

- (instancetype)initWithSampleBufferDisplayLayer:(AVSampleBufferDisplayLayer *)sampleBufferDisplayLayer
                                playbackDelegate:(id<AVPictureInPictureSampleBufferPlaybackDelegate>)playbackDelegate {
    if ((self = [super init])) {
        _sampleBufferDisplayLayer = sampleBufferDisplayLayer;
        _sampleBufferPlaybackDelegate = playbackDelegate;
    }
    return self;
}

#if !TARGET_OS_OSX
- (instancetype)initWithActiveVideoCallSourceView:(UIView *)sourceView
                            contentViewController:(AVPictureInPictureVideoCallViewController *)contentViewController {
    if ((self = [super init])) {
        _callView = sourceView;
        _callController = contentViewController;
    }
    return self;
}

- (UIView *)activeVideoCallSourceView { return _callView; }
- (AVPictureInPictureVideoCallViewController *)activeVideoCallContentViewController { return _callController; }
#endif

@end

@implementation AVPictureInPictureController

+ (BOOL)isPictureInPictureSupported { return NO; }

#if TARGET_OS_OSX
+ (NSImage *)pictureInPictureButtonStartImage {
    return [NSImage imageWithSystemSymbolName:@"pip.enter" accessibilityDescription:nil] ?: [[NSImage alloc] initWithSize:NSMakeSize(26, 21)];
}

+ (NSImage *)pictureInPictureButtonStopImage {
    return [NSImage imageWithSystemSymbolName:@"pip.exit" accessibilityDescription:nil] ?: [[NSImage alloc] initWithSize:NSMakeSize(26, 21)];
}
#else
+ (UIImage *)pictureInPictureButtonStartImageCompatibleWithTraitCollection:(UITraitCollection *)traitCollection {
    return [UIImage systemImageNamed:@"pip.enter" compatibleWithTraitCollection:traitCollection] ?: [UIImage new];
}

+ (UIImage *)pictureInPictureButtonStopImageCompatibleWithTraitCollection:(UITraitCollection *)traitCollection {
    return [UIImage systemImageNamed:@"pip.exit" compatibleWithTraitCollection:traitCollection] ?: [UIImage new];
}

+ (UIImage *)pictureInPictureButtonStartImage { return [self pictureInPictureButtonStartImageCompatibleWithTraitCollection:nil]; }
+ (UIImage *)pictureInPictureButtonStopImage { return [self pictureInPictureButtonStopImageCompatibleWithTraitCollection:nil]; }
#endif

- (instancetype)initWithContentSource:(AVPictureInPictureControllerContentSource *)contentSource {
    if ((self = [super init])) {
        _contentSource = contentSource;
        _playerLayer = contentSource.playerLayer;
    }
    return self;
}

- (instancetype)initWithPlayerLayer:(AVPlayerLayer *)playerLayer {
    NSParameterAssert(playerLayer != nil);
    return [self initWithContentSource:[[AVPictureInPictureControllerContentSource alloc] initWithPlayerLayer:playerLayer]];
}

- (void)setContentSource:(AVPictureInPictureControllerContentSource *)contentSource {
    _contentSource = contentSource;
    // QUIRK: without a source, the controller still has the layer of its last one. Observed on macOS 27.0. Pinned by pictureInPicture()
    // in Tests/main.swift.
    if (contentSource) _playerLayer = contentSource.playerLayer;
}

- (void)startPictureInPicture {
    dispatch_async(dispatch_get_main_queue(), ^{
        id<AVPictureInPictureControllerDelegate> delegate = self.delegate;
        if (![delegate respondsToSelector:@selector(pictureInPictureController:failedToStartPictureInPictureWithError:)]) return;
        // The domain and the code that AVError.h has on iOS.
        [delegate pictureInPictureController:self failedToStartPictureInPictureWithError:[NSError errorWithDomain:@"AVKitErrorDomain" code:-1001 userInfo:nil]];
    });
}

- (void)stopPictureInPicture {}
- (void)invalidatePlaybackState {}

- (BOOL)isPictureInPicturePossible { return NO; }
- (BOOL)isPictureInPictureActive { return NO; }
- (BOOL)isPictureInPictureSuspended { return NO; }

@end
