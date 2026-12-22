// Placeholder bodies for what ExecutionPolicy declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ExecutionPolicy/ExecutionPolicy.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ExecutionPolicy: %s is not implemented\n", name);
    abort();
}


@implementation EPDeveloperTool
- (nonnull instancetype)init { Stop(__func__); }
- (EPDeveloperToolStatus)authorizationStatus { Stop(__func__); }
- (void)requestDeveloperToolAccessWithCompletionHandler:(nonnull void (^)(BOOL))handler { Stop(__func__); }
@end

@implementation EPExecutionPolicy
- (nonnull instancetype)init { Stop(__func__); }
- (BOOL)addPolicyExceptionForURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end
