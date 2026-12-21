#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Members of the responder that Swift does not import, or that come from protocols the
// responder adopts without declaring the methods.

@implementation NSResponder (NSResponderDeprecated)

- (BOOL)performMnemonic:(NSString *)string { return NO; }

// QUIRK: the style is always NSNoInterfaceStyle and setting another is ignored (observed on
// macOS 27.0.1); pinned by ApplicationPlaceholderTests.
- (NSInterfaceStyle)interfaceStyle { return 0; }

- (void)setInterfaceStyle:(NSInterfaceStyle)interfaceStyle {}

@end

@implementation NSResponder (NSStandardKeyBindingMethods)

// Text the responder does not take goes up the chain.
- (void)insertText:(id)insertString {
    [self.nextResponder insertText:insertString];
}

// A command goes to the first responder up the chain, starting here, that answers it.
- (void)doCommandBySelector:(SEL)selector {
    [self tryToPerform:selector with:nil];
}

@end

@implementation NSResponder (NSUserActivityRestoring)

// QUIRK: a plain responder takes nothing from the activity and does not pass it on (observed on
// macOS 27.0.1); pinned by ApplicationPlaceholderTests.
- (void)restoreUserActivityState:(NSUserActivity *)userActivity {}

@end
#endif
