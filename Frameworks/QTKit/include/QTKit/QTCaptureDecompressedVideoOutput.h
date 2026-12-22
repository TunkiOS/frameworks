#import <CoreVideo/CoreVideo.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

@class QTCaptureConnection, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

/// Gives a program every picture of a session, uncompressed.
@interface QTCaptureDecompressedVideoOutput : QTCaptureOutput
/// What pictures should be, by Core Video's keys. It is empty at first: they come as the device has them.
- (NSDictionary *)pixelBufferAttributes;
/// Asks for other pixels or another size. Raises an exception for pixels that can't be made.
- (void)setPixelBufferAttributes:(nullable NSDictionary *)pixelBufferAttributes;
/// The least time between two pictures, in seconds: 0 at first, for all of them.
- (NSTimeInterval)minimumVideoFrameInterval;
/// Leaves out pictures that follow another sooner than this.
- (void)setMinimumVideoFrameInterval:(NSTimeInterval)minimumVideoFrameInterval;
/// Whether pictures that come while the delegate is busy are dropped. At first they wait.
- (BOOL)automaticallyDropsLateVideoFrames;
/// Drops late pictures, or has them wait.
- (void)setAutomaticallyDropsLateVideoFrames:(BOOL)automaticallyDropsLateVideoFrames;
/// Who is told of the pictures. It isn't retained.
- (nullable id)delegate;
/// Tells another of the pictures, or no one.
- (void)setDelegate:(nullable id)delegate;
/// Called with each picture, on a thread that isn't the main one. It tells the delegate; subclasses can do
/// something else.
- (void)outputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

/// What a delegate can do.
@interface NSObject (QTCaptureDecompressedVideoOutput_Delegate)
/// Gets a picture, on a thread that isn't the main one. The sample buffer's memory is freed after, unless a use of it is
/// counted.
- (void)captureOutput:(QTCaptureOutput *)captureOutput didOutputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
/// Told of a picture that was dropped, perhaps while it is still busy with another. The buffer has no pixels.
- (void)captureOutput:(QTCaptureOutput *)captureOutput didDropVideoFrameWithSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

NS_ASSUME_NONNULL_END
