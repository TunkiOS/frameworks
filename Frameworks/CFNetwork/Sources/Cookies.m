#import "Internal.h"

/// What a cookie holds: its properties, as CFNetworkPrivate reads them.
HIDDEN @interface NSHTTPCookieInternal : NSObject
@property (copy) NSDictionary *values;
@end
@implementation NSHTTPCookieInternal
@end

@implementation NSHTTPCookie
- (instancetype)cfn_initWithDictionary:(NSDictionary *)dictionary {
    if ((self = [super init])) {
        _cookiePrivate = [NSHTTPCookieInternal new];
        _cookiePrivate.values = dictionary;
    }
    return self;
}
- (instancetype)initWithProperties:(NSDictionary<NSHTTPCookiePropertyKey, id> *)properties {
    NSDictionary *values = properties ? CFNCookieProperties(properties) : nil;
    return values ? [self cfn_initWithDictionary:values] : nil;
}
+ (NSHTTPCookie *)cookieWithProperties:(NSDictionary<NSHTTPCookiePropertyKey, id> *)properties { return [[self alloc] initWithProperties:properties]; }

+ (NSDictionary<NSString *, NSString *> *)requestHeaderFieldsWithCookies:(NSArray<NSHTTPCookie *> *)cookies {
    if (cookies.count == 0) return @{};
    NSMutableArray *pairs = [NSMutableArray array];
    for (NSHTTPCookie *cookie in cookies) [pairs addObject:[NSString stringWithFormat:@"%@=%@", cookie.name, cookie.value]];
    return @{@"Cookie": [pairs componentsJoinedByString:@"; "]};
}
+ (NSArray<NSHTTPCookie *> *)cookiesWithResponseHeaderFields:(NSDictionary<NSString *, NSString *> *)headerFields forURL:(NSURL *)URL {
    NSMutableArray *cookies = [NSMutableArray array];
    for (NSString *name in headerFields) {
        if ([name caseInsensitiveCompare:@"Set-Cookie"] != NSOrderedSame) continue;
        for (NSDictionary *values in CFNParseCookies(headerFields[name], URL)) [cookies addObject:[[NSHTTPCookie alloc] cfn_initWithDictionary:values]];
    }
    return cookies;
}

- (NSDictionary<NSHTTPCookiePropertyKey, id> *)properties { return _cookiePrivate.values; }
- (NSUInteger)version { return [_cookiePrivate.values[NSHTTPCookieVersion] integerValue]; }
- (NSString *)name { return _cookiePrivate.values[NSHTTPCookieName]; }
- (NSString *)value { return _cookiePrivate.values[NSHTTPCookieValue]; }
- (NSDate *)expiresDate { return _cookiePrivate.values[NSHTTPCookieExpires]; }
- (BOOL)isSessionOnly { return self.expiresDate == nil; }
- (NSString *)domain { return _cookiePrivate.values[NSHTTPCookieDomain]; }
- (NSString *)path { return _cookiePrivate.values[NSHTTPCookiePath]; }
- (BOOL)isSecure { return _cookiePrivate.values[NSHTTPCookieSecure] != nil; }
- (BOOL)isHTTPOnly { return _cookiePrivate.values[@"HttpOnly"] != nil; }
- (NSString *)comment { return _cookiePrivate.values[NSHTTPCookieComment]; }
- (NSURL *)commentURL { return _cookiePrivate.values[NSHTTPCookieCommentURL] ? [NSURL URLWithString:_cookiePrivate.values[NSHTTPCookieCommentURL]] : nil; }
- (NSArray<NSNumber *> *)portList {
    NSString *ports = _cookiePrivate.values[NSHTTPCookiePort];
    NSMutableArray *list = [NSMutableArray array];
    for (NSString *port in [ports componentsSeparatedByString:@","]) [list addObject:@(port.integerValue)];
    return list;
}
- (NSHTTPCookieStringPolicy)sameSitePolicy { return _cookiePrivate.values[NSHTTPCookieSameSitePolicy]; }

/// Cookies are equal when everything but the moment they were made is.
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:NSHTTPCookie.class]) return NO;
    NSMutableDictionary *mine = [_cookiePrivate.values mutableCopy], *others = [[object properties] mutableCopy];
    [mine removeObjectForKey:@"Created"];
    [others removeObjectForKey:@"Created"];
    return [mine isEqual:others];
}
- (NSUInteger)hash { return self.name.hash ^ self.domain.hash ^ self.path.hash; }
- (NSString *)description {
    NSDate *created = [NSDate dateWithTimeIntervalSinceReferenceDate:[_cookiePrivate.values[@"Created"] doubleValue]];
    NSString *secure = self.isSecure ? @"TRUE" : @"FALSE";
    return [NSString stringWithFormat:@"<%@\n\tversion:%lu\n\tname:%@\n\tvalue:%@\n\texpiresDate:'%@'\n\tcreated:'%@'\n\tsessionOnly:%@\n\tdomain:%@\n\tpartition:none\n\tsameSite:%@\n\tpath:%@\n\tisSecure:%@\n path:\"%@\" isSecure:%@>",
        self.class, (unsigned long)self.version, self.name, [self.value containsString:@" "] ? [NSString stringWithFormat:@"'%@'", self.value] : self.value, self.expiresDate, created, self.isSessionOnly ? @"TRUE" : @"FALSE", self.domain, self.sameSitePolicy ?: @"none", self.path, secure, self.path, secure];
}
@end

HIDDEN @interface NSHTTPCookieStorageInternal : NSObject
@property (strong) id jar;
/// Where the cookies that outlive the process are kept; nil for a storage in memory.
@property (copy) NSURL *file;
@property BOOL saveIsPending;
@end
@implementation NSHTTPCookieStorageInternal
@end

@implementation NSHTTPCookieStorage
- (instancetype)init {
    if ((self = [super init])) {
        _internal = [NSHTTPCookieStorageInternal new];
        _internal.jar = CFNJarMake(@[]);
    }
    return self;
}
+ (instancetype)cfn_ephemeralStorage { return [NSHTTPCookieStorage new]; }
- (instancetype)cfn_initWithFile:(NSURL *)file {
    if ((self = [self init])) {
        NSData *data = [NSData dataWithContentsOfURL:file];
        NSDictionary *saved = data ? [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL] : nil;
        if ([saved isKindOfClass:NSDictionary.class] && [saved[@"Cookies"] isKindOfClass:NSArray.class]) {
            _internal.jar = CFNJarMake(saved[@"Cookies"]);
            if (saved[@"AcceptPolicy"]) CFNJarSetPolicy(_internal.jar, [saved[@"AcceptPolicy"] integerValue]);
        }
        _internal.file = file;
    }
    return self;
}
static NSURL *StorageFile(NSURL *library, NSString *name) {
    return [[library URLByAppendingPathComponent:@"HTTPStorages" isDirectory:YES] URLByAppendingPathComponent:[name stringByAppendingPathComponent:@"Cookies.plist"]];
}
/// The program's own cookies, kept in its folder of the user's library.
+ (NSHTTPCookieStorage *)sharedHTTPCookieStorage {
    static NSHTTPCookieStorage *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSURL *library = [NSFileManager.defaultManager URLsForDirectory:NSLibraryDirectory inDomains:NSUserDomainMask].firstObject;
        shared = [[NSHTTPCookieStorage alloc] cfn_initWithFile:StorageFile(library, CFNProcessIdentifier())];
    });
    return shared;
}
/// One storage for each identifier, kept in the group's container, or in memory if the program can't reach that.
+ (NSHTTPCookieStorage *)sharedCookieStorageForGroupContainerIdentifier:(NSString *)identifier {
    static NSMutableDictionary<NSString *, NSHTTPCookieStorage *> *storages;
    @synchronized (NSHTTPCookieStorage.class) {
        if (!storages) storages = [NSMutableDictionary dictionary];
        NSHTTPCookieStorage *storage = storages[identifier];
        if (!storage) {
            NSURL *container = [NSFileManager.defaultManager containerURLForSecurityApplicationGroupIdentifier:identifier];
            BOOL isReachable = container && [NSFileManager.defaultManager isWritableFileAtPath:container.path];
            storage = isReachable ? [[NSHTTPCookieStorage alloc] cfn_initWithFile:StorageFile([container URLByAppendingPathComponent:@"Library"], identifier)] : [NSHTTPCookieStorage new];
            storages[identifier] = storage;
        }
        return storage;
    }
}

/// Saves soon after a change, and tells the program. A storage in memory does neither.
/// QUIRK: there is no notification from a storage in memory. Observed on macOS 27.0; the public test pins it.
- (void)cfn_changed {
    if (!_internal.file) return;
    dispatch_async(dispatch_get_main_queue(), ^{ [NSNotificationCenter.defaultCenter postNotificationName:NSHTTPCookieManagerCookiesChangedNotification object:self]; });
    @synchronized (_internal) {
        if (_internal.saveIsPending) return;
        _internal.saveIsPending = YES;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ [self cfn_save]; });
}
- (void)cfn_save {
    NSMutableArray *kept = [NSMutableArray array];
    NSInteger policy;
    @synchronized (_internal) {
        _internal.saveIsPending = NO;
        policy = CFNJarPolicy(_internal.jar);
        for (NSDictionary *cookie in CFNJarCookies(_internal.jar)) if (cookie[NSHTTPCookieExpires]) [kept addObject:cookie];
    }
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:@{@"Cookies": kept, @"AcceptPolicy": @(policy)} format:NSPropertyListBinaryFormat_v1_0 options:0 error:NULL];
    NSURL *folder = _internal.file.URLByDeletingLastPathComponent;
    // Cookies let their holder in: nobody else may read them.
    [NSFileManager.defaultManager createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions: @0700} error:NULL];
    NSURL *new = [folder URLByAppendingPathComponent:NSUUID.UUID.UUIDString];
    if (![NSFileManager.defaultManager createFileAtPath:new.path contents:data attributes:@{NSFilePosixPermissions: @0600}]) return;
    if (rename(new.fileSystemRepresentation, _internal.file.fileSystemRepresentation) != 0) [NSFileManager.defaultManager removeItemAtURL:new error:NULL];
}

static NSArray<NSHTTPCookie *> *Cookies(NSArray<NSDictionary *> *values) {
    NSMutableArray *cookies = [NSMutableArray arrayWithCapacity:values.count];
    for (NSDictionary *item in values) [cookies addObject:[[NSHTTPCookie alloc] cfn_initWithDictionary:item]];
    return cookies;
}
- (NSArray<NSHTTPCookie *> *)cookies { @synchronized (_internal) { return Cookies(CFNJarCookies(_internal.jar)); } }
- (void)setCookie:(NSHTTPCookie *)cookie {
    if (!cookie) return;
    @synchronized (_internal) { CFNJarSet(_internal.jar, cookie.properties); }
    [self cfn_changed];
}
- (void)deleteCookie:(NSHTTPCookie *)cookie {
    if (!cookie) return;
    @synchronized (_internal) { CFNJarDelete(_internal.jar, cookie.properties); }
    [self cfn_changed];
}
- (void)removeCookiesSinceDate:(NSDate *)date {
    @synchronized (_internal) { CFNJarRemoveSince(_internal.jar, date); }
    [self cfn_changed];
}
- (NSArray<NSHTTPCookie *> *)cookiesForURL:(NSURL *)URL { @synchronized (_internal) { return URL ? Cookies(CFNJarCookiesForURL(_internal.jar, URL)) : @[]; } }
- (void)setCookies:(NSArray<NSHTTPCookie *> *)cookies forURL:(NSURL *)URL mainDocumentURL:(NSURL *)mainDocumentURL {
    if (cookies.count == 0) return;
    @synchronized (_internal) { CFNJarSetForURL(_internal.jar, [cookies valueForKey:@"properties"], URL, mainDocumentURL); }
    [self cfn_changed];
}
- (NSHTTPCookieAcceptPolicy)cookieAcceptPolicy { @synchronized (_internal) { return CFNJarPolicy(_internal.jar); } }
- (void)setCookieAcceptPolicy:(NSHTTPCookieAcceptPolicy)value {
    @synchronized (_internal) { CFNJarSetPolicy(_internal.jar, value); }
    [self cfn_changed];
}
- (NSArray<NSHTTPCookie *> *)sortedCookiesUsingDescriptors:(NSArray<NSSortDescriptor *> *)sortOrder { return [self.cookies sortedArrayUsingDescriptors:sortOrder]; }
- (void)storeCookies:(NSArray<NSHTTPCookie *> *)cookies forTask:(NSURLSessionTask *)task {
    [self setCookies:cookies forURL:task.currentRequest.URL mainDocumentURL:task.currentRequest.mainDocumentURL];
}
- (void)getCookiesForTask:(NSURLSessionTask *)task completionHandler:(void (^)(NSArray<NSHTTPCookie *> *))completionHandler {
    NSURL *url = task.currentRequest.URL;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler([self cookiesForURL:url]); });
}
@end
