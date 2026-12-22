// The members of QTCaptureDeviceInput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureDeviceInput

+ (id)deviceInputWithDevice:(QTCaptureDevice *)device { QTKitPlaceholder("+[QTCaptureDeviceInput deviceInputWithDevice:]"); }
- (instancetype)initWithDevice:(QTCaptureDevice *)device { QTKitPlaceholder("-[QTCaptureDeviceInput initWithDevice:]"); }
- (QTCaptureDevice *)device { QTKitPlaceholder("-[QTCaptureDeviceInput device]"); }

@end
