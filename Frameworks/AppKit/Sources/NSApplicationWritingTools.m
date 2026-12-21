#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@interface NSApplication (NSApplicationWritingTools)
@end

@implementation NSApplication (NSApplicationWritingTools)

// QUIRK: the application answers showWritingTools: though a plain responder does not, and with no key window the
// message does nothing; observed with instancesRespondToSelector: and by sending it from a command-line program on
// macOS 27.0.1, pinned by runApplicationPlaceholderTests in Tests/ApplicationPlaceholderTests.swift.
// The message goes to the first responder of the key window, or the first responder after it that shows the tools.
- (void)showWritingTools:(id)sender {
    for (NSResponder *responder = self.keyWindow.firstResponder; responder != nil; responder = responder.nextResponder) {
        if (responder != self && [responder respondsToSelector:_cmd]) {
            [responder showWritingTools:sender];
            return;
        }
    }
}

@end
#endif
