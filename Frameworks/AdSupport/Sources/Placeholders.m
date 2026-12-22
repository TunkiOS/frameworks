// Placeholder bodies for what AdSupport declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AdSupport/AdSupport.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AdSupport: %s is not implemented\n", name);
    abort();
}


@implementation ASIdentifierManager
+ (nonnull ASIdentifierManager *)sharedManager { Stop(__func__); }
- (NSUUID *)advertisingIdentifier { Stop(__func__); }
- (BOOL)isAdvertisingTrackingEnabled { Stop(__func__); }
@end
