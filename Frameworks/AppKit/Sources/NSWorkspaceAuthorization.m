#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSFileManager (NSWorkspaceAuthorization)

// A file manager of its own; with no administrator here, it acts with
// the rights the process already has.
+ (instancetype)fileManagerWithAuthorization:(NSWorkspaceAuthorization *)authorization {
    return [[self alloc] init];
}

@end
#endif
