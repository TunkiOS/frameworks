#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@class INShortcut;
@class INVoiceShortcut;
@protocol INUIAddVoiceShortcutViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0))
@interface INUIAddVoiceShortcutViewController : NSViewController
@property (nonatomic, weak, nullable) id<INUIAddVoiceShortcutViewControllerDelegate> delegate;
- (nonnull instancetype)initWithShortcut:(nonnull INShortcut *)shortcut;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0))
@protocol INUIAddVoiceShortcutViewControllerDelegate <NSObject>
- (void)addVoiceShortcutViewController:(nonnull INUIAddVoiceShortcutViewController *)controller didFinishWithVoiceShortcut:(nullable INVoiceShortcut *)voiceShortcut error:(nullable NSError *)error;
- (void)addVoiceShortcutViewControllerDidCancel:(nonnull INUIAddVoiceShortcutViewController *)controller;
@end

#ifdef __cplusplus
}
#endif
