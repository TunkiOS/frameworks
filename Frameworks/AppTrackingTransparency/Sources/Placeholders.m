// Placeholder bodies for what AppTrackingTransparency declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AppTrackingTransparency/AppTrackingTransparency.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AppTrackingTransparency: %s is not implemented\n", name);
    abort();
}


@implementation ATTrackingManager
+ (ATTrackingManagerAuthorizationStatus)trackingAuthorizationStatus { Stop(__func__); }
+ (void)requestTrackingAuthorizationWithCompletionHandler:(nonnull void (^)(ATTrackingManagerAuthorizationStatus))completion { Stop(__func__); }
@end
