#import "Internal.h"

// Files that pages are made of, and archives of them. Their formats are as Apple's on macOS 27.0; `testArchives` pins them.

static NSString *const DataKey = @"WebResourceData", *const FrameNameKey = @"WebResourceFrameName", *const TypeKey = @"WebResourceMIMEType",
                *const EncodingKey = @"WebResourceTextEncodingName", *const URLKey = @"WebResourceURL";

@implementation WebResource
@synthesize data = _data, URL = _URL, MIMEType = _MIMEType, textEncodingName = _textEncodingName, frameName = _frameName;

- (instancetype)initWithData:(NSData *)data URL:(NSURL *)url MIMEType:(NSString *)type textEncodingName:(NSString *)encoding frameName:(NSString *)frameName {
    if (!data || !url || !type) return nil;
    if ((self = [super init])) {
        _data = [data copy];
        _URL = url;
        _MIMEType = [type copy];
        _textEncodingName = [encoding copy] ?: @"";
        _frameName = [frameName copy] ?: @"";
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return self; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.data forKey:DataKey];
    [coder encodeObject:self.URL forKey:URLKey];
    [coder encodeObject:self.MIMEType forKey:TypeKey];
    [coder encodeObject:self.textEncodingName forKey:EncodingKey];
    [coder encodeObject:self.frameName forKey:FrameNameKey];
}
/// The object of a class for a key, or nil if it is something else.
static id Decode(NSCoder *coder, NSString *key, Class class) {
    id value = [coder decodeObjectForKey:key];
    return [value isKindOfClass:class] ? value : nil;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithData:Decode(coder, DataKey, NSData.class) URL:Decode(coder, URLKey, NSURL.class) MIMEType:Decode(coder, TypeKey, NSString.class)
             textEncodingName:Decode(coder, EncodingKey, NSString.class) frameName:Decode(coder, FrameNameKey, NSString.class)];
}

@end

static NSString *const MainKey = @"WebMainResource", *const SubresourcesKey = @"WebSubresources", *const ArchivesKey = @"WebSubframeArchives";

@implementation WebArchive
@synthesize mainResource = _mainResource, subresources = _subresources, subframeArchives = _subframeArchives;

- (instancetype)initWithMainResource:(WebResource *)main subresources:(NSArray *)subresources subframeArchives:(NSArray *)archives {
    if (!main) return nil;
    if ((self = [super init])) {
        _mainResource = main;
        _subresources = [subresources copy];
        _subframeArchives = [archives copy] ?: @[];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return self; }

/// The object of a class in a property list, or nil if it is something else.
static id Find(NSDictionary *list, NSString *key, Class class) {
    id value = [list isKindOfClass:NSDictionary.class] ? list[key] : nil;
    return [value isKindOfClass:class] ? value : nil;
}
static WebResource *ResourceFromList(NSDictionary *list) {
    NSString *address = Find(list, URLKey, NSString.class);
    return [[WebResource alloc] initWithData:Find(list, DataKey, NSData.class) URL:address ? [NSURL URLWithString:address] : nil MIMEType:Find(list, TypeKey, NSString.class)
                            textEncodingName:Find(list, EncodingKey, NSString.class) frameName:Find(list, FrameNameKey, NSString.class)];
}
static NSDictionary *ListFromResource(WebResource *resource) {
    NSMutableDictionary *list = [@{DataKey: resource.data, URLKey: resource.URL.absoluteString, TypeKey: resource.MIMEType} mutableCopy];
    if (resource.textEncodingName.length) list[EncodingKey] = resource.textEncodingName;
    if (resource.frameName.length) list[FrameNameKey] = resource.frameName;
    return list;
}

- (instancetype)initWithList:(NSDictionary *)list {
    NSMutableArray *subresources = [NSMutableArray new], *archives = [NSMutableArray new];
    for (id item in Find(list, SubresourcesKey, NSArray.class)) {
        WebResource *resource = ResourceFromList(item);
        if (resource) [subresources addObject:resource];
    }
    for (id item in Find(list, ArchivesKey, NSArray.class)) {
        WebArchive *archive = [[WebArchive alloc] initWithList:item];
        if (archive) [archives addObject:archive];
    }
    return [self initWithMainResource:ResourceFromList(Find(list, MainKey, NSDictionary.class)) subresources:subresources subframeArchives:archives];
}
- (NSDictionary *)list {
    NSMutableDictionary *list = [@{MainKey: ListFromResource(self.mainResource)} mutableCopy];
    NSMutableArray *subresources = [NSMutableArray new];
    for (WebResource *resource in self.subresources) [subresources addObject:ListFromResource(resource)];
    if (subresources.count) list[SubresourcesKey] = subresources;
    if (self.subframeArchives.count) list[ArchivesKey] = [self.subframeArchives valueForKey:@"list"];
    return list;
}
- (instancetype)initWithData:(NSData *)data {
    return [self initWithList:data ? [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL] : nil];
}
- (NSData *)data { return [NSPropertyListSerialization dataWithPropertyList:self.list format:NSPropertyListBinaryFormat_v1_0 options:0 error:NULL]; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.mainResource forKey:MainKey];
    [coder encodeObject:self.subresources forKey:SubresourcesKey];
    [coder encodeObject:self.subframeArchives forKey:ArchivesKey];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithMainResource:Decode(coder, MainKey, WebResource.class) subresources:Decode(coder, SubresourcesKey, NSArray.class)
                     subframeArchives:Decode(coder, ArchivesKey, NSArray.class)];
}

@end
