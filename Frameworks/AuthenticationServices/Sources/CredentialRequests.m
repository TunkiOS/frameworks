// What a provider of credentials is asked for. The archive keys are those Apple's have.
#import <AuthenticationServices/AuthenticationServices.h>
#import "Fields.h"

@implementation ASPasswordCredentialRequest
static Fields ASPasswordCredentialRequestFields(void) { return @[@"credentialIdentity"]; }

@synthesize credentialIdentity = _credentialIdentity;

- (instancetype)initWithCredentialIdentity:(ASPasswordCredentialIdentity *)credentialIdentity {
    self = [super init];
    _credentialIdentity = [credentialIdentity copy];
    return self;
}
+ (instancetype)requestWithCredentialIdentity:(ASPasswordCredentialIdentity *)credentialIdentity { return [[self alloc] initWithCredentialIdentity:credentialIdentity]; }

- (ASCredentialRequestType)type { return ASCredentialRequestTypePassword; }

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasswordCredentialRequest.class, ASPasswordCredentialRequestFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasswordCredentialRequestFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasswordCredentialRequestFields(), @[ASPasswordCredentialIdentity.class]); }
@end

@implementation ASOneTimeCodeCredentialRequest
static Fields ASOneTimeCodeCredentialRequestFields(void) { return @[@"credentialIdentity"]; }

@synthesize credentialIdentity = _credentialIdentity;

- (instancetype)initWithCredentialIdentity:(ASOneTimeCodeCredentialIdentity *)credentialIdentity {
    self = [super init];
    _credentialIdentity = [credentialIdentity copy];
    return self;
}

- (ASCredentialRequestType)type { return ASCredentialRequestTypeOneTimeCode; }

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASOneTimeCodeCredentialRequest.class, ASOneTimeCodeCredentialRequestFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASOneTimeCodeCredentialRequestFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASOneTimeCodeCredentialRequestFields(), @[ASOneTimeCodeCredentialIdentity.class]); }
@end

@implementation ASPasskeyCredentialRequest
static Fields ASPasskeyCredentialRequestFields(void) { return @[@"credentialIdentity", @"type=credentialType", @"clientDataHash", @"userVerificationPreference", @"supportedAlgorithms", @"excludedCredentials?", @"assertionExtensionInput?", @"registrationExtensionInput?"]; }

@synthesize credentialIdentity = _credentialIdentity, type = _type;

- (instancetype)initWithIdentity:(ASPasskeyCredentialIdentity *)identity type:(ASCredentialRequestType)type clientDataHash:(NSData *)clientDataHash userVerificationPreference:(NSString *)preference supportedAlgorithms:(NSArray<NSNumber *> *)supportedAlgorithms {
    self = [super init];
    _credentialIdentity = [identity copy];
    _type = type;
    _clientDataHash = [clientDataHash copy];
    _userVerificationPreference = [preference copy];
    _supportedAlgorithms = [supportedAlgorithms copy];
    return self;
}
- (instancetype)initWithCredentialIdentity:(ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(NSData *)clientDataHash userVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(NSArray<NSNumber *> *)supportedAlgorithms {
    return [self initWithIdentity:credentialIdentity type:ASCredentialRequestTypePasskeyAssertion clientDataHash:clientDataHash userVerificationPreference:userVerificationPreference supportedAlgorithms:supportedAlgorithms];
}
- (instancetype)initWithCredentialIdentity:(ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(NSData *)clientDataHash userVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(NSArray<NSNumber *> *)supportedAlgorithms assertionExtensionInput:(ASPasskeyAssertionCredentialExtensionInput *)assertionExtensionInput {
    self = [self initWithIdentity:credentialIdentity type:ASCredentialRequestTypePasskeyAssertion clientDataHash:clientDataHash userVerificationPreference:userVerificationPreference supportedAlgorithms:supportedAlgorithms];
    _assertionExtensionInput = assertionExtensionInput;
    return self;
}
- (instancetype)initWithCredentialIdentity:(ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(NSData *)clientDataHash userVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(NSArray<NSNumber *> *)supportedAlgorithms registrationExtensionInput:(ASPasskeyRegistrationCredentialExtensionInput *)registrationExtensionInput {
    self = [self initWithIdentity:credentialIdentity type:ASCredentialRequestTypePasskeyRegistration clientDataHash:clientDataHash userVerificationPreference:userVerificationPreference supportedAlgorithms:supportedAlgorithms];
    _registrationExtensionInput = registrationExtensionInput;
    return self;
}
+ (instancetype)requestWithCredentialIdentity:(ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(NSData *)clientDataHash userVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(NSArray<NSNumber *> *)supportedAlgorithms {
    return [[self alloc] initWithCredentialIdentity:credentialIdentity clientDataHash:clientDataHash userVerificationPreference:userVerificationPreference supportedAlgorithms:supportedAlgorithms];
}

- (id)copyWithZone:(NSZone *)zone { return CopyFields(self, ASPasskeyCredentialRequest.class, ASPasskeyCredentialRequestFields()); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { EncodeFields(self, coder, ASPasskeyCredentialRequestFields()); }
- (instancetype)initWithCoder:(NSCoder *)coder { return DecodeFields([super init], coder, ASPasskeyCredentialRequestFields(), @[ASPasskeyCredentialIdentity.class, ASPasskeyAssertionCredentialExtensionInput.class, ASPasskeyRegistrationCredentialExtensionInput.class, ASAuthorizationPlatformPublicKeyCredentialDescriptor.class]); }
@end
