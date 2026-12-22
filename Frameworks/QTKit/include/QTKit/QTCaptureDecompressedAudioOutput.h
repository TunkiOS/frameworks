#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

@class QTCaptureConnection, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

/// Gives a program the sound of a session as it comes, uncompressed.
@interface QTCaptureDecompressedAudioOutput : QTCaptureOutput
/// Who is told of the sound. It isn't retained.
- (nullable id)delegate;
/// Tells another of the sound, or no one.
- (void)setDelegate:(nullable id)delegate;
/// Called with all sound, on a thread that isn't the main one. It tells the delegate; subclasses can do
/// something else.
- (void)outputAudioSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

/// What a delegate can do.
@interface NSObject (QTCaptureDecompressedAudioOutput_Delegate)
/// Gets some sound, on a thread that isn't the main one. Its memory is freed after, unless a use of it is counted.
- (void)captureOutput:(QTCaptureOutput *)captureOutput didOutputAudioSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

NS_ASSUME_NONNULL_END
