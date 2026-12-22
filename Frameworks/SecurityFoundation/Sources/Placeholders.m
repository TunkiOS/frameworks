// Placeholder bodies for what SecurityFoundation declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SecurityFoundation/SecurityFoundation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SecurityFoundation: %s is not implemented\n", name);
    abort();
}


@implementation SFAuthorization
+ (id)authorization { Stop(__func__); }
- (AuthorizationRef)authorizationRef { Stop(__func__); }
+ (id)authorizationWithFlags:(AuthorizationFlags)flags rights:(const AuthorizationRights *)rights environment:(const AuthorizationEnvironment *)environment { Stop(__func__); }
- (id)initWithFlags:(AuthorizationFlags)flags rights:(const AuthorizationRights *)rights environment:(const AuthorizationEnvironment *)environment { Stop(__func__); }
- (id)init { Stop(__func__); }
- (void)invalidateCredentials { Stop(__func__); }
- (BOOL)obtainWithRight:(AuthorizationString)rightName flags:(AuthorizationFlags)flags error:(NSError * *)error { Stop(__func__); }
- (BOOL)obtainWithRights:(const AuthorizationRights *)rights flags:(AuthorizationFlags)flags environment:(const AuthorizationEnvironment *)environment authorizedRights:(AuthorizationRights **)authorizedRights error:(NSError * *)error { Stop(__func__); }
- (OSStatus)permitWithRights:(const AuthorizationRights *)rights flags:(AuthorizationFlags)flags environment:(const AuthorizationEnvironment *)environment authorizedRights:(AuthorizationRights *)authorizedRights { Stop(__func__); }
- (OSStatus)permitWithRight:(AuthorizationString)rightName flags:(AuthorizationFlags)flags { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
