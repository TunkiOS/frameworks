// Placeholder bodies for what SystemExtensions declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SystemExtensions/SystemExtensions.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SystemExtensions: %s is not implemented\n", name);
    abort();
}


@implementation OSSystemExtensionInfo
- (NSString *)bundleIdentifier { Stop(__func__); }
- (NSString *)bundleVersion { Stop(__func__); }
- (NSString *)bundleShortVersion { Stop(__func__); }
@end

@implementation OSSystemExtensionManager
+ (OSSystemExtensionManager *)sharedManager { Stop(__func__); }
- (void)submitRequest:(nonnull OSSystemExtensionRequest *)request { Stop(__func__); }
@end

@implementation OSSystemExtensionProperties
- (NSURL *)URL { Stop(__func__); }
- (NSString *)bundleIdentifier { Stop(__func__); }
- (NSString *)bundleVersion { Stop(__func__); }
- (NSString *)bundleShortVersion { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (BOOL)isAwaitingUserApproval { Stop(__func__); }
- (BOOL)isUninstalling { Stop(__func__); }
@end

@implementation OSSystemExtensionRequest
+ (nonnull instancetype)activationRequestForExtension:(nonnull NSString *)identifier queue:(nonnull dispatch_queue_t)queue { Stop(__func__); }
+ (nonnull instancetype)deactivationRequestForExtension:(nonnull NSString *)identifier queue:(nonnull dispatch_queue_t)queue { Stop(__func__); }
+ (nonnull instancetype)propertiesRequestForExtension:(nonnull NSString *)identifier queue:(nonnull dispatch_queue_t)queue { Stop(__func__); }
- (id<OSSystemExtensionRequestDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<OSSystemExtensionRequestDelegate>)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
@end

@implementation OSSystemExtensionsWorkspace
+ (OSSystemExtensionsWorkspace *)sharedWorkspace { Stop(__func__); }
- (BOOL)addObserver:(nonnull id<OSSystemExtensionsWorkspaceObserver>)observer error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)removeObserver:(nonnull id<OSSystemExtensionsWorkspaceObserver>)observer { Stop(__func__); }
@end
