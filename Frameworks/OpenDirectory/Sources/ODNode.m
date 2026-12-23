#import "Bridge.h"

// A node is a place records are found in: /Local/Default has the system's users and groups, and /Search finds them
// there. They can't be changed.

@implementation ODNode {
    ODSession *_session;
    NSString *_name;
    NSUUID *_identifier;
}

+ (instancetype)nodeWithSession:(ODSession *)session type:(ODNodeType)type error:(NSError **)error {
    return [[self alloc] initWithSession:session type:type error:error];
}

+ (instancetype)nodeWithSession:(ODSession *)session name:(NSString *)name error:(NSError **)error {
    return [[self alloc] initWithSession:session name:name error:error];
}

- (instancetype)initWithSession:(ODSession *)session type:(ODNodeType)type error:(NSError **)error {
    return [self initWithSession:session name:ODDirectoryNodeName(type) error:error];
}

- (instancetype)initWithSession:(ODSession *)session name:(NSString *)name error:(NSError **)error {
    if (!name || !ODDirectoryHasNode(name)) {
        ODFail(error, name ? kODErrorNodeUnknownName : kODErrorRecordParameterError);
        return nil;
    }
    if ((self = [super init])) {
        _session = session ?: [ODSession defaultSession];
        _name = [name copy];
        _identifier = [NSUUID UUID];
    }
    return self;
}

- (NSString *)nodeName { return _name; }
- (ODConfiguration *)configuration { return nil; }
- (BOOL)isSearchNode { return [_name isEqual:@"/Search"]; }
- (BOOL)hasRecords { return self.isSearchNode || [_name isEqual:@"/Local/Default"]; }

- (NSString *)description {
    NSString *session = [_session.description componentsSeparatedByString:@"uuid: "].lastObject;
    return [NSString stringWithFormat:@"<ODNode %p [name: %@] [uuid: %@] [session: %@", self, _name, _identifier.UUIDString, session];
}

// Only the search node looks in others, and it finds them all.
- (NSArray *)subnodeNamesAndReturnError:(NSError **)error {
    if (self.isSearchNode) return @[ @"/Local/Default" ];
    ODFail(error, kODErrorPluginOperationNotSupported);
    return nil;
}

- (NSArray *)unreachableSubnodeNamesAndReturnError:(NSError **)error {
    if (!self.isSearchNode) ODFail(error, kODErrorPluginOperationNotSupported);
    return nil;
}

- (NSDictionary *)nodeDetailsForKeys:(NSArray *)keys error:(NSError **)error {
    NSArray *path = [[_name substringFromIndex:1] componentsSeparatedByString:@"/"];
    NSDictionary *all = @{
        @"dsAttrTypeStandard:NodePath" : path,
        @"dsAttrTypeStandard:ReadOnlyNode" : @[ @"ReadOnly" ],
        @"dsAttrTypeStandard:RealName" : @[ path.lastObject ],
        @"dsAttrTypeStandard:RecordType" : ODDirectoryRecordTypes(),
        @"dsAttrTypeStandard:AuthMethod" : @[ @"dsAuthMethodStandard:dsAuthClearText" ],
    };
    if (!keys || [keys containsObject:@"dsAttributesAll"] || [keys containsObject:@"dsAttributesStandardAll"]) return all;
    NSMutableDictionary *found = [NSMutableDictionary dictionary];
    for (NSString *key in keys) found[key] = all[key];
    return found;
}

- (NSArray *)supportedRecordTypesAndReturnError:(NSError **)error { return ODDirectoryRecordTypes(); }

- (NSArray *)supportedAttributesForRecordType:(ODRecordType)type error:(NSError **)error {
    NSArray *attributes = ODDirectoryAttributes(type);
    if (!attributes) ODFail(error, kODErrorPluginOperationNotSupported);
    return attributes;
}

#pragma mark Credentials

- (BOOL)setCredentialsWithRecordType:(ODRecordType)type recordName:(NSString *)name password:(NSString *)password error:(NSError **)error {
    NSInteger failure = name && password ? ODDirectoryCheckPassword(name, password) : kODErrorCredentialsMethodNotSupported;
    return failure == 0 || ODFail(error, failure);
}

- (BOOL)setCredentialsWithRecordType:(ODRecordType)type
                  authenticationType:(ODAuthenticationType)authenticationType
                 authenticationItems:(NSArray *)items
                       continueItems:(NSArray **)continueItems
                             context:(id *)context
                               error:(NSError **)error {
    NSString *password = ODPasswordInItems(authenticationType, items, YES);
    return [self setCredentialsWithRecordType:type recordName:password ? items.firstObject : nil password:password error:error];
}

- (BOOL)setCredentialsUsingKerberosCache:(NSString *)name error:(NSError **)error {
    return ODFail(error, kODErrorCredentialsMethodNotSupported);
}

#pragma mark Records

- (ODRecord *)createRecordWithRecordType:(ODRecordType)type name:(NSString *)name attributes:(NSDictionary *)attributes error:(NSError **)error {
    ODFail(error, kODErrorRecordPermissionError);
    return nil;
}

// A record that isn't there is no error.
- (ODRecord *)recordWithRecordType:(ODRecordType)type name:(NSString *)name attributes:(id)attributes error:(NSError **)error {
    if (!type || !ODDirectoryAttributes(type)) {
        ODFail(error, kODErrorRecordAttributeUnknownType);
        return nil;
    }
    id entry = name && self.hasRecords ? ODDirectoryEntry(type, name) : nil;
    return entry ? [ODRecord recordWithEntry:entry asked:ODStrings(attributes)] : nil;
}

- (NSData *)customCall:(NSInteger)code sendData:(NSData *)data error:(NSError **)error {
    ODFail(error, kODErrorPluginOperationNotSupported);
    return nil;
}

- (id)customFunction:(NSString *)function payload:(id)payload error:(NSError **)error {
    ODFail(error, kODErrorPluginOperationNotSupported);
    return nil;
}

#pragma mark Policies

- (NSDictionary *)policiesAndReturnError:(NSError **)error { return ODNoPolicies(); }
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError **)error { return ODNoPolicies(); }
- (NSDictionary *)accountPoliciesAndReturnError:(NSError **)error { return nil; }
// Without a policy every password will do.
- (BOOL)passwordContentCheck:(NSString *)password forRecordName:(NSString *)name error:(NSError **)error { return YES; }

- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError **)error {
    return policies.count == 0 || ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }

- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError **)error { return ODFail(error, kODErrorRecordPermissionError); }

@end
