#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@interface NSNib (AppKitOlderLoadingEntry)
- (BOOL)_appKitInstantiateWithExternalNameTable:(nullable NSDictionary *)externalNameTable;
@end

@implementation NSNib (NSDeprecatedURLLoading)

// QUIRK: reading a nib from a URL raises NSInternalInconsistencyException
// with the reason "Deprecated in 10.8." whatever the URL (macOS 27.0.1, a
// missing file). Pinned by DeprecatedServicesTests.
- (null_unspecified id)initWithContentsOfURL:(null_unspecified NSURL *)nibFileURL {
    [NSException raise:NSInternalInconsistencyException format:@"Deprecated in 10.8."];
    return nil;
}

// The table's NSNibOwner is File's Owner, its other entries are outside
// objects by name, and the top-level objects go into its
// NSNibTopLevelObjects array when it has one (macOS 27.0.1, a system nib).
// Pinned by DeprecatedServicesTests.
- (BOOL)instantiateNibWithExternalNameTable:(null_unspecified NSDictionary *)externalNameTable {
    return [self _appKitInstantiateWithExternalNameTable:externalNameTable];
}

@end

#pragma clang diagnostic pop
#endif
