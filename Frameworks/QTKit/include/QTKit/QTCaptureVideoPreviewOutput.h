#import <CoreVideo/CoreVideo.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

@class QTCaptureConnection, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureVideoPreviewOutput : QTCaptureOutput
- (NSDictionary *)pixelBufferAttributes;
- (void)setPixelBufferAttributes:(nullable NSDictionary *)pixelBufferAttributes;
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
- (void)outputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

@interface NSObject (QTCaptureVideoPreviewOutput_Delegate)
- (void)captureOutput:(QTCaptureOutput *)captureOutput didOutputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

NS_ASSUME_NONNULL_END
