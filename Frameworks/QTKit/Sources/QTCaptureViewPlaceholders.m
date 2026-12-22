// The members of QTCaptureView.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureView

- (QTCaptureSession *)captureSession { QTKitPlaceholder("-[QTCaptureView captureSession]"); }
- (void)setCaptureSession:(QTCaptureSession *)captureSession { QTKitPlaceholder("-[QTCaptureView setCaptureSession:]"); }
- (NSArray *)availableVideoPreviewConnections { QTKitPlaceholder("-[QTCaptureView availableVideoPreviewConnections]"); }
- (QTCaptureConnection *)videoPreviewConnection { QTKitPlaceholder("-[QTCaptureView videoPreviewConnection]"); }
- (void)setVideoPreviewConnection:(QTCaptureConnection *)videoPreviewConnection { QTKitPlaceholder("-[QTCaptureView setVideoPreviewConnection:]"); }
- (NSColor *)fillColor { QTKitPlaceholder("-[QTCaptureView fillColor]"); }
- (void)setFillColor:(NSColor *)fillColor { QTKitPlaceholder("-[QTCaptureView setFillColor:]"); }
- (BOOL)preservesAspectRatio { QTKitPlaceholder("-[QTCaptureView preservesAspectRatio]"); }
- (void)setPreservesAspectRatio:(BOOL)preservesAspectRatio { QTKitPlaceholder("-[QTCaptureView setPreservesAspectRatio:]"); }
- (NSRect)previewBounds { QTKitPlaceholder("-[QTCaptureView previewBounds]"); }
- (id)delegate { QTKitPlaceholder("-[QTCaptureView delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTCaptureView setDelegate:]"); }

@end
