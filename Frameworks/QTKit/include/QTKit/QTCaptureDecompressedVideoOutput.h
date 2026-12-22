#import <CoreVideo/CoreVideo.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

@class QTCaptureConnection, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureDecompressedVideoOutput : QTCaptureOutput
- (NSDictionary *)pixelBufferAttributes;
- (void)setPixelBufferAttributes:(nullable NSDictionary *)pixelBufferAttributes;
- (NSTimeInterval)minimumVideoFrameInterval;
- (void)setMinimumVideoFrameInterval:(NSTimeInterval)minimumVideoFrameInterval;
- (BOOL)automaticallyDropsLateVideoFrames;
- (void)setAutomaticallyDropsLateVideoFrames:(BOOL)automaticallyDropsLateVideoFrames;
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
- (void)outputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

@interface NSObject (QTCaptureDecompressedVideoOutput_Delegate)
- (void)captureOutput:(QTCaptureOutput *)captureOutput didOutputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
- (void)captureOutput:(QTCaptureOutput *)captureOutput didDropVideoFrameWithSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

NS_ASSUME_NONNULL_END
