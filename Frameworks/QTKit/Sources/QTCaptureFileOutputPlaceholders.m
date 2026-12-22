// The members of QTCaptureFileOutput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureFileOutput

- (NSURL *)outputFileURL { QTKitPlaceholder("-[QTCaptureFileOutput outputFileURL]"); }
- (void)recordToOutputFileURL:(NSURL *)url { QTKitPlaceholder("-[QTCaptureFileOutput recordToOutputFileURL:]"); }
- (void)recordToOutputFileURL:(NSURL *)url bufferDestination:(QTCaptureFileOutputBufferDestination)bufferDestination { QTKitPlaceholder("-[QTCaptureFileOutput recordToOutputFileURL:bufferDestination:]"); }
- (BOOL)isRecordingPaused { QTKitPlaceholder("-[QTCaptureFileOutput isRecordingPaused]"); }
- (void)pauseRecording { QTKitPlaceholder("-[QTCaptureFileOutput pauseRecording]"); }
- (void)resumeRecording { QTKitPlaceholder("-[QTCaptureFileOutput resumeRecording]"); }
- (QTCompressionOptions *)compressionOptionsForConnection:(QTCaptureConnection *)connection { QTKitPlaceholder("-[QTCaptureFileOutput compressionOptionsForConnection:]"); }
- (void)setCompressionOptions:(QTCompressionOptions *)compressionOptions forConnection:(QTCaptureConnection *)connection { QTKitPlaceholder("-[QTCaptureFileOutput setCompressionOptions:forConnection:]"); }
- (NSSize)maximumVideoSize { QTKitPlaceholder("-[QTCaptureFileOutput maximumVideoSize]"); }
- (void)setMaximumVideoSize:(NSSize)maximumVideoSize { QTKitPlaceholder("-[QTCaptureFileOutput setMaximumVideoSize:]"); }
- (NSTimeInterval)minimumVideoFrameInterval { QTKitPlaceholder("-[QTCaptureFileOutput minimumVideoFrameInterval]"); }
- (void)setMinimumVideoFrameInterval:(NSTimeInterval)minimumVideoFrameInterval { QTKitPlaceholder("-[QTCaptureFileOutput setMinimumVideoFrameInterval:]"); }
- (QTTime)recordedDuration { QTKitPlaceholder("-[QTCaptureFileOutput recordedDuration]"); }
- (UInt64)recordedFileSize { QTKitPlaceholder("-[QTCaptureFileOutput recordedFileSize]"); }
- (QTTime)maximumRecordedDuration { QTKitPlaceholder("-[QTCaptureFileOutput maximumRecordedDuration]"); }
- (void)setMaximumRecordedDuration:(QTTime)maximumRecordedDuration { QTKitPlaceholder("-[QTCaptureFileOutput setMaximumRecordedDuration:]"); }
- (UInt64)maximumRecordedFileSize { QTKitPlaceholder("-[QTCaptureFileOutput maximumRecordedFileSize]"); }
- (void)setMaximumRecordedFileSize:(UInt64)maximumRecordedFileSize { QTKitPlaceholder("-[QTCaptureFileOutput setMaximumRecordedFileSize:]"); }
- (id)delegate { QTKitPlaceholder("-[QTCaptureFileOutput delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTCaptureFileOutput setDelegate:]"); }

@end
