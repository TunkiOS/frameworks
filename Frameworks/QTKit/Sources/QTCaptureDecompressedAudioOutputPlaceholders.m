// The members of QTCaptureDecompressedAudioOutput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureDecompressedAudioOutput

- (id)delegate { QTKitPlaceholder("-[QTCaptureDecompressedAudioOutput delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTCaptureDecompressedAudioOutput setDelegate:]"); }
- (void)outputAudioSampleBuffer:(QTSampleBuffer *)sampleBuffer fromConnection:(QTCaptureConnection *)connection { QTKitPlaceholder("-[QTCaptureDecompressedAudioOutput outputAudioSampleBuffer:fromConnection:]"); }

@end
