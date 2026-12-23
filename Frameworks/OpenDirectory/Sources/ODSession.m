#import "Bridge.h"

// A session is a connection to the directory's service. The directory here is the system's own list of users and
// groups, so a session has nothing to connect to.

@implementation ODSession {
    NSUUID *_identifier;
}

+ (ODSession *)defaultSession {
    static ODSession *session;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ session = [ODSession new]; });
    return session;
}

+ (instancetype)sessionWithOptions:(NSDictionary *)options error:(NSError **)error {
    return [[self alloc] initWithOptions:options error:error];
}

- (instancetype)initWithOptions:(NSDictionary *)options error:(NSError **)error {
    if ((self = [super init])) _identifier = [NSUUID UUID];
    return self;
}

- (NSArray *)nodeNamesAndReturnError:(NSError **)error { return ODDirectoryNodeNames(); }

// No other directory can be configured.
- (NSArray *)configurationTemplateNames { return @[]; }
- (NSArray *)mappingTemplateNames { return @[]; }
- (ODConfiguration *)configurationForNodename:(NSString *)nodename { return nil; }

- (SFAuthorization *)configurationAuthorizationAllowingUserInteraction:(BOOL)allowInteraction error:(NSError **)error {
    ODFail(error, kODErrorRecordPermissionError);
    return nil;
}

- (BOOL)addConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)deleteConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)deleteConfigurationWithNodename:(NSString *)nodename authorization:(SFAuthorization *)authorization error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (NSString *)description {
    // The shared session has no identifier of its own.
    return [NSString stringWithFormat:@"<ODSession %p [uuid: %@]>", self, _identifier.UUIDString ?: @"00000000-0000-0000-0000-000000000000"];
}

@end

@implementation ODContext
@end
