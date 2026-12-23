// Image units: bundles whose classes add filters.
#import "Internal.h"
#import <CoreImage/CIPlugInInterface.h>

@implementation CIPlugIn

/// Loads a bundle's code and tells its principal class, once.
static void Load(NSURL *url) {
    static NSMutableSet *loaded;
    NSBundle *bundle = url ? [NSBundle bundleWithURL:url] : nil;
    @synchronized (CIPlugIn.class) {
        if (!loaded) loaded = [NSMutableSet set];
        if (!bundle || [loaded containsObject:bundle.bundlePath]) return;
        [loaded addObject:bundle.bundlePath];
    }
    id unit = [bundle.principalClass new];
    if ([unit respondsToSelector:@selector(load:)]) [(id<CIPlugInRegistration>)unit load:NULL];
}

+ (void)loadAllPlugIns {
    for (NSURL *library in [NSFileManager.defaultManager URLsForDirectory:NSLibraryDirectory inDomains:NSUserDomainMask | NSLocalDomainMask]) {
        NSURL *folder = [library URLByAppendingPathComponent:@"Graphics/Image Units"];
        for (NSURL *url in [NSFileManager.defaultManager contentsOfDirectoryAtURL:folder includingPropertiesForKeys:nil options:0 error:NULL])
            if ([url.pathExtension isEqual:@"plugin"]) Load(url);
    }
}

// A unit without code has only kernels to compile, which can't be done here.
+ (void)loadNonExecutablePlugIns {}
+ (void)loadNonExecutablePlugIn:(NSURL *)url {}
+ (void)loadPlugIn:(NSURL *)url allowNonExecutable:(BOOL)allowNonExecutable { Load(url); }
+ (void)loadPlugIn:(NSURL *)url allowExecutableCode:(BOOL)allowExecutableCode { if (allowExecutableCode) Load(url); }

@end
