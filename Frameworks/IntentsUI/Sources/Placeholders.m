// Placeholder bodies for what IntentsUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <IntentsUI/IntentsUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Intents\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "IntentsUI: %s is not implemented\n", name);
    abort();
}


@implementation INUIAddVoiceShortcutButton
- (nonnull instancetype)initWithStyle:(INUIAddVoiceShortcutButtonStyle)style { Stop(__func__); }
- (INUIAddVoiceShortcutButtonStyle)style { Stop(__func__); }
- (void)setStyle:(INUIAddVoiceShortcutButtonStyle)value { Stop(__func__); }
- (id<INUIAddVoiceShortcutButtonDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<INUIAddVoiceShortcutButtonDelegate>)value { Stop(__func__); }
- (INShortcut *)shortcut { Stop(__func__); }
- (void)setShortcut:(INShortcut *)value { Stop(__func__); }
- (CGFloat)cornerRadius { Stop(__func__); }
- (void)setCornerRadius:(CGFloat)value { Stop(__func__); }
@end

@implementation INUIAddVoiceShortcutViewController
- (id<INUIAddVoiceShortcutViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<INUIAddVoiceShortcutViewControllerDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithShortcut:(nonnull INShortcut *)shortcut { Stop(__func__); }
@end

@implementation INUIEditVoiceShortcutViewController
- (id<INUIEditVoiceShortcutViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<INUIEditVoiceShortcutViewControllerDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithVoiceShortcut:(nonnull INVoiceShortcut *)voiceShortcut { Stop(__func__); }
@end

@implementation INImage (IntentsUIPlaceholders)
+ (nonnull instancetype)imageWithNSImage:(nonnull NSImage *)image { Stop(__func__); }
@end
