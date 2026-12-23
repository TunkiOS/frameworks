#import <LaunchServices/LaunchServices.h>
#import <LaunchServices/LSApplicationWorkspace.h>
#include <dlfcn.h>
#include <stdlib.h>
#include "TKP.h"
#include "TKPDesktop.h"

__asm__(".linker_option \"-framework\", \"Foundation\"");

static void IgnoreEvent(void *context, const TKPEvent *event) {}

/// The desktop of the platform library, which is the one that TKP_PLATFORM_LIBRARY names, or the default one. It is used on the main thread.
static const TKPDesktopInterface *Desktop(void) {
    static const TKPDesktopInterface *desktop;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void *library = dlopen(getenv("TKP_PLATFORM_LIBRARY") ?: "libTunkiPlatform.dylib", RTLD_NOW | RTLD_LOCAL);
        TKPGetInterfaceFunction get = library ? (TKPGetInterfaceFunction)dlsym(library, "TKPGetInterface") : NULL;
        const TKPInterface *platform = get ? get(kTKPVersion) : NULL;
        static const TKPHost host = {.size = sizeof host, .deliverEvent = IgnoreEvent};
        if (platform && platform->initialize(&host) == kTKPStatusSuccess && platform->extension) desktop = platform->extension(kTKPDesktopExtension, kTKPDesktopVersion);
    });
    return desktop;
}

@implementation _LSOpenConfiguration

- (instancetype)init {
    if ((self = [super init])) _allowURLOverrides = YES;
    return self;
}
/// QUIRK: a copy is without the click, the token and the endpoint. Observed for the first two on macOS 27.0; the test pins it.
- (id)copyWithZone:(NSZone *)zone {
    _LSOpenConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy->_frontBoardOptions = [_frontBoardOptions copy];
    copy->_referrerURL = [_referrerURL copy];
    copy->_sensitive = _sensitive;
    copy->_allowURLOverrides = _allowURLOverrides;
    copy->_ignoreOpenStrategy = _ignoreOpenStrategy;
    copy->_ignoreAppLinkEnabledProperty = _ignoreAppLinkEnabledProperty;
    copy->_includeAppLinksForCallingApplication = _includeAppLinksForCallingApplication;
    copy->_shouldSetHandlerOnDocumentOpen = _shouldSetHandlerOnDocumentOpen;
    copy->_useOneTapOpenBehavior = _useOneTapOpenBehavior;
    return copy;
}

@end

@implementation LSApplicationWorkspace

+ (LSApplicationWorkspace *)defaultWorkspace {
    static LSApplicationWorkspace *workspace;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ workspace = [LSApplicationWorkspace new]; });
    return workspace;
}

- (BOOL)applicationIsInstalled:(NSString *)identifier { return identifier && [NSBundle.mainBundle.bundleIdentifier isEqual:identifier]; }

- (void)openURL:(NSURL *)url configuration:(_LSOpenConfiguration *)configuration completionHandler:(void (^)(NSDictionary *, NSError *))completionHandler {
    NSString *address = url.absoluteString;
    dispatch_async(dispatch_get_main_queue(), ^{
        const TKPDesktopInterface *desktop = address.length ? Desktop() : NULL;
        BOOL isOpen = desktop && desktop->openURL && desktop->openURL(address.UTF8String) == kTKPStatusSuccess;
        if (!completionHandler) return;
        NSError *error = isOpen ? nil : [NSError errorWithDomain:NSOSStatusErrorDomain code:kLSApplicationNotFoundErr userInfo:nil];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ completionHandler(isOpen ? @{} : nil, error); });
    });
}

@end
