#import <OSLog/OSLog.h>

// What Swift can't implement: factory methods, which it takes for initializers, and a method that is
// unavailable in it.

extern OSLogStore *OSLogMakeStore(NSInteger scope, NSError **error) __attribute__((visibility("hidden")));

/// Says why a log archive can't be opened: 1 when the file isn't there. Archives aren't read here, so for one
/// that is there, that is not supported.
static NSError *ArchiveError(NSURL *url) {
    if ([url checkResourceIsReachableAndReturnError:NULL]) {
        return [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil];
    }
    return [NSError errorWithDomain:@"OSLogErrorDomain" code:1
                           userInfo:@{NSLocalizedDescriptionKey : @"There is no log archive at the URL"}];
}

@implementation OSLogStore (Stores)

+ (instancetype)localStoreAndReturnError:(NSError **)error { return OSLogMakeStore(OSLogStoreSystem, error); }

+ (instancetype)storeWithScope:(OSLogStoreScope)scope error:(NSError **)error { return OSLogMakeStore(scope, error); }

+ (instancetype)storeWithURL:(NSURL *)url error:(NSError **)error {
    if (error) *error = ArchiveError(url);
    return nil;
}

- (OSLogEnumerator *)entriesEnumeratorAndReturnError:(NSError **)error {
    return [self entriesEnumeratorWithOptions:0 position:nil predicate:nil error:error];
}

@end
