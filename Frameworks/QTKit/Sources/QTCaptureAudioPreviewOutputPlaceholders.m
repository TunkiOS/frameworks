// The members of QTCaptureAudioPreviewOutput.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureAudioPreviewOutput

- (NSString *)outputDeviceUniqueID { QTKitPlaceholder("-[QTCaptureAudioPreviewOutput outputDeviceUniqueID]"); }
- (void)setOutputDeviceUniqueID:(NSString *)uniqueID { QTKitPlaceholder("-[QTCaptureAudioPreviewOutput setOutputDeviceUniqueID:]"); }
- (float)volume { QTKitPlaceholder("-[QTCaptureAudioPreviewOutput volume]"); }
- (void)setVolume:(float)volume { QTKitPlaceholder("-[QTCaptureAudioPreviewOutput setVolume:]"); }

@end
