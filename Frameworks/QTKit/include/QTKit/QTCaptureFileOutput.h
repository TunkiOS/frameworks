#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>
#import <QTKit/QTTime.h>

@class QTCaptureConnection, QTCompressionOptions, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

typedef NSUInteger QTCaptureFileOutputBufferDestination;
enum {
    QTCaptureFileOutputBufferDestinationNewFile = 1,
    QTCaptureFileOutputBufferDestinationOldFile = 2,
};

@interface QTCaptureFileOutput : QTCaptureOutput
- (nullable NSURL *)outputFileURL;
- (void)recordToOutputFileURL:(nullable NSURL *)url;
- (void)recordToOutputFileURL:(nullable NSURL *)url bufferDestination:(QTCaptureFileOutputBufferDestination)bufferDestination;
- (BOOL)isRecordingPaused;
- (void)pauseRecording;
- (void)resumeRecording;
- (nullable QTCompressionOptions *)compressionOptionsForConnection:(QTCaptureConnection *)connection;
- (void)setCompressionOptions:(nullable QTCompressionOptions *)compressionOptions forConnection:(QTCaptureConnection *)connection;
- (NSSize)maximumVideoSize;
- (void)setMaximumVideoSize:(NSSize)maximumVideoSize;
- (NSTimeInterval)minimumVideoFrameInterval;
- (void)setMinimumVideoFrameInterval:(NSTimeInterval)minimumVideoFrameInterval;
- (QTTime)recordedDuration;
- (UInt64)recordedFileSize;
- (QTTime)maximumRecordedDuration;
- (void)setMaximumRecordedDuration:(QTTime)maximumRecordedDuration;
- (UInt64)maximumRecordedFileSize;
- (void)setMaximumRecordedFileSize:(UInt64)maximumRecordedFileSize;
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
@end

@interface NSObject (QTCaptureFileOutput_Delegate)
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didOutputSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput willStartRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didStartRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
- (BOOL)captureOutput:(QTCaptureFileOutput *)captureOutput shouldChangeOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(NSError *)error;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput mustChangeOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(NSError *)error;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput willFinishRecordingToOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(NSError *)error;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didFinishRecordingToOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(NSError *)error;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didPauseRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didResumeRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
@end

NS_ASSUME_NONNULL_END
