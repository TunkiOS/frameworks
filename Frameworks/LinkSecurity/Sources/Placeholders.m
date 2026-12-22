// Placeholder bodies for what LinkSecurity declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <LinkSecurity/LinkSecurity.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "LinkSecurity: %s is not implemented\n", name);
    abort();
}


@implementation LSLinkSecurityManager
+ (LSLinkSecurityManager *)sharedManager { Stop(__func__); }
- (BOOL)hasFlaggedURLs { Stop(__func__); }
- (void)addFlaggedURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)addFlaggedURLs:(nonnull NSArray<NSURL *> *)urls { Stop(__func__); }
- (void)checkIsFlaggedURL:(nonnull NSURL *)url completion:(nonnull void (^)(BOOL))completion { Stop(__func__); }
@end
