#import "Internal.h"

/// Keeps cookies in the order in which they were set. For the main thread.
@implementation WKHTTPCookieStore {
    NSURL *_file;
    NSMutableArray<NSHTTPCookie *> *_cookies;
    /// When each of them was set.
    NSMutableArray<NSDate *> *_dates;
    NSHashTable<id<WKHTTPCookieStoreObserver>> *_observers;
    WKCookiePolicy _policy;
}

- (instancetype)init { return [self initWithFile:nil]; }
- (instancetype)initWithFile:(NSURL *)file {
    if ((self = [super init])) {
        _file = file;
        _cookies = [NSMutableArray new];
        _dates = [NSMutableArray new];
        _observers = [NSHashTable weakObjectsHashTable];
        NSData *data = file ? [NSData dataWithContentsOfURL:file] : nil;
        NSArray *saved = data ? [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL] : nil;
        for (NSDictionary *item in [saved isKindOfClass:NSArray.class] ? saved : @[]) {
            NSHTTPCookie *cookie = [item isKindOfClass:NSDictionary.class] ? [NSHTTPCookie cookieWithProperties:item[@"cookie"]] : nil;
            if (cookie) [self put:cookie date:item[@"date"]];
        }
    }
    return self;
}
/// Those without a date to expire are gone when the program is.
- (void)save {
    if (!_file) return;
    NSMutableArray *saved = [NSMutableArray new];
    [_cookies enumerateObjectsUsingBlock:^(NSHTTPCookie *cookie, NSUInteger index, BOOL *stop) {
        if (!cookie.sessionOnly) [saved addObject:@{@"cookie": cookie.properties, @"date": self->_dates[index]}];
    }];
    [NSFileManager.defaultManager createDirectoryAtURL:_file.URLByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:NULL];
    [[NSPropertyListSerialization dataWithPropertyList:saved format:NSPropertyListBinaryFormat_v1_0 options:0 error:NULL] writeToURL:_file atomically:YES];
}

static BOOL IsExpired(NSHTTPCookie *cookie) { return cookie.expiresDate && cookie.expiresDate.timeIntervalSinceNow <= 0; }

/// Takes away the one that a cookie would replace, whatever its value.
- (void)take:(NSHTTPCookie *)cookie {
    NSUInteger index = [_cookies indexOfObjectPassingTest:^BOOL(NSHTTPCookie *other, NSUInteger index, BOOL *stop) {
        return [other.name isEqual:cookie.name] && [other.path isEqual:cookie.path] && [other.domain caseInsensitiveCompare:cookie.domain] == NSOrderedSame;
    }];
    if (index == NSNotFound) return;
    [_cookies removeObjectAtIndex:index];
    [_dates removeObjectAtIndex:index];
}
- (void)put:(NSHTTPCookie *)cookie date:(NSDate *)date {
    [self take:cookie];
    if (IsExpired(cookie)) return;
    [_cookies addObject:cookie];
    [_dates addObject:date];
}
- (NSArray<NSHTTPCookie *> *)cookies {
    return [_cookies filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(NSHTTPCookie *cookie, NSDictionary *bindings) { return !IsExpired(cookie); }]];
}
- (void)tellObservers {
    for (id<WKHTTPCookieStoreObserver> observer in _observers.allObjects) {
        if ([observer respondsToSelector:@selector(cookiesDidChangeInCookieStore:)]) [observer cookiesDidChangeInCookieStore:self];
    }
}
- (void)removeCookiesPassing:(BOOL (^)(NSHTTPCookie *, NSDate *))test {
    NSIndexSet *found = [_cookies indexesOfObjectsPassingTest:^BOOL(NSHTTPCookie *cookie, NSUInteger index, BOOL *stop) { return test(cookie, self->_dates[index]); }];
    if (!found.count) return;
    [_cookies removeObjectsAtIndexes:found];
    [_dates removeObjectsAtIndexes:found];
    [self save];
    [self tellObservers];
}

- (void)getAllCookies:(void (^)(NSArray<NSHTTPCookie *> *))completionHandler {
    WKLater(^{ completionHandler(self.cookies); });
}
- (void)getCookiesForURL:(NSURL *)url completionHandler:(void (^)(NSArray<NSHTTPCookie *> *))completionHandler {
    WKLater(^{
        NSMutableArray *found = [NSMutableArray new];
        for (NSHTTPCookie *cookie in self.cookies) if (WKSendsCookie(cookie, url)) [found addObject:cookie];
        // The longest paths come first, by RFC 6265.
        [found sortWithOptions:NSSortStable usingComparator:^NSComparisonResult(NSHTTPCookie *a, NSHTTPCookie *b) { return [@(b.path.length) compare:@(a.path.length)]; }];
        completionHandler(found);
    });
}
- (void)setCookie:(NSHTTPCookie *)cookie completionHandler:(void (^)(void))completionHandler { [self setCookies:@[cookie] completionHandler:completionHandler]; }
/// QUIRK: observers hear of each cookie, after the completion handler. Observed on macOS 27.0; `testCookies` pins it.
- (void)setCookies:(NSArray<NSHTTPCookie *> *)cookies completionHandler:(void (^)(void))completionHandler {
    NSArray *added = [cookies copy];
    WKLater(^{
        for (NSHTTPCookie *cookie in added) [self put:cookie date:NSDate.date];
        [self save];
        if (completionHandler) completionHandler();
        for (NSUInteger count = 0; count < added.count; count++) [self tellObservers];
    });
}
- (void)deleteCookie:(NSHTTPCookie *)cookie completionHandler:(void (^)(void))completionHandler {
    WKLater(^{
        NSUInteger count = self->_cookies.count;
        [self take:cookie];
        BOOL isChanged = self->_cookies.count != count;
        if (isChanged) [self save];
        if (completionHandler) completionHandler();
        if (isChanged) [self tellObservers];
    });
}
- (void)addObserver:(id<WKHTTPCookieStoreObserver>)observer { [_observers addObject:observer]; }
- (void)removeObserver:(id<WKHTTPCookieStoreObserver>)observer { [_observers removeObject:observer]; }
- (void)setCookiePolicy:(WKCookiePolicy)policy completionHandler:(void (^)(void))completionHandler {
    WKLater(^{
        self->_policy = policy;
        if (completionHandler) completionHandler();
    });
}
- (void)getCookiePolicy:(void (^)(WKCookiePolicy))completionHandler {
    WKLater(^{ completionHandler(self->_policy); });
}

@end

@implementation WKWebsiteDataRecord
- (instancetype)initWithName:(NSString *)name {
    if ((self = [super init])) {
        _displayName = [name copy];
        _dataTypes = [NSSet setWithObject:WKWebsiteDataTypeCookies];
    }
    return self;
}
@end

/// Pages leave nothing here but cookies, without an engine.
@implementation WKWebsiteDataStore

- (instancetype)initWithIdentifier:(NSUUID *)identifier folder:(NSURL *)folder {
    if ((self = [super init])) {
        _identifier = identifier;
        _persistent = folder != nil;
        _httpCookieStore = [[WKHTTPCookieStore alloc] initWithFile:[folder URLByAppendingPathComponent:@"Cookies.plist"]];
    }
    return self;
}
+ (WKWebsiteDataStore *)defaultDataStore {
    static WKWebsiteDataStore *store;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ store = [[WKWebsiteDataStore alloc] initWithIdentifier:nil folder:[WKDataFolder() URLByAppendingPathComponent:@"WebsiteData"]]; });
    return store;
}
+ (WKWebsiteDataStore *)nonPersistentDataStore { return [[self alloc] initWithIdentifier:nil folder:nil]; }

static NSURL *FolderOfStores(void) { return [WKDataFolder() URLByAppendingPathComponent:@"WebsiteDataStore"]; }
/// The stores with identifiers that somebody has.
static NSMapTable<NSUUID *, WKWebsiteDataStore *> *Stores(void) {
    static NSMapTable *stores;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ stores = [NSMapTable strongToWeakObjectsMapTable]; });
    return stores;
}
+ (WKWebsiteDataStore *)dataStoreForIdentifier:(NSUUID *)identifier {
    if (!identifier) [NSException raise:NSInvalidArgumentException format:@"Identifier is nil"];
    WKWebsiteDataStore *store = [Stores() objectForKey:identifier];
    if (!store) {
        NSURL *folder = [FolderOfStores() URLByAppendingPathComponent:identifier.UUIDString];
        [NSFileManager.defaultManager createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:NULL];
        store = [[self alloc] initWithIdentifier:[identifier copy] folder:folder];
        [Stores() setObject:store forKey:store.identifier];
    }
    return store;
}
+ (void)removeDataStoreForIdentifier:(NSUUID *)identifier completionHandler:(void (^)(NSError *))completionHandler {
    if (!identifier) [NSException raise:NSInvalidArgumentException format:@"Identifier is nil"];
    WKLater(^{
        NSError *error = nil;
        NSURL *folder = [FolderOfStores() URLByAppendingPathComponent:identifier.UUIDString];
        if ([Stores() objectForKey:identifier]) error = WKMakeError(WKErrorUnknown, @"The data store is in use.");
        else if ([folder checkResourceIsReachableAndReturnError:NULL]) [NSFileManager.defaultManager removeItemAtURL:folder error:&error];
        completionHandler(error);
    });
}
+ (void)fetchAllDataStoreIdentifiers:(void (^)(NSArray<NSUUID *> *))completionHandler {
    NSMutableArray *identifiers = [NSMutableArray new];
    for (NSString *name in [NSFileManager.defaultManager contentsOfDirectoryAtPath:FolderOfStores().path error:NULL]) {
        NSUUID *identifier = [[NSUUID alloc] initWithUUIDString:name];
        if (identifier) [identifiers addObject:identifier];
    }
    WKLater(^{ completionHandler(identifiers); });
}

/// QUIRK: the type for offline applications isn't among them. Observed on macOS 27.0; `testData` pins it.
+ (NSSet<NSString *> *)allWebsiteDataTypes {
    return [NSSet setWithObjects:WKWebsiteDataTypeCookies, WKWebsiteDataTypeDiskCache, WKWebsiteDataTypeFetchCache, WKWebsiteDataTypeFileSystem, WKWebsiteDataTypeHashSalt,
            WKWebsiteDataTypeIndexedDBDatabases, WKWebsiteDataTypeLocalStorage, WKWebsiteDataTypeMediaKeys, WKWebsiteDataTypeMemoryCache, WKWebsiteDataTypeScreenTime,
            WKWebsiteDataTypeSearchFieldRecentSearches, WKWebsiteDataTypeServiceWorkerRegistrations, WKWebsiteDataTypeSessionStorage, WKWebsiteDataTypeWebSQLDatabases, nil];
}

- (void)fetchDataRecordsOfTypes:(NSSet<NSString *> *)types completionHandler:(void (^)(NSArray<WKWebsiteDataRecord *> *))completionHandler {
    WKLater(^{
        NSMutableOrderedSet<NSString *> *names = [NSMutableOrderedSet new];
        if ([types containsObject:WKWebsiteDataTypeCookies]) for (NSHTTPCookie *cookie in self.httpCookieStore.cookies) [names addObject:WKRegisteredName(cookie.domain)];
        NSMutableArray *records = [NSMutableArray new];
        for (NSString *name in names) [records addObject:[[WKWebsiteDataRecord alloc] initWithName:name]];
        completionHandler(records);
    });
}
- (void)removeDataOfTypes:(NSSet<NSString *> *)types forDataRecords:(NSArray<WKWebsiteDataRecord *> *)records completionHandler:(void (^)(void))completionHandler {
    NSSet *names = [NSSet setWithArray:[records valueForKey:@"displayName"]];
    WKLater(^{
        if ([types containsObject:WKWebsiteDataTypeCookies]) {
            [self.httpCookieStore removeCookiesPassing:^BOOL(NSHTTPCookie *cookie, NSDate *date) { return [names containsObject:WKRegisteredName(cookie.domain)]; }];
        }
        completionHandler();
    });
}
- (void)removeDataOfTypes:(NSSet<NSString *> *)types modifiedSince:(NSDate *)start completionHandler:(void (^)(void))completionHandler {
    WKLater(^{
        if ([types containsObject:WKWebsiteDataTypeCookies]) {
            [self.httpCookieStore removeCookiesPassing:^BOOL(NSHTTPCookie *cookie, NSDate *date) { return [date compare:start] != NSOrderedAscending; }];
        }
        completionHandler();
    });
}

/// The data is this framework's own: a property list with the cookies.
- (void)fetchDataOfTypes:(NSSet<NSString *> *)types completionHandler:(void (^)(NSData *, NSError *))completionHandler {
    WKLater(^{
        NSArray *cookies = [types containsObject:WKWebsiteDataTypeCookies] ? [self.httpCookieStore.cookies valueForKey:@"properties"] : @[];
        NSError *error = nil;
        NSData *data = [NSPropertyListSerialization dataWithPropertyList:@{@"cookies": cookies} format:NSPropertyListBinaryFormat_v1_0 options:0 error:&error];
        completionHandler(data, error);
    });
}
- (void)restoreData:(NSData *)data completionHandler:(void (^)(NSError *))completionHandler {
    NSDictionary *saved = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL];
    NSArray *items = [saved isKindOfClass:NSDictionary.class] ? saved[@"cookies"] : nil;
    if (![items isKindOfClass:NSArray.class]) return WKLater(^{ completionHandler(WKMakeError(WKErrorUnknown, @"This isn't the data of a data store.")); });
    NSMutableArray *cookies = [NSMutableArray new];
    for (NSDictionary *item in items) {
        NSHTTPCookie *cookie = [item isKindOfClass:NSDictionary.class] ? [NSHTTPCookie cookieWithProperties:item] : nil;
        if (cookie) [cookies addObject:cookie];
    }
    [self.httpCookieStore setCookies:cookies completionHandler:^{ completionHandler(nil); }];
}

+ (BOOL)supportsSecureCoding { return YES; }
// One without a name on disk can't be found again, which only says so.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeBool:self.persistent forKey:@"isPersistent"];
    if (self.identifier) [coder encodeObject:self.identifier forKey:@"identifier"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSUUID *identifier = [coder decodeObjectOfClass:NSUUID.class forKey:@"identifier"];
    if (identifier) return [WKWebsiteDataStore dataStoreForIdentifier:identifier];
    BOOL isTemporary = [coder containsValueForKey:@"isPersistent"] && ![coder decodeBoolForKey:@"isPersistent"];
    return isTemporary ? WKWebsiteDataStore.nonPersistentDataStore : WKWebsiteDataStore.defaultDataStore;
}

@end
