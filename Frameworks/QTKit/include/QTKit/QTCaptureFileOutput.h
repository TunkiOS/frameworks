#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>
#import <QTKit/QTTime.h>

@class QTCaptureConnection, QTCompressionOptions, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

/// Which file gets the samples that the delegate is being told of when files change.
typedef NSUInteger QTCaptureFileOutputBufferDestination;
enum {
    /// They are the first in the new one.
    QTCaptureFileOutputBufferDestinationNewFile = 1,
    /// They are the last in the old one.
    QTCaptureFileOutputBufferDestinationOldFile = 2,
};

/// Records what a session brings to files. `QTCaptureMovieFileOutput` is the one to use.
@interface QTCaptureFileOutput : QTCaptureOutput
/// The file it records to, or nil when it doesn't.
- (nullable NSURL *)outputFileURL;
/// Records to another file, in place of any there. Nil ends recording. Nothing is lost between two files, and the delegate
/// is told when each is finished. Raises an exception for a URL that isn't a file's.
- (void)recordToOutputFileURL:(nullable NSURL *)url;
/// The same, and says which file gets the samples that the delegate is being told of.
- (void)recordToOutputFileURL:(nullable NSURL *)url bufferDestination:(QTCaptureFileOutputBufferDestination)bufferDestination;
/// Whether recording is paused.
- (BOOL)isRecordingPaused;
/// Leaves what comes from now on out of the file. In the delegate, the samples it is being told of are the last in it.
- (void)pauseRecording;
/// Goes on in the same file. In the delegate, the samples it is being told of are the first.
- (void)resumeRecording;
/// How a connection's media is compressed. Nil, as at first, is for as it comes.
- (nullable QTCompressionOptions *)compressionOptionsForConnection:(QTCaptureConnection *)connection;
/// Compresses a connection's media another way, in the files that are started from now on.
- (void)setCompressionOptions:(nullable QTCompressionOptions *)compressionOptions forConnection:(QTCaptureConnection *)connection;
/// The largest that pictures are recorded, in their own shape. Zero, as at first, is for any size.
- (NSSize)maximumVideoSize;
/// Makes larger pictures smaller, in the files that are started from now on.
- (void)setMaximumVideoSize:(NSSize)maximumVideoSize;
/// The least time between two pictures, in seconds: 0 at first, for all of them.
- (NSTimeInterval)minimumVideoFrameInterval;
/// Leaves out pictures that follow another sooner than this.
- (void)setMinimumVideoFrameInterval:(NSTimeInterval)minimumVideoFrameInterval;
/// How long the file is by now, or the last one when there is none.
- (QTTime)recordedDuration;
/// How many bytes of media are in the file by now, or in the last one.
- (UInt64)recordedFileSize;
/// How long a file gets before it ends, unless the delegate has it go on. `QTZeroTime`, as at first, is for no limit.
- (QTTime)maximumRecordedDuration;
/// Limits how long files get.
- (void)setMaximumRecordedDuration:(QTTime)maximumRecordedDuration;
/// The same in bytes. 0, as at first, is for no limit.
- (UInt64)maximumRecordedFileSize;
/// Limits how large files get.
- (void)setMaximumRecordedFileSize:(UInt64)maximumRecordedFileSize;
/// Who is told of files and samples, and asked when to change files. It isn't retained.
- (nullable id)delegate;
/// Tells another, or no one.
- (void)setDelegate:(nullable id)delegate;
@end

/// What a delegate can do. All of it is called on a thread that isn't the main one.
@interface NSObject (QTCaptureFileOutput_Delegate)
/// Gets samples before they are recorded, and also when nothing is. The file can be changed here, or paused, at exactly
/// these. Their memory is freed after, unless a use of it is counted.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didOutputSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
/// Told before anything is written to a file.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput willStartRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
/// Told that a file is being written.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didStartRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
/// Asked whether a file should end, for a limit or because something was lost. After YES the next is called.
- (BOOL)captureOutput:(QTCaptureFileOutput *)captureOutput shouldChangeOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(NSError *)error;
/// Told that a file can't go on. Recording stops unless another file is started here.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput mustChangeOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(NSError *)error;
/// Told that nothing more goes in a file. Without an error, that was asked for.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput willFinishRecordingToOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(nullable NSError *)error;
/// Told that a file is finished and can be opened. With an error, `QTErrorRecordingSuccessfullyFinishedKey` in its user
/// info says whether it can.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didFinishRecordingToOutputFileAtURL:(NSURL *)outputFileURL forConnections:(NSArray *)connections dueToError:(nullable NSError *)error;
/// Told that a file is paused.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didPauseRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
/// Told that a file goes on.
- (void)captureOutput:(QTCaptureFileOutput *)captureOutput didResumeRecordingToOutputFileAtURL:(NSURL *)fileURL forConnections:(NSArray *)connections;
@end

NS_ASSUME_NONNULL_END
