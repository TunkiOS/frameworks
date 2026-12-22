// Placeholder bodies for what LocalAuthenticationEmbeddedUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <LocalAuthenticationEmbeddedUI/LocalAuthenticationEmbeddedUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"LocalAuthentication\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "LocalAuthenticationEmbeddedUI: %s is not implemented\n", name);
    abort();
}


@implementation LAAuthenticationView
- (nonnull instancetype)initWithContext:(nonnull LAContext *)context { Stop(__func__); }
- (nonnull instancetype)initWithContext:(nonnull LAContext *)context controlSize:(NSControlSize)controlSize { Stop(__func__); }
- (LAContext *)context { Stop(__func__); }
- (NSControlSize)controlSize { Stop(__func__); }
@end

@implementation LARight (LocalAuthenticationEmbeddedUIPlaceholders)
- (void)authorizeWithLocalizedReason:(nonnull NSString *)localizedReason inPresentationContext:(nonnull LAPresentationContext)presentationContext completion:(nonnull void (^)(NSError * _Nullable))handler { Stop(__func__); }
@end
