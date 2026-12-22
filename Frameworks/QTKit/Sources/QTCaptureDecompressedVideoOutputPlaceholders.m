// The members of QTCaptureDecompressedVideoOutput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureDecompressedVideoOutput

- (NSDictionary *)pixelBufferAttributes { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput pixelBufferAttributes]"); }
- (void)setPixelBufferAttributes:(NSDictionary *)pixelBufferAttributes { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput setPixelBufferAttributes:]"); }
- (NSTimeInterval)minimumVideoFrameInterval { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput minimumVideoFrameInterval]"); }
- (void)setMinimumVideoFrameInterval:(NSTimeInterval)minimumVideoFrameInterval { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput setMinimumVideoFrameInterval:]"); }
- (BOOL)automaticallyDropsLateVideoFrames { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput automaticallyDropsLateVideoFrames]"); }
- (void)setAutomaticallyDropsLateVideoFrames:(BOOL)automaticallyDropsLateVideoFrames { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput setAutomaticallyDropsLateVideoFrames:]"); }
- (id)delegate { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput setDelegate:]"); }
- (void)outputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection { QTKitPlaceholder("-[QTCaptureDecompressedVideoOutput outputVideoFrame:withSampleBuffer:fromConnection:]"); }

@end
