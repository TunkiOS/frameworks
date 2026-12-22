// The members of QTCaptureSession.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureSession

- (NSArray *)inputs { QTKitPlaceholder("-[QTCaptureSession inputs]"); }
- (BOOL)addInput:(QTCaptureInput *)input error:(NSError **)errorPtr { QTKitPlaceholder("-[QTCaptureSession addInput:error:]"); }
- (void)removeInput:(QTCaptureInput *)input { QTKitPlaceholder("-[QTCaptureSession removeInput:]"); }
- (NSArray *)outputs { QTKitPlaceholder("-[QTCaptureSession outputs]"); }
- (BOOL)addOutput:(QTCaptureOutput *)output error:(NSError **)errorPtr { QTKitPlaceholder("-[QTCaptureSession addOutput:error:]"); }
- (void)removeOutput:(QTCaptureOutput *)output { QTKitPlaceholder("-[QTCaptureSession removeOutput:]"); }
- (BOOL)isRunning { QTKitPlaceholder("-[QTCaptureSession isRunning]"); }
- (void)startRunning { QTKitPlaceholder("-[QTCaptureSession startRunning]"); }
- (void)stopRunning { QTKitPlaceholder("-[QTCaptureSession stopRunning]"); }

@end
