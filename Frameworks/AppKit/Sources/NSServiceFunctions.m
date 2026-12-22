#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The services functions. No application here registers or offers a service,
// so there is no list to refresh and no service to perform; every service
// shows in the menu, and providers registered by name are only kept.

void NSUpdateDynamicServices(void) {}

BOOL NSPerformService(NSString *itemName, NSPasteboard *pboard) {
    return NO;
}

BOOL NSShowsServicesMenuItem(NSString *itemName) {
    return YES;
}

NSInteger NSSetShowsServicesMenuItem(NSString *itemName, BOOL enabled) {
    return 0;
}

/// The providers registered by name.
static NSMutableDictionary<NSString *, id> *ServiceProviders(void) {
    static NSMutableDictionary *providers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ providers = [NSMutableDictionary dictionary]; });
    return providers;
}

// QUIRK: registering a provider by name does not make it the application's
// services provider (macOS 27.0.1, servicesProvider read back after
// NSRegisterServicesProvider). Pinned by DeprecatedServicesTests.
void NSRegisterServicesProvider(id provider, NSServiceProviderName name) {
    @synchronized (ServiceProviders()) {
        if (provider != nil) ServiceProviders()[name] = provider;
        else [ServiceProviders() removeObjectForKey:name];
    }
}

void NSUnregisterServicesProvider(NSServiceProviderName name) {
    @synchronized (ServiceProviders()) {
        [ServiceProviders() removeObjectForKey:name];
    }
}
#endif
