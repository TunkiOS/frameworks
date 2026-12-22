#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@class INVoiceShortcut;
@protocol INUIEditVoiceShortcutViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0))
@interface INUIEditVoiceShortcutViewController : NSViewController
@property (nonatomic, weak, nullable) id<INUIEditVoiceShortcutViewControllerDelegate> delegate;
- (nonnull instancetype)initWithVoiceShortcut:(nonnull INVoiceShortcut *)voiceShortcut;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0))
@protocol INUIEditVoiceShortcutViewControllerDelegate <NSObject>
- (void)editVoiceShortcutViewController:(nonnull INUIEditVoiceShortcutViewController *)controller didUpdateVoiceShortcut:(nullable INVoiceShortcut *)voiceShortcut error:(nullable NSError *)error;
- (void)editVoiceShortcutViewController:(nonnull INUIEditVoiceShortcutViewController *)controller didDeleteVoiceShortcutWithIdentifier:(nonnull NSUUID *)deletedVoiceShortcutIdentifier;
- (void)editVoiceShortcutViewControllerDidCancel:(nonnull INUIEditVoiceShortcutViewController *)controller;
@end

#ifdef __cplusplus
}
#endif
