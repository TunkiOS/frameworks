// The members of QTCaptureLayer.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureLayer

+ (id)layerWithSession:(QTCaptureSession *)session { QTKitPlaceholder("+[QTCaptureLayer layerWithSession:]"); }
- (instancetype)initWithSession:(QTCaptureSession *)session { QTKitPlaceholder("-[QTCaptureLayer initWithSession:]"); }
- (void)setSession:(QTCaptureSession *)session { QTKitPlaceholder("-[QTCaptureLayer setSession:]"); }
- (QTCaptureSession *)session { QTKitPlaceholder("-[QTCaptureLayer session]"); }

@end
