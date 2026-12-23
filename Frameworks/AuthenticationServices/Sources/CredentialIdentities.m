// Who can sign in to what: identities have no secrets in them. The archive keys are those Apple's have.
#import <AuthenticationServices/AuthenticationServices.h>
#import "Fields.h"

@implementation ASCredentialServiceIdentifier
static Fields ASCredentialServiceIdentifierFields(void) { return @[@"identifier=ASCredentialServiceIdentifierValue", @"type=ASCredentialServiceIdentifierType", @"displayName=ASCredentialServiceIdentifierDisplayName?"]; }

- (instancetype)initWithIdentifier:(NSString *)identifier type:(ASCredentialServiceIdentifierType)type displayName:(NSString *)displayName {
    self = [super init];
    _identifier = [identifier copy];
    _type = type;
    _displayName = [displayName copy];
    return self;
}
- (instancetype)initWithIdentifier:(NSString *)identifier type:(ASCredentialServiceIdentifierType)type {
    return [self initWithIdentifier:identifier type:type displayName:identifier];
}

- (NSString *)description {
    NSString *type = _type == ASCredentialServiceIdentifierTypeDomain ? @"domain" : _type == ASCredentialServiceIdentifierTypeURL ? @"url" : @"app";
    return [NSString stringWithFormat:@"<%@: %p; type=%@; identifier=%@; displayName=%@>", self.class, self, type, _identifier, _displayName];
}

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASCredentialServiceIdentifier.class, ASCredentialServiceIdentifierFields()); }
- (BOOL)isEqual:(id)object { return HaveSameFields(self, object, ASCredentialServiceIdentifier.class, @[@"identifier", @"type"]); }
- (NSUInteger)hash { return HashFields(self, @[@"identifier", @"type"]); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASCredentialServiceIdentifierFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASCredentialServiceIdentifierFields(), @[]); }
@end

@implementation ASPasswordCredentialIdentity
static Fields ASPasswordCredentialIdentityFields(void) { return @[@"serviceIdentifier", @"user", @"recordIdentifier?", @"rank"]; }

- (instancetype)initWithServiceIdentifier:(ASCredentialServiceIdentifier *)serviceIdentifier user:(NSString *)user recordIdentifier:(NSString *)recordIdentifier {
    self = [super init];
    _serviceIdentifier = serviceIdentifier;
    _user = [user copy];
    _recordIdentifier = [recordIdentifier copy];
    return self;
}
+ (instancetype)identityWithServiceIdentifier:(ASCredentialServiceIdentifier *)serviceIdentifier user:(NSString *)user recordIdentifier:(NSString *)recordIdentifier {
    return [[self alloc] initWithServiceIdentifier:serviceIdentifier user:user recordIdentifier:recordIdentifier];
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; user=%@; serviceIdentifier=%@>", self.class, self, _user, _serviceIdentifier];
}

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasswordCredentialIdentity.class, ASPasswordCredentialIdentityFields()); }
- (BOOL)isEqual:(id)object { return HaveSameFields(self, object, ASPasswordCredentialIdentity.class, ASPasswordCredentialIdentityFields()); }
- (NSUInteger)hash { return HashFields(self, ASPasswordCredentialIdentityFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasswordCredentialIdentityFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasswordCredentialIdentityFields(), @[ASCredentialServiceIdentifier.class]); }
@end

@implementation ASPasskeyCredentialIdentity
static Fields ASPasskeyCredentialIdentityFields(void) { return @[@"relyingPartyIdentifier", @"userName", @"credentialID", @"userHandle", @"recordIdentifier?", @"rank"]; }

- (instancetype)initWithRelyingPartyIdentifier:(NSString *)relyingPartyIdentifier userName:(NSString *)userName credentialID:(NSData *)credentialID userHandle:(NSData *)userHandle recordIdentifier:(NSString *)recordIdentifier {
    self = [super init];
    _relyingPartyIdentifier = [relyingPartyIdentifier copy];
    _userName = [userName copy];
    _credentialID = [credentialID copy];
    _userHandle = [userHandle copy];
    _recordIdentifier = [recordIdentifier copy];
    return self;
}
+ (instancetype)identityWithRelyingPartyIdentifier:(NSString *)relyingPartyIdentifier userName:(NSString *)userName credentialID:(NSData *)credentialID userHandle:(NSData *)userHandle recordIdentifier:(NSString *)recordIdentifier {
    return [[self alloc] initWithRelyingPartyIdentifier:relyingPartyIdentifier userName:userName credentialID:credentialID userHandle:userHandle recordIdentifier:recordIdentifier];
}

- (NSString *)user { return _userName; }
- (ASCredentialServiceIdentifier *)serviceIdentifier {
    return [[ASCredentialServiceIdentifier alloc] initWithIdentifier:_relyingPartyIdentifier type:ASCredentialServiceIdentifierTypeDomain];
}

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasskeyCredentialIdentity.class, ASPasskeyCredentialIdentityFields()); }
- (BOOL)isEqual:(id)object { return HaveSameFields(self, object, ASPasskeyCredentialIdentity.class, ASPasskeyCredentialIdentityFields()); }
- (NSUInteger)hash { return HashFields(self, ASPasskeyCredentialIdentityFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasskeyCredentialIdentityFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasskeyCredentialIdentityFields(), @[]); }
@end

@implementation ASOneTimeCodeCredentialIdentity
static Fields ASOneTimeCodeCredentialIdentityFields(void) { return @[@"serviceIdentifier", @"label", @"recordIdentifier?", @"rank"]; }

@synthesize serviceIdentifier = _serviceIdentifier, recordIdentifier = _recordIdentifier, rank = _rank;

- (instancetype)initWithServiceIdentifier:(ASCredentialServiceIdentifier *)serviceIdentifier label:(NSString *)label recordIdentifier:(NSString *)recordIdentifier {
    self = [super init];
    _serviceIdentifier = [serviceIdentifier copy];
    _label = [label copy];
    _recordIdentifier = [recordIdentifier copy];
    return self;
}

- (NSString *)user { return _label; }

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASOneTimeCodeCredentialIdentity.class, ASOneTimeCodeCredentialIdentityFields()); }
- (BOOL)isEqual:(id)object { return HaveSameFields(self, object, ASOneTimeCodeCredentialIdentity.class, ASOneTimeCodeCredentialIdentityFields()); }
- (NSUInteger)hash { return HashFields(self, ASOneTimeCodeCredentialIdentityFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASOneTimeCodeCredentialIdentityFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASOneTimeCodeCredentialIdentityFields(), @[ASCredentialServiceIdentifier.class]); }
@end
