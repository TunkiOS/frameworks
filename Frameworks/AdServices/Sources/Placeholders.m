// Placeholder bodies for what AdServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AdServices/AdServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AdServices: %s is not implemented\n", name);
    abort();
}


@implementation AAAttribution
+ (nullable NSString *)attributionTokenWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end
