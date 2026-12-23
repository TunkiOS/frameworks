#import "Internal.h"

CGRect AVFXPlace(CGSize size, CGRect bounds, NSString *gravity) {
    if (size.width <= 0 || size.height <= 0) return CGRectZero;
    // One that is larger than the layer only shows what is in it.
    BOOL isFilled = [gravity isEqual:AVLayerVideoGravityResize] || [gravity isEqual:AVLayerVideoGravityResizeAspectFill];
    return isFilled ? bounds : AVMakeRectWithAspectRatioInsideRect(size, bounds);
}
void AVFXShow(CALayer *layer, AVFXPicture *picture, NSString *gravity) {
    CGImageRef image = picture ? AVFXCopyImage(picture) : NULL;
    CGRect part = CGRectMake(0, 0, 1, 1), bounds = layer.bounds;
    BOOL isWhole = ![gravity isEqual:AVLayerVideoGravityResize] && ![gravity isEqual:AVLayerVideoGravityResizeAspectFill];
    if (image && [gravity isEqual:AVLayerVideoGravityResizeAspectFill] && bounds.size.width > 0 && bounds.size.height > 0) {
        // The middle of the picture, in the shape of the layer.
        CGFloat shape = bounds.size.width / bounds.size.height, own = (CGFloat)CGImageGetWidth(image) / CGImageGetHeight(image);
        if (own > shape) part = CGRectMake((1 - shape / own) / 2, 0, shape / own, 1);
        else part = CGRectMake(0, (1 - own / shape) / 2, 1, own / shape);
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    layer.contentsGravity = isWhole ? kCAGravityResizeAspect : kCAGravityResize;
    layer.contentsRect = part;
    layer.contents = (__bridge id)image;
    [CATransaction commit];
    CGImageRelease(image);
}

@implementation AVPlayerLayer {
    AVPlayer *_shown;
    NSString *_gravity;
    BOOL _isShowing;
    NSDictionary *_attributes;
    AVFXPicture *_picture;
}
+ (AVPlayerLayer *)playerLayerWithPlayer:(AVPlayer *)player {
    AVPlayerLayer *layer = [self layer];
    layer.player = player;
    return layer;
}
- (instancetype)init {
    if ((self = [super init])) _gravity = AVLayerVideoGravityResizeAspect;
    return self;
}
- (instancetype)initWithLayer:(id)layer {
    if ((self = [super initWithLayer:layer]) && [layer isKindOfClass:AVPlayerLayer.class]) {
        AVPlayerLayer *other = layer;
        _gravity = other->_gravity, _isShowing = other->_isShowing, _picture = other->_picture, _shown = other->_shown;
    }
    return self;
}
- (AVPlayer *)player { return _shown; }
- (void)setPlayer:(AVPlayer *)value {
    [_shown removeLayer:self];
    _shown = value;
    [value addLayer:self];
    [self refresh];
}
- (AVLayerVideoGravity)videoGravity { return _gravity; }
- (void)setVideoGravity:(AVLayerVideoGravity)value {
    _gravity = [value copy];
    AVFXShow(self, _picture, _gravity);
}
- (void)refresh {
    AVPlayerItem *item = _shown.currentItem;
    BOOL isHidden = NO;
    for (AVPlayerItemOutput *output in item.outputs) if (output.suppressesPlayerRendering) isHidden = YES;
    _picture = item.status == AVPlayerItemStatusReadyToPlay && !isHidden ? item.shownPicture : nil;
    if (_picture) {
        for (AVPlayerItemTrack *track in item.tracks) {
            if (!track.isEnabled || ![track.assetTrack.mediaType isEqual:AVMediaTypeVideo]) continue;
            CGAffineTransform transform = track.assetTrack.preferredTransform;
            if (!CGAffineTransformIsIdentity(transform)) _picture = [_picture turned:transform];
            break;
        }
    }
    AVFXShow(self, _picture, _gravity);
    BOOL isShowing = _picture != nil;
    if (isShowing == _isShowing) return;
    [self willChangeValueForKey:@"readyForDisplay"];
    _isShowing = isShowing;
    [self didChangeValueForKey:@"readyForDisplay"];
}
- (void)layoutSublayers {
    [super layoutSublayers];
    // What is cut off depends on the size of the layer.
    if ([_gravity isEqual:AVLayerVideoGravityResizeAspectFill]) AVFXShow(self, _picture, _gravity);
}
- (BOOL)isReadyForDisplay { return _isShowing; }
- (CGRect)videoRect { return AVFXPlace(_shown.currentItem.presentationSize, self.bounds, _gravity); }
- (NSDictionary<NSString *, id> *)pixelBufferAttributes { return _attributes; }
- (void)setPixelBufferAttributes:(NSDictionary<NSString *, id> *)value { _attributes = [value copy]; }
- (CVPixelBufferRef)copyDisplayedPixelBuffer { return _picture ? AVFXCopyPixels(_picture, _attributes) : NULL; }
// Captions aren't drawn, so there is no preview of them either.
- (void)setCaptionPreviewProfileID:(NSString *)profileID position:(CGPoint)position text:(NSString *)text {}
- (void)stopShowingCaptionPreview {}
@end

@interface AVSampleBufferDisplayLayer ()
@property (nonatomic) BOOL preventsCapture, preventsDisplaySleepDuringVideoPlayback;
@end

@implementation AVSampleBufferDisplayLayer {
    AVSampleBufferVideoRenderer *_renderer;
    NSString *_gravity;
    BOOL _isShowing;
    AVFXPicture *_picture;
}
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _gravity = AVLayerVideoGravityResizeAspect, _renderer = [AVSampleBufferVideoRenderer new], _preventsDisplaySleepDuringVideoPlayback = YES;
    __weak AVSampleBufferDisplayLayer *weak = self;
    _renderer.show = ^(AVFXPicture *picture) { [weak take:picture]; };
    return self;
}
- (instancetype)initWithLayer:(id)layer {
    if ((self = [super initWithLayer:layer]) && [layer isKindOfClass:AVSampleBufferDisplayLayer.class]) {
        AVSampleBufferDisplayLayer *other = layer;
        _gravity = other->_gravity, _renderer = other->_renderer, _picture = other->_picture, _isShowing = other->_isShowing;
    }
    return self;
}
- (void)take:(AVFXPicture *)picture {
    _picture = picture;
    AVFXShow(self, picture, _gravity);
    BOOL isShowing = picture != nil;
    if (isShowing == _isShowing) return;
    [self willChangeValueForKey:@"readyForDisplay"];
    _isShowing = isShowing;
    [self didChangeValueForKey:@"readyForDisplay"];
    [NSNotificationCenter.defaultCenter postNotificationName:AVSampleBufferDisplayLayerReadyForDisplayDidChangeNotification object:self];
}
- (void)layoutSublayers {
    [super layoutSublayers];
    if ([_gravity isEqual:AVLayerVideoGravityResizeAspectFill]) AVFXShow(self, _picture, _gravity);
}
- (AVLayerVideoGravity)videoGravity { return _gravity; }
- (void)setVideoGravity:(AVLayerVideoGravity)value {
    _gravity = [value copy];
    AVFXShow(self, _picture, _gravity);
}
- (BOOL)isReadyForDisplay { return _isShowing; }
- (AVSampleBufferVideoRenderer *)sampleBufferRenderer { return _renderer; }

- (CMTimebaseRef)controlTimebase { return self.synchronizer ? NULL : _renderer.followed; }
- (void)setControlTimebase:(CMTimebaseRef)value {
    if (self.synchronizer) THROW(NSInternalInconsistencyException, "the timebase of a layer that was added to a synchronizer can't be set");
    _renderer.followed = value;
}
- (CMTimebaseRef)followed { return _renderer.followed; }
- (void)setFollowed:(CMTimebaseRef)value { _renderer.followed = value; }
- (AVSampleBufferRenderSynchronizer *)synchronizer { return _renderer.synchronizer; }
- (void)setSynchronizer:(AVSampleBufferRenderSynchronizer *)value { _renderer.synchronizer = value; }

- (CMTimebaseRef)timebase { return _renderer.timebase; }
- (AVQueuedSampleBufferRenderingStatus)status { return _renderer.status; }
- (NSError *)error { return _renderer.error; }
- (void)enqueueSampleBuffer:(CMSampleBufferRef)sampleBuffer { [_renderer enqueueSampleBuffer:sampleBuffer]; }
- (void)flush { [_renderer flush]; }
- (void)flushAndRemoveImage { [_renderer flushWithRemovalOfDisplayedImage:YES completionHandler:nil]; }
- (BOOL)requiresFlushToResumeDecoding { return _renderer.requiresFlushToResumeDecoding; }
- (BOOL)isReadyForMoreMediaData { return _renderer.readyForMoreMediaData; }
- (void)requestMediaDataWhenReadyOnQueue:(dispatch_queue_t)queue usingBlock:(void (^)(void))block { [_renderer requestMediaDataWhenReadyOnQueue:queue usingBlock:block]; }
- (void)stopRequestingMediaData { [_renderer stopRequestingMediaData]; }
- (BOOL)hasSufficientMediaDataForReliablePlaybackStart { return _renderer.hasSufficientMediaDataForReliablePlaybackStart; }
- (BOOL)outputObscuredDueToInsufficientExternalProtection { return NO; }
@end
