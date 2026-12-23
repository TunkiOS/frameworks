#import "Internal.h"

@implementation WKContentRuleList
- (instancetype)initWithIdentifier:(NSString *)identifier {
    if ((self = [super init])) _identifier = [identifier copy];
    return self;
}
@end

/// Keeps each list as a file with its text. An engine would read them there.
@implementation WKContentRuleListStore {
    NSURL *_folder;
}

+ (instancetype)defaultStore {
    static WKContentRuleListStore *store;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ store = [WKContentRuleListStore storeWithURL:[WKDataFolder() URLByAppendingPathComponent:@"ContentRuleLists"]]; });
    return store;
}
+ (instancetype)storeWithURL:(NSURL *)url {
    WKContentRuleListStore *store = [self alloc];
    store->_folder = [url copy];
    return store;
}

static NSString *const Prefix = @"Rules-", *const Suffix = @".json";

- (NSURL *)fileOfList:(NSString *)identifier {
    NSString *name = [identifier stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.alphanumericCharacterSet];
    return [_folder URLByAppendingPathComponent:[NSString stringWithFormat:@"%@%@%@", Prefix, name, Suffix]];
}
/// QUIRK: what went wrong is in the help anchor. Observed on macOS 27.0; `testRules` pins it.
static NSError *Failure(WKErrorCode code, NSString *reason) { return [NSError errorWithDomain:WKErrorDomain code:code userInfo:@{NSHelpAnchorErrorKey: reason}]; }

- (void)compileContentRuleListForIdentifier:(NSString *)identifier encodedContentRuleList:(NSString *)text
                          completionHandler:(void (^)(WKContentRuleList *, NSError *))completionHandler {
    NSString *mistake = WKMistakeInRules(text);
    if (!mistake) {
        [NSFileManager.defaultManager createDirectoryAtURL:_folder withIntermediateDirectories:YES attributes:nil error:NULL];
        if (![text writeToURL:[self fileOfList:identifier] atomically:YES encoding:NSUTF8StringEncoding error:NULL]) mistake = @"The list can't be saved.";
    }
    WKLater(^{
        if (mistake) completionHandler(nil, Failure(WKErrorContentRuleListStoreCompileFailed, [@"Rule list compilation failed: " stringByAppendingString:mistake]));
        else completionHandler([[WKContentRuleList alloc] initWithIdentifier:identifier], nil);
    });
}
- (void)lookUpContentRuleListForIdentifier:(NSString *)identifier completionHandler:(void (^)(WKContentRuleList *, NSError *))completionHandler {
    BOOL isThere = [[self fileOfList:identifier] checkResourceIsReachableAndReturnError:NULL];
    WKLater(^{
        if (isThere) completionHandler([[WKContentRuleList alloc] initWithIdentifier:identifier], nil);
        else completionHandler(nil, Failure(WKErrorContentRuleListStoreLookUpFailed, @"Rule list lookup failed: Unspecified error during lookup."));
    });
}
- (void)removeContentRuleListForIdentifier:(NSString *)identifier completionHandler:(void (^)(NSError *))completionHandler {
    BOOL isRemoved = [NSFileManager.defaultManager removeItemAtURL:[self fileOfList:identifier] error:NULL];
    WKLater(^{ completionHandler(isRemoved ? nil : Failure(WKErrorContentRuleListStoreRemoveFailed, @"Rule list removal failed: Unspecified error during remove.")); });
}
- (void)getAvailableContentRuleListIdentifiers:(void (^)(NSArray<NSString *> *))completionHandler {
    NSMutableArray *identifiers = [NSMutableArray new];
    for (NSString *file in [NSFileManager.defaultManager contentsOfDirectoryAtPath:_folder.path error:NULL]) {
        if (![file hasPrefix:Prefix] || ![file hasSuffix:Suffix]) continue;
        NSString *name = [[file substringToIndex:file.length - Suffix.length] substringFromIndex:Prefix.length].stringByRemovingPercentEncoding;
        if (name) [identifiers addObject:name];
    }
    WKLater(^{ completionHandler(identifiers); });
}

@end
