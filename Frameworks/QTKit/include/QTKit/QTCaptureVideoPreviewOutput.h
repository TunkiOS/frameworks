#import <CoreVideo/CoreVideo.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

@class QTCaptureConnection, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

/// Gives a program the pictures of a session to show. Those that come while it is busy are left out.
@interface QTCaptureVideoPreviewOutput : QTCaptureOutput
/// What pictures should be, by Core Video's keys. It is empty at first: they come as the device has them.
- (NSDictionary *)pixelBufferAttributes;
/// Asks for other pixels or another size. Raises an exception for pixels that can't be made.
- (void)setPixelBufferAttributes:(nullable NSDictionary *)pixelBufferAttributes;
/// Who is told of the pictures. It isn't retained.
- (nullable id)delegate;
/// Tells another of the pictures, or no one.
- (void)setDelegate:(nullable id)delegate;
/// Called with each picture, on a thread that isn't the main one. It tells the delegate; subclasses can do
/// something else.
- (void)outputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

/// What a delegate can do.
@interface NSObject (QTCaptureVideoPreviewOutput_Delegate)
/// Gets a picture, on a thread that isn't the main one. The sample buffer's memory is freed after, unless a use of it is
/// counted.
- (void)captureOutput:(QTCaptureOutput *)captureOutput didOutputVideoFrame:(CVImageBufferRef)videoFrame withSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

NS_ASSUME_NONNULL_END
