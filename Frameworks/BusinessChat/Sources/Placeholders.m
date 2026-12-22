// Placeholder bodies for what BusinessChat declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <BusinessChat/BusinessChat.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "BusinessChat: %s is not implemented\n", name);
    abort();
}


@implementation BCChatAction
+ (void)openTranscript:(nonnull NSString *)businessIdentifier intentParameters:(nonnull NSDictionary<BCParameterName,NSString *> *)intentParameters { Stop(__func__); }
@end

@implementation BCChatButton
- (nonnull instancetype)initWithStyle:(BCChatButtonStyle)style { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end
