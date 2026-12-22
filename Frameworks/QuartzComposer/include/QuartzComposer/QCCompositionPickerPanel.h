#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <AppKit/AppKit.h>
#import <QuartzComposer/QCCompositionPickerView.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCCompositionPickerPanelDidSelectCompositionNotification API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCCompositionPickerPanel : NSPanel {
@private
    void *_private;
}
+ (QCCompositionPickerPanel *)sharedCompositionPickerPanel;
- (QCCompositionPickerView *)compositionPickerView;
@end

#ifdef __cplusplus
}
#endif
