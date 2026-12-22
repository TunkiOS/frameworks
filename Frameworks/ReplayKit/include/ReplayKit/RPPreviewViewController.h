#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>

@protocol RPPreviewViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 27.0))
@interface RPPreviewViewController : NSViewController
@property (nonatomic, weak, nullable) id<RPPreviewViewControllerDelegate> previewControllerDelegate;
@end

API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(11.0, 27.0), tvos(10.0, 27.0))
@protocol RPPreviewViewControllerDelegate <NSObject>
@optional
- (void)previewControllerDidFinish:(nonnull RPPreviewViewController *)previewController;
- (void)previewController:(nonnull RPPreviewViewController *)previewController didFinishWithActivityTypes:(nonnull NSSet<NSString *> *)activityTypes API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
