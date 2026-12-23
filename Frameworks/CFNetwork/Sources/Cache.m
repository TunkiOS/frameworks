#import "Internal.h"

HIDDEN @interface NSCachedURLResponseInternal : NSObject
@property (strong) NSURLResponse *response;
@property (copy) NSData *data;
@property (copy) NSDictionary *info;
@property NSURLCacheStoragePolicy policy;
@property (copy) NSDictionary *requestFields;
@property (strong) NSDate *date;
@end
@implementation NSCachedURLResponseInternal
@end

@implementation NSCachedURLResponse
- (instancetype)initWithResponse:(NSURLResponse *)response data:(NSData *)data { return [self initWithResponse:response data:data userInfo:nil storagePolicy:NSURLCacheStorageAllowed]; }
- (instancetype)initWithResponse:(NSURLResponse *)response data:(NSData *)data userInfo:(NSDictionary *)userInfo storagePolicy:(NSURLCacheStoragePolicy)storagePolicy {
    if ((self = [super init])) {
        _internal = [NSCachedURLResponseInternal new];
        _internal.response = response;
        _internal.data = data;
        _internal.info = userInfo;
        _internal.policy = storagePolicy;
    }
    return self;
}
- (NSURLResponse *)response { return _internal.response; }
- (NSData *)data { return _internal.data; }
- (NSDictionary *)userInfo { return _internal.info; }
- (NSURLCacheStoragePolicy)storagePolicy { return _internal.policy; }
- (NSDictionary *)cfn_requestFields { return _internal.requestFields; }
- (void)setCfn_requestFields:(NSDictionary *)fields { _internal.requestFields = fields; }
- (NSDate *)cfn_date { return _internal.date; }
- (void)setCfn_date:(NSDate *)date { _internal.date = date; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.response forKey:@"response"];
    [coder encodeObject:self.data forKey:@"data"];
    [coder encodeInteger:self.storagePolicy forKey:@"policy"];
    [coder encodeObject:self.cfn_requestFields forKey:@"fields"];
    [coder encodeObject:self.cfn_date forKey:@"date"];
    // What a program adds is kept when it is a property list.
    NSData *info = self.userInfo && [NSPropertyListSerialization propertyList:self.userInfo isValidForFormat:NSPropertyListBinaryFormat_v1_0]
        ? [NSPropertyListSerialization dataWithPropertyList:self.userInfo format:NSPropertyListBinaryFormat_v1_0 options:0 error:NULL] : nil;
    [coder encodeObject:info forKey:@"info"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSURLResponse *response = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSURLResponse.class, NSHTTPURLResponse.class, nil] forKey:@"response"];
    NSData *data = [coder decodeObjectOfClass:NSData.class forKey:@"data"], *info = [coder decodeObjectOfClass:NSData.class forKey:@"info"];
    if (!response || !data) return nil;
    self = [self initWithResponse:response data:data userInfo:info ? [NSPropertyListSerialization propertyListWithData:info options:0 format:NULL error:NULL] : nil storagePolicy:[coder decodeIntegerForKey:@"policy"]];
    self.cfn_requestFields = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSDictionary.class, NSString.class, nil] forKey:@"fields"];
    self.cfn_date = [coder decodeObjectOfClass:NSDate.class forKey:@"date"];
    return self;
}
@end

HIDDEN @interface NSURLCacheInternal : NSObject
@property (strong) id memory;
@property NSUInteger memoryCapacity, diskCapacity;
/// Where responses are kept, a file for each; nil for a cache in memory.
@property (copy) NSURL *folder;
/// The size of each file, by its name.
@property (strong) NSMutableDictionary<NSString *, NSNumber *> *files;
@end
@implementation NSURLCacheInternal
@end

static NSURLCache *SharedCache;

@implementation NSURLCache
+ (NSURLCache *)sharedURLCache {
    @synchronized (NSURLCache.class) {
        if (!SharedCache) SharedCache = [[NSURLCache alloc] initWithMemoryCapacity:512000 diskCapacity:20000000 directoryURL:nil];
        return SharedCache;
    }
}
+ (void)setSharedURLCache:(NSURLCache *)value { @synchronized (NSURLCache.class) { SharedCache = value; } }

- (instancetype)init { return [self initWithMemoryCapacity:0 diskCapacity:0 directoryURL:nil]; }
/// The path is inside the user's caches folder.
- (instancetype)initWithMemoryCapacity:(NSUInteger)memoryCapacity diskCapacity:(NSUInteger)diskCapacity diskPath:(NSString *)path {
    NSURL *caches = [NSFileManager.defaultManager URLsForDirectory:NSCachesDirectory inDomains:NSUserDomainMask].firstObject;
    return [self initWithMemoryCapacity:memoryCapacity diskCapacity:diskCapacity directoryURL:path.length == 0 ? nil : path.isAbsolutePath ? [NSURL fileURLWithPath:path] : [caches URLByAppendingPathComponent:path]];
}
- (instancetype)initWithMemoryCapacity:(NSUInteger)memoryCapacity diskCapacity:(NSUInteger)diskCapacity directoryURL:(NSURL *)directoryURL {
    if (!(self = [super init])) return nil;
    _internal = [NSURLCacheInternal new];
    _internal.memory = CFNStoreMake((NSInteger)memoryCapacity);
    _internal.memoryCapacity = memoryCapacity;
    _internal.diskCapacity = diskCapacity;
    _internal.files = [NSMutableDictionary dictionary];
    if (diskCapacity > 0) {
        NSURL *caches = [NSFileManager.defaultManager URLsForDirectory:NSCachesDirectory inDomains:NSUserDomainMask].firstObject;
        _internal.folder = [directoryURL ?: [caches URLByAppendingPathComponent:CFNProcessIdentifier()] URLByAppendingPathComponent:@"Responses" isDirectory:YES];
        for (NSURL *file in [NSFileManager.defaultManager contentsOfDirectoryAtURL:_internal.folder includingPropertiesForKeys:@[NSURLFileSizeKey] options:0 error:NULL]) {
            NSNumber *size;
            if ([file.pathExtension isEqual:@"response"] && [file getResourceValue:&size forKey:NSURLFileSizeKey error:NULL]) _internal.files[file.lastPathComponent] = size;
        }
    }
    return self;
}

static NSString *Key(NSURLRequest *request) { return request.URL.absoluteString; }
static NSString *FileName(NSString *key) { return [CFNFileKey(key) stringByAppendingPathExtension:@"response"]; }
/// Reads a file's response. The names in it stand for the classes here, whatever else the process has by those names.
static NSCachedURLResponse *Unarchive(NSData *data) {
    NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    for (Class class in @[NSCachedURLResponse.class, NSURLResponse.class, NSHTTPURLResponse.class]) [reader setClass:class forClassName:NSStringFromClass(class)];
    NSCachedURLResponse *response = [reader decodeObjectOfClass:NSCachedURLResponse.class forKey:NSKeyedArchiveRootObjectKey];
    [reader finishDecoding];
    return response;
}
- (NSURL *)cfn_file:(NSString *)name { return [_internal.folder URLByAppendingPathComponent:name]; }
- (void)cfn_removeFile:(NSString *)name {
    if (!_internal.files[name]) return;
    [NSFileManager.defaultManager removeItemAtURL:[self cfn_file:name] error:NULL];
    [_internal.files removeObjectForKey:name];
}
/// Makes room by taking away the files that were used longest ago.
- (void)cfn_trimFiles {
    if (self.cfn_diskUsage <= _internal.diskCapacity) return;
    NSMutableDictionary<NSString *, NSDate *> *dates = [NSMutableDictionary dictionary];
    for (NSString *name in _internal.files) {
        NSDate *date;
        [[self cfn_file:name] getResourceValue:&date forKey:NSURLContentModificationDateKey error:NULL];
        dates[name] = date ?: NSDate.distantPast;
    }
    for (NSString *name in [dates keysSortedByValueUsingSelector:@selector(compare:)]) {
        if (self.cfn_diskUsage <= _internal.diskCapacity) return;
        [self cfn_removeFile:name];
    }
}
- (NSUInteger)cfn_diskUsage { return [[_internal.files.allValues valueForKeyPath:@"@sum.self"] unsignedIntegerValue]; }

- (NSCachedURLResponse *)cachedResponseForRequest:(NSURLRequest *)request {
    NSString *key = Key(request);
    if (!key) return nil;
    @synchronized (_internal) {
        NSCachedURLResponse *found = CFNStoreGet(_internal.memory, key);
        NSString *name = FileName(key);
        if (found || !_internal.files[name]) return found;
        NSURL *file = [self cfn_file:name];
        NSData *data = [NSData dataWithContentsOfURL:file];
        found = data ? Unarchive(data) : nil;
        if (!found) { [self cfn_removeFile:name]; return nil; }
        [file setResourceValue:NSDate.date forKey:NSURLContentModificationDateKey error:NULL];
        CFNStoreSet(_internal.memory, found, (NSInteger)found.data.length, key);
        return found;
    }
}
- (void)storeCachedResponse:(NSCachedURLResponse *)cachedResponse forRequest:(NSURLRequest *)request {
    NSString *key = Key(request);
    if (!key || !cachedResponse || cachedResponse.storagePolicy == NSURLCacheStorageNotAllowed) return;
    if (!cachedResponse.cfn_date) cachedResponse.cfn_date = NSDate.date;
    if (!cachedResponse.cfn_requestFields) cachedResponse.cfn_requestFields = request.allHTTPHeaderFields;
    @synchronized (_internal) {
        CFNStoreSet(_internal.memory, cachedResponse, (NSInteger)cachedResponse.data.length, key);
        NSString *name = FileName(key);
        [self cfn_removeFile:name];
        if (!_internal.folder || cachedResponse.storagePolicy != NSURLCacheStorageAllowed || cachedResponse.data.length > _internal.diskCapacity / 20) return;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:cachedResponse requiringSecureCoding:YES error:NULL];
        [NSFileManager.defaultManager createDirectoryAtURL:_internal.folder withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions: @0700} error:NULL];
        if ([data writeToURL:[self cfn_file:name] options:NSDataWritingAtomic error:NULL]) _internal.files[name] = @(data.length);
        [self cfn_trimFiles];
    }
}
- (void)removeCachedResponseForRequest:(NSURLRequest *)request {
    NSString *key = Key(request);
    if (!key) return;
    @synchronized (_internal) {
        CFNStoreRemove(_internal.memory, key);
        [self cfn_removeFile:FileName(key)];
    }
}
- (void)removeAllCachedResponses {
    @synchronized (_internal) {
        CFNStoreRemove(_internal.memory, nil);
        for (NSString *name in _internal.files.allKeys) [self cfn_removeFile:name];
    }
}
- (void)removeCachedResponsesSinceDate:(NSDate *)date {
    @synchronized (_internal) {
        CFNStoreRemoveWhere(_internal.memory, ^BOOL(NSCachedURLResponse *item) { return [item.cfn_date compare:date] != NSOrderedAscending; });
        for (NSString *name in _internal.files.allKeys) {
            NSDate *made;
            [[self cfn_file:name] getResourceValue:&made forKey:NSURLCreationDateKey error:NULL];
            if (made && [made compare:date] != NSOrderedAscending) [self cfn_removeFile:name];
        }
    }
}
- (NSUInteger)memoryCapacity { @synchronized (_internal) { return _internal.memoryCapacity; } }
- (void)setMemoryCapacity:(NSUInteger)value { @synchronized (_internal) { _internal.memoryCapacity = value; CFNStoreSetCapacity(_internal.memory, (NSInteger)value); } }
- (NSUInteger)diskCapacity { @synchronized (_internal) { return _internal.diskCapacity; } }
- (void)setDiskCapacity:(NSUInteger)value { @synchronized (_internal) { _internal.diskCapacity = value; [self cfn_trimFiles]; } }
- (NSUInteger)currentMemoryUsage { @synchronized (_internal) { return (NSUInteger)CFNStoreCost(_internal.memory); } }
- (NSUInteger)currentDiskUsage { @synchronized (_internal) { return self.cfn_diskUsage; } }

- (void)storeCachedResponse:(NSCachedURLResponse *)cachedResponse forDataTask:(NSURLSessionDataTask *)dataTask { [self storeCachedResponse:cachedResponse forRequest:dataTask.currentRequest]; }
- (void)getCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask completionHandler:(void (^)(NSCachedURLResponse *))completionHandler {
    NSURLRequest *request = dataTask.currentRequest;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler([self cachedResponseForRequest:request]); });
}
- (void)removeCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask { [self removeCachedResponseForRequest:dataTask.currentRequest]; }
@end
