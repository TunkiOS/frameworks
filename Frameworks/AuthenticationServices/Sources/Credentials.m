// What a sign-in is done with. The archive keys are those Apple's have.
#import <AuthenticationServices/AuthenticationServices.h>
#import "Fields.h"

@implementation ASPasswordCredential
static Fields ASPasswordCredentialFields(void) { return @[@"user=User", @"password=Password"]; }

- (instancetype)initWithUser:(NSString *)user password:(NSString *)password {
    self = [super init];
    _user = [user copy];
    _password = [password copy];
    return self;
}
+ (instancetype)credentialWithUser:(NSString *)user password:(NSString *)password { return [[self alloc] initWithUser:user password:password]; }

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasswordCredential.class, ASPasswordCredentialFields()); }
- (BOOL)isEqual:(id)object { return HaveSameFields(self, object, ASPasswordCredential.class, ASPasswordCredentialFields()); }
- (NSUInteger)hash { return HashFields(self, ASPasswordCredentialFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasswordCredentialFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasswordCredentialFields(), @[]); }
@end

@implementation ASOneTimeCodeCredential
static Fields ASOneTimeCodeCredentialFields(void) { return @[@"code"]; }

- (instancetype)initWithCode:(NSString *)code {
    self = [super init];
    _code = [code copy];
    return self;
}
+ (instancetype)credentialWithCode:(NSString *)code { return [[self alloc] initWithCode:code]; }

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASOneTimeCodeCredential.class, ASOneTimeCodeCredentialFields()); }
- (BOOL)isEqual:(id)object { return HaveSameFields(self, object, ASOneTimeCodeCredential.class, ASOneTimeCodeCredentialFields()); }
- (NSUInteger)hash { return HashFields(self, ASOneTimeCodeCredentialFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASOneTimeCodeCredentialFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASOneTimeCodeCredentialFields(), @[]); }
@end

@implementation ASPasskeyAssertionCredential
static Fields ASPasskeyAssertionCredentialFields(void) { return @[@"userHandle", @"relyingParty", @"signature", @"clientDataHash", @"authenticatorData", @"credentialID", @"extensionOutput?"]; }

- (instancetype)initWithUserHandle:(NSData *)userHandle relyingParty:(NSString *)relyingParty signature:(NSData *)signature clientDataHash:(NSData *)clientDataHash authenticatorData:(NSData *)authenticatorData credentialID:(NSData *)credentialID extensionOutput:(ASPasskeyAssertionCredentialExtensionOutput *)extensionOutput {
    self = [super init];
    _userHandle = [userHandle copy];
    _relyingParty = [relyingParty copy];
    _signature = [signature copy];
    _clientDataHash = [clientDataHash copy];
    _authenticatorData = [authenticatorData copy];
    _credentialID = [credentialID copy];
    _extensionOutput = [extensionOutput copy];
    return self;
}
- (instancetype)initWithUserHandle:(NSData *)userHandle relyingParty:(NSString *)relyingParty signature:(NSData *)signature clientDataHash:(NSData *)clientDataHash authenticatorData:(NSData *)authenticatorData credentialID:(NSData *)credentialID {
    return [self initWithUserHandle:userHandle relyingParty:relyingParty signature:signature clientDataHash:clientDataHash authenticatorData:authenticatorData credentialID:credentialID extensionOutput:nil];
}
+ (instancetype)credentialWithUserHandle:(NSData *)userHandle relyingParty:(NSString *)relyingParty signature:(NSData *)signature clientDataHash:(NSData *)clientDataHash authenticatorData:(NSData *)authenticatorData credentialID:(NSData *)credentialID {
    return [[self alloc] initWithUserHandle:userHandle relyingParty:relyingParty signature:signature clientDataHash:clientDataHash authenticatorData:authenticatorData credentialID:credentialID];
}

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasskeyAssertionCredential.class, ASPasskeyAssertionCredentialFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasskeyAssertionCredentialFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasskeyAssertionCredentialFields(), @[ASPasskeyAssertionCredentialExtensionOutput.class]); }
@end

@implementation ASPasskeyRegistrationCredential
static Fields ASPasskeyRegistrationCredentialFields(void) { return @[@"relyingParty", @"clientDataHash", @"credentialID", @"attestationObject", @"extensionOutput?"]; }

- (instancetype)initWithRelyingParty:(NSString *)relyingParty clientDataHash:(NSData *)clientDataHash credentialID:(NSData *)credentialID attestationObject:(NSData *)attestationObject extensionOutput:(ASPasskeyRegistrationCredentialExtensionOutput *)extensionOutput {
    self = [super init];
    _relyingParty = [relyingParty copy];
    _clientDataHash = [clientDataHash copy];
    _credentialID = [credentialID copy];
    _attestationObject = [attestationObject copy];
    _extensionOutput = [extensionOutput copy];
    return self;
}
- (instancetype)initWithRelyingParty:(NSString *)relyingParty clientDataHash:(NSData *)clientDataHash credentialID:(NSData *)credentialID attestationObject:(NSData *)attestationObject {
    return [self initWithRelyingParty:relyingParty clientDataHash:clientDataHash credentialID:credentialID attestationObject:attestationObject extensionOutput:nil];
}
+ (instancetype)credentialWithRelyingParty:(NSString *)relyingParty clientDataHash:(NSData *)clientDataHash credentialID:(NSData *)credentialID attestationObject:(NSData *)attestationObject {
    return [[self alloc] initWithRelyingParty:relyingParty clientDataHash:clientDataHash credentialID:credentialID attestationObject:attestationObject];
}

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasskeyRegistrationCredential.class, ASPasskeyRegistrationCredentialFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasskeyRegistrationCredentialFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasskeyRegistrationCredentialFields(), @[ASPasskeyRegistrationCredentialExtensionOutput.class]); }
@end
