// Placeholder bodies for what StateReporting declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <StateReporting/StateReporting.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "StateReporting: %s is not implemented\n", name);
    abort();
}


@implementation SRStateReporter
- (NSString *)domain { Stop(__func__); }
- (void)reportTransitionToStateLabel:(nullable NSString *)stateLabel stableMetadata:(nullable NSDictionary<NSString *,NSObject *> *)stableMetadata volatileMetadata:(nullable NSDictionary<NSString *,NSObject *> *)volatileMetadata { Stop(__func__); }
- (void)reportVolatileMetadataUpdate:(nullable NSDictionary<NSString *,NSObject *> *)updatedMetadata { Stop(__func__); }
+ (nonnull instancetype)reporterForDomain:(nonnull NSString *)domain { Stop(__func__); }
@end
