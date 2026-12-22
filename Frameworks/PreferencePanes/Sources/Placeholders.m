// Placeholder bodies for what PreferencePanes declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PreferencePanes/PreferencePanes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PreferencePanes: %s is not implemented\n", name);
    abort();
}


@implementation NSPreferencePane
- (nonnull instancetype)initWithBundle:(nonnull NSBundle *)bundle { Stop(__func__); }
- (NSBundle *)bundle { Stop(__func__); }
- (nonnull NSView *)loadMainView { Stop(__func__); }
- (void)mainViewDidLoad { Stop(__func__); }
- (NSString *)mainNibName { Stop(__func__); }
- (void)assignMainView { Stop(__func__); }
- (void)willSelect { Stop(__func__); }
- (void)didSelect { Stop(__func__); }
- (NSPreferencePaneUnselectReply)shouldUnselect { Stop(__func__); }
- (void)replyToShouldUnselect:(BOOL)shouldUnselect { Stop(__func__); }
- (void)willUnselect { Stop(__func__); }
- (void)didUnselect { Stop(__func__); }
- (NSView *)mainView { Stop(__func__); }
- (void)setMainView:(NSView *)value { Stop(__func__); }
- (NSView *)initialKeyView { Stop(__func__); }
- (void)setInitialKeyView:(NSView *)value { Stop(__func__); }
- (NSView *)firstKeyView { Stop(__func__); }
- (void)setFirstKeyView:(NSView *)value { Stop(__func__); }
- (NSView *)lastKeyView { Stop(__func__); }
- (void)setLastKeyView:(NSView *)value { Stop(__func__); }
- (BOOL)autoSaveTextFields { Stop(__func__); }
- (BOOL)isSelected { Stop(__func__); }
- (void)updateHelpMenuWithArray:(nullable NSArray<NSDictionary<NSString *,NSString *> *> *)inArrayOfMenuItems { Stop(__func__); }
@end
