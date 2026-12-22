// Placeholder bodies for what SecurityUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SecurityUI/SecurityUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SecurityUI: %s is not implemented\n", name);
    abort();
}


@implementation SFCertificatePresentation
- (nonnull instancetype)initWithTrust:(nonnull SecTrustRef)trust { Stop(__func__); }
- (void)presentSheetInWindow:(nonnull NSWindow *)window dismissHandler:(nullable void (^)(void))dismissHandler { Stop(__func__); }
- (void)dismissSheet { Stop(__func__); }
- (SecTrustRef)trust { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)message { Stop(__func__); }
- (void)setMessage:(NSString *)value { Stop(__func__); }
- (NSURL *)helpURL { Stop(__func__); }
- (void)setHelpURL:(NSURL *)value { Stop(__func__); }
@end
