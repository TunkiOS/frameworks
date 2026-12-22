// The members of QTCaptureVideoPreviewOutput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureVideoPreviewOutput

- (NSDictionary *)pixelBufferAttributes { QTKitPlaceholder("-[QTCaptureVideoPreviewOutput pixelBufferAttributes]"); }
- (void)setPixelBufferAttributes:(NSDictionary *)pixelBufferAttributes { QTKitPlaceholder("-[QTCaptureVideoPreviewOutput setPixelBufferAttributes:]"); }
- (id)delegate { QTKitPlaceholder("-[QTCaptureVideoPreviewOutput delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTCaptureVideoPreviewOutput setDelegate:]"); }
- (void)outputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection { QTKitPlaceholder("-[QTCaptureVideoPreviewOutput outputVideoFrame:withSampleBuffer:fromConnection:]"); }

@end
