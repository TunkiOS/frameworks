#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

@class QTCaptureConnection, QTSampleBuffer;

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureDecompressedAudioOutput : QTCaptureOutput
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
- (void)outputAudioSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

@interface NSObject (QTCaptureDecompressedAudioOutput_Delegate)
- (void)captureOutput:(QTCaptureOutput *)captureOutput didOutputAudioSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection;
@end

NS_ASSUME_NONNULL_END
