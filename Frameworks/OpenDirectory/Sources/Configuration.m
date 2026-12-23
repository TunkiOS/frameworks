#import "Bridge.h"

// The classes that describe how a directory is reached and how its records are mapped. They keep what they are given;
// there is no service that would use them.

@implementation ODAttributeMap

@synthesize customQueryFunction, customTranslationFunction, customAttributes, value;

+ (instancetype)attributeMapWithValue:(NSString *)value {
    ODAttributeMap *map = [self new];
    map.value = value;
    return map;
}

+ (instancetype)attributeMapWithStaticValue:(NSString *)staticValue {
    ODAttributeMap *map = [self new];
    [map setStaticValue:staticValue];
    return map;
}

// Values that aren't the names of attributes begin with a number sign.
- (void)setStaticValue:(NSString *)staticValue { self.value = [@"#" stringByAppendingString:staticValue]; }
- (void)setVariableSubstitution:(NSString *)variables { self.value = [@"#" stringByAppendingString:variables]; }

@end

@implementation ODRecordMap

@synthesize native, odPredicate;

+ (instancetype)recordMap { return [self new]; }

- (instancetype)init {
    if ((self = [super init])) attributes = [NSMutableDictionary new];
    return self;
}

- (NSDictionary *)attributes { return [attributes copy]; }
- (NSArray *)standardAttributeTypes { return attributes.allKeys; }
- (ODAttributeMap *)attributeMapForStandardAttribute:(NSString *)standardAttribute { return attributes[standardAttribute]; }

- (void)setAttributeMap:(ODAttributeMap *)map forStandardAttribute:(NSString *)standardAttribute {
    attributes[standardAttribute] = map;
}

@end

@implementation ODMappings

@synthesize comment, templateName, identifier, function, functionAttributes;

+ (instancetype)mappings { return [self new]; }

- (instancetype)init {
    if ((self = [super init])) recordTypes = [NSMutableDictionary new];
    return self;
}

- (NSArray *)recordTypes { return recordTypes.allKeys; }
- (ODRecordMap *)recordMapForStandardRecordType:(NSString *)type { return recordTypes[type]; }
- (void)setRecordMap:(ODRecordMap *)map forStandardRecordType:(NSString *)type { recordTypes[type] = map; }

@end

@implementation ODModuleEntry

@synthesize mappings, supportedOptions, name, xpcServiceName, uuidString;

+ (instancetype)moduleEntryWithName:(NSString *)name xpcServiceName:(NSString *)xpcServiceName {
    ODModuleEntry *entry = [self new];
    entry.name = name;
    entry.xpcServiceName = xpcServiceName;
    return entry;
}

- (instancetype)init {
    if ((self = [super init])) {
        options = [NSMutableDictionary new];
        uuidString = [NSUUID UUID].UUIDString;
    }
    return self;
}

- (void)setOption:(NSString *)optionName value:(id)value { options[optionName] = value; }
- (id)option:(NSString *)optionName { return options[optionName]; }

@end

@implementation ODConfiguration

@synthesize nodeName, comment, defaultMappings, templateName, virtualSubnodes, hideRegistration, preferredDestinationHostName,
    preferredDestinationHostPort, trustAccount, trustMetaAccount, trustKerberosPrincipal, trustType, trustUsesMutualAuthentication,
    trustUsesKerberosKeytab, trustUsesSystemKeychain, packetSigning, packetEncryption, manInTheMiddleProtection, queryTimeoutInSeconds,
    connectionSetupTimeoutInSeconds, connectionIdleTimeoutInSeconds, defaultModuleEntries, authenticationModuleEntries,
    discoveryModuleEntries, generalModuleEntries;

+ (instancetype)configuration {
    ODConfiguration *configuration = [self new];
    configuration->session = [ODSession defaultSession];
    return configuration;
}

+ (NSString *)suggestedTrustAccount:(NSString *)hostname { return ODTrustAccountName(hostname); }
+ (NSString *)suggestedTrustPassword:(size_t)length { return ODTrustPassword((NSInteger)length); }

- (BOOL)saveUsingAuthorization:(SFAuthorization *)authorization error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)addTrustType:(NSString *)type
        trustAccount:(NSString *)account
       trustPassword:(NSString *)accountPassword
            username:(NSString *)username
            password:(NSString *)password
        joinExisting:(BOOL)join
               error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

- (BOOL)removeTrustUsingUsername:(NSString *)username
                        password:(NSString *)password
              deleteTrustAccount:(BOOL)deleteAccount
                           error:(NSError **)error {
    return ODFail(error, kODErrorRecordPermissionError);
}

@end
