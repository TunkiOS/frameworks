// Placeholder bodies for what ServiceManagement declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ServiceManagement/ServiceManagement.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ServiceManagement: %s is not implemented\n", name);
    abort();
}

CFArrayRef SMCopyAllJobDictionaries(CFStringRef domain) { Stop(__func__); }
Boolean SMJobBless(CFStringRef domain, CFStringRef executableLabel, AuthorizationRef auth, CFErrorRef *outError) { Stop(__func__); }
CFDictionaryRef SMJobCopyDictionary(CFStringRef domain, CFStringRef jobLabel) { Stop(__func__); }
Boolean SMJobRemove(CFStringRef domain, CFStringRef jobLabel, AuthorizationRef auth, Boolean wait, CFErrorRef *outError) { Stop(__func__); }
Boolean SMJobSubmit(CFStringRef domain, CFDictionaryRef job, AuthorizationRef auth, CFErrorRef *outError) { Stop(__func__); }
Boolean SMLoginItemSetEnabled(CFStringRef identifier, Boolean enabled) { Stop(__func__); }

@implementation SMAppService
+ (nonnull instancetype)loginItemServiceWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (SMAppService *)mainAppService { Stop(__func__); }
+ (nonnull instancetype)agentServiceWithPlistName:(nonnull NSString *)plistName { Stop(__func__); }
+ (nonnull instancetype)daemonServiceWithPlistName:(nonnull NSString *)plistName { Stop(__func__); }
- (BOOL)registerAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)unregisterAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)unregisterWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))handler { Stop(__func__); }
- (SMAppServiceStatus)status { Stop(__func__); }
+ (SMAppServiceStatus)statusForLegacyURL:(nonnull NSURL *)url { Stop(__func__); }
+ (void)openSystemSettingsLoginItems { Stop(__func__); }
@end
