#import <AVKit/AVKit.h>
#if TARGET_OS_OSX

@implementation AVCaptureView {
    AVCaptureVideoPreviewLayer *_preview;
    AVLayerVideoGravity _videoGravity;
}

- (void)setSession:(AVCaptureSession *)session showVideoPreview:(BOOL)showVideoPreview showAudioPreview:(BOOL)showAudioPreview {
    _session = session;
    [_preview removeFromSuperlayer];
    _preview = nil;
    if (!session || !showVideoPreview) return;
    self.wantsLayer = YES;
    _preview = [AVCaptureVideoPreviewLayer layerWithSession:session];
    _preview.videoGravity = self.videoGravity;
    _preview.frame = self.bounds;
    [self.layer addSublayer:_preview];
}

- (void)layout {
    [super layout];
    _preview.frame = self.bounds;
}

- (AVCaptureFileOutput *)fileOutput {
    for (AVCaptureOutput *output in _session.outputs) {
        if ([output isKindOfClass:AVCaptureFileOutput.class]) return (AVCaptureFileOutput *)output;
    }
    return nil;
}

- (AVLayerVideoGravity)videoGravity { return _videoGravity ?: AVLayerVideoGravityResizeAspect; }

- (void)setVideoGravity:(AVLayerVideoGravity)gravity {
    _videoGravity = [gravity copy];
    _preview.videoGravity = self.videoGravity;
}

@end

#endif
