#import "Internal.h"

// The header marks other initializers than the ones that do the work here.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

HIDDEN @interface NSURLResponseInternal : NSObject
@property (copy) NSURL *url;
@property (copy) NSString *type;
@property (copy) NSString *encoding;
@property int64_t length;
@property NSInteger status;
/// nil for a response that isn't HTTP's.
@property (copy) NSDictionary<NSString *, NSString *> *fields;
@end
@implementation NSURLResponseInternal
@end

static NSString *Field(NSDictionary *fields, NSString *name) {
    NSString *value = fields[name];
    if (value) return value;
    for (NSString *key in fields) if ([key caseInsensitiveCompare:name] == NSOrderedSame) return fields[key];
    return nil;
}

@implementation NSURLResponse
- (instancetype)init {
    if ((self = [super init])) {
        _internal = [NSURLResponseInternal new];
        _internal.length = -1;
    }
    return self;
}
/// QUIRK: a response with no type has the one for unknown data. Observed on macOS 27.0; the public test pins it.
- (instancetype)initWithURL:(NSURL *)URL MIMEType:(NSString *)MIMEType expectedContentLength:(NSInteger)length textEncodingName:(NSString *)name {
    if ((self = [self init])) {
        _internal.url = URL;
        _internal.type = MIMEType ?: @"application/octet-stream";
        _internal.length = length;
        _internal.encoding = name;
    }
    return self;
}
- (NSURLResponseInternal *)cfn_state { return _internal; }
- (void)cfn_setMIMEType:(NSString *)type { _internal.type = type; }
- (void)cfn_setLength:(int64_t)length { _internal.length = length; }
- (NSURL *)URL { return _internal.url; }
- (NSString *)MIMEType { return _internal.type; }
- (long long)expectedContentLength { return _internal.length; }
- (NSString *)textEncodingName { return _internal.encoding; }
- (NSString *)suggestedFilename { return CFNSuggestedFilename(Field(_internal.fields, @"Content-Disposition"), self.URL, self.MIMEType); }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_internal.url forKey:@"URL"];
    [coder encodeObject:_internal.type forKey:@"type"];
    [coder encodeObject:_internal.encoding forKey:@"encoding"];
    [coder encodeInt64:_internal.length forKey:@"length"];
    [coder encodeInteger:_internal.status forKey:@"status"];
    [coder encodeObject:_internal.fields forKey:@"fields"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    _internal.url = [coder decodeObjectOfClass:NSURL.class forKey:@"URL"];
    _internal.type = [coder decodeObjectOfClass:NSString.class forKey:@"type"];
    _internal.encoding = [coder decodeObjectOfClass:NSString.class forKey:@"encoding"];
    _internal.length = [coder decodeInt64ForKey:@"length"];
    _internal.status = [coder decodeIntegerForKey:@"status"];
    _internal.fields = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSDictionary.class, NSString.class, nil] forKey:@"fields"];
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p> { URL: %@ }", self.class, self, self.URL]; }
@end

@implementation NSHTTPURLResponse
- (instancetype)initWithURL:(NSURL *)url statusCode:(NSInteger)statusCode HTTPVersion:(NSString *)HTTPVersion headerFields:(NSDictionary<NSString *, NSString *> *)headerFields {
    if (!(self = [self init])) return nil;
    NSMutableDictionary *fields = [NSMutableDictionary dictionary];
    [headerFields enumerateKeysAndObjectsUsingBlock:^(NSString *name, NSString *value, BOOL *stop) { fields[CFNCanonicalHeader(name)] = value; }];
    NSURLResponseInternal *state = self.cfn_state;
    state.url = url;
    state.status = statusCode;
    state.fields = fields;
    state.type = CFNContentType(fields[@"Content-Type"]);
    state.encoding = CFNCharset(fields[@"Content-Type"]);
    state.length = CFNContentLength(fields[@"Content-Length"]);
    return self;
}
- (NSInteger)statusCode { return self.cfn_state.status; }
- (NSDictionary *)allHeaderFields { return self.cfn_state.fields ?: @{}; }
- (NSString *)valueForHTTPHeaderField:(NSString *)field { return field ? Field(self.cfn_state.fields, field) : nil; }
+ (NSString *)localizedStringForStatusCode:(NSInteger)statusCode { return CFNStatusText(statusCode); }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p> { URL: %@ } { Status Code: %ld, Headers %@ }", self.class, self, self.URL, (long)self.statusCode, self.allHeaderFields];
}
@end
