// The members of QTCaptureOutput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureOutput

- (NSArray *)connections { QTKitPlaceholder("-[QTCaptureOutput connections]"); }

@end
