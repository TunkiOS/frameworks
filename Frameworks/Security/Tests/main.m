// Tests the C interface of Security. All but the last group hold for the system's framework too, where the values were observed on
// macOS 27.0. They only use memory. The tests of the keychain never run with the system's framework, and use a home folder of their own.
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <TargetConditionals.h>
#import <dlfcn.h>
#if TARGET_OS_OSX
#import <Security/AuthSession.h>
#import <Security/CMSDecoder.h>
#import <Security/SecureTransport.h>
#endif
#import "Samples.h"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int failures, checks;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAILED line %d: %s\n", __LINE__, #condition); } } while (0)
#define GIVES(expression, expected) do { checks++; long given = (long)(expression); if (given != (long)(expected)) { failures++; \
    printf("FAILED line %d: %s gives %ld\n", __LINE__, #expression, given); } } while (0)
#define OBJECT(expression) ((__bridge id)(expression))
#define KEY(name) ((__bridge NSString *)(name))

static NSData *Bytes(NSString *text) { return [[NSData alloc] initWithBase64EncodedString:text options:0]; }
static NSData *Text(NSString *text) { return [text dataUsingEncoding:NSUTF8StringEncoding]; }
static id Certificate(NSString *text) { return CFBridgingRelease(SecCertificateCreateWithData(NULL, (__bridge CFDataRef)Bytes(text))); }
static SecKeyRef NewKey(CFStringRef type, int bits, CFErrorRef *error) {
    return SecKeyCreateRandomKey((__bridge CFDictionaryRef)@{KEY(kSecAttrKeyType): OBJECT(type), KEY(kSecAttrKeySizeInBits): @(bits)}, error);
}
/// The number of an error, which is released.
static long Code(CFErrorRef error) {
    NSError *object = CFBridgingRelease(error);
    CHECK(!object || [object.domain isEqual:NSOSStatusErrorDomain]);
    return object.code;
}

// MARK: keys

static void TestKeys(void) {
    CFErrorRef error = NULL;
    NSData *text = Text(@"some text");
    for (NSNumber *size in @[@256, @384, @521]) {
        int bits = size.intValue;
        SecKeyRef key = NewKey(kSecAttrKeyTypeECSECPrimeRandom, bits, &error);
        CHECK(key && !error);
        if (!key) continue;
        SecKeyRef public = SecKeyCopyPublicKey(key);
        GIVES(CFGetTypeID(key), SecKeyGetTypeID());
#if TARGET_OS_OSX
        GIVES(SecKeyGetBlockSize(key), bits == 256 ? 72 : bits == 384 ? 104 : 141);
        GIVES(SecKeyGetBlockSize(public), SecKeyGetBlockSize(key));
#endif
        NSData *whole = CFBridgingRelease(SecKeyCopyExternalRepresentation(key, NULL)), *half = CFBridgingRelease(SecKeyCopyExternalRepresentation(public, NULL));
        int length = (bits + 7) / 8;
        CHECK(whole.length == 3 * length + 1 && half.length == 2 * length + 1 && [[whole subdataWithRange:NSMakeRange(0, half.length)] isEqual:half]);
        NSData *signature = CFBridgingRelease(SecKeyCreateSignature(key, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)text, &error));
        CHECK(signature && SecKeyVerifySignature(public, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)text, (__bridge CFDataRef)signature, NULL));
        CHECK(!SecKeyVerifySignature(public, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)Text(@"other text"), (__bridge CFDataRef)signature, &error));
        GIVES(Code(error), -67808);
        error = NULL;
        CHECK(!SecKeyVerifySignature(public, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)text, (__bridge CFDataRef)text, &error));
        GIVES(Code(error), -67688);
        error = NULL;
        CHECK(!SecKeyCreateSignature(key, kSecKeyAlgorithmECDSASignatureDigestX962SHA256, (__bridge CFDataRef)text, &error));
        GIVES(Code(error), errSecParam);
        error = NULL;

        SecKeyRef copy = SecKeyCreateWithData((__bridge CFDataRef)whole, (__bridge CFDictionaryRef)@{KEY(kSecAttrKeyType): OBJECT(kSecAttrKeyTypeECSECPrimeRandom),
            KEY(kSecAttrKeyClass): OBJECT(kSecAttrKeyClassPrivate)}, NULL);
        CHECK(copy && [CFBridgingRelease(SecKeyCopyExternalRepresentation(copy, NULL)) isEqual:whole]);
        if (copy) { GIVES(SecKeyGetBlockSize(copy), length); CFRelease(copy); }

        SecKeyRef other = NewKey(kSecAttrKeyTypeECSECPrimeRandom, bits, NULL), otherPublic = SecKeyCopyPublicKey(other);
        NSData *one = CFBridgingRelease(SecKeyCopyKeyExchangeResult(key, kSecKeyAlgorithmECDHKeyExchangeStandard, otherPublic, (__bridge CFDictionaryRef)@{}, NULL));
        NSData *two = CFBridgingRelease(SecKeyCopyKeyExchangeResult(other, kSecKeyAlgorithmECDHKeyExchangeStandard, public, (__bridge CFDictionaryRef)@{}, NULL));
        CHECK(one.length == length && [one isEqual:two]);
        NSData *made = CFBridgingRelease(SecKeyCopyKeyExchangeResult(key, kSecKeyAlgorithmECDHKeyExchangeStandardX963SHA256, otherPublic,
            (__bridge CFDictionaryRef)@{KEY(kSecKeyKeyExchangeParameterRequestedSize): @20, KEY(kSecKeyKeyExchangeParameterSharedInfo): text}, NULL));
        CHECK(made.length == 20);

        NSData *cipher = CFBridgingRelease(SecKeyCreateEncryptedData(public, kSecKeyAlgorithmECIESEncryptionStandardVariableIVX963SHA256AESGCM, (__bridge CFDataRef)text, NULL));
        CHECK(cipher.length == half.length + text.length + 16);
        CHECK([CFBridgingRelease(SecKeyCreateDecryptedData(key, kSecKeyAlgorithmECIESEncryptionStandardVariableIVX963SHA256AESGCM, (__bridge CFDataRef)cipher, NULL)) isEqual:text]);
        for (id object in @[(__bridge_transfer id)key, (__bridge_transfer id)public, (__bridge_transfer id)other, (__bridge_transfer id)otherPublic]) (void)object;
    }

    SecKeyRef key = NewKey(kSecAttrKeyTypeRSA, 2048, NULL), public = SecKeyCopyPublicKey(key);
    GIVES(SecKeyGetBlockSize(key), 256);
    NSDictionary *attributes = CFBridgingRelease(SecKeyCopyAttributes(key));
    CHECK([[attributes[KEY(kSecAttrKeyClass)] description] isEqual:KEY(kSecAttrKeyClassPrivate)] && [[attributes[KEY(kSecAttrKeyType)] description] isEqual:KEY(kSecAttrKeyTypeRSA)]);
    CHECK([attributes[KEY(kSecAttrKeySizeInBits)] intValue] == 2048 && [attributes[KEY(kSecAttrApplicationLabel)] length] == 20);
    for (id name in @[KEY(kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA256), KEY(kSecKeyAlgorithmRSASignatureMessagePSSSHA512)]) {
        SecKeyAlgorithm algorithm = (__bridge SecKeyAlgorithm)name;
        CHECK(SecKeyIsAlgorithmSupported(key, kSecKeyOperationTypeSign, algorithm));
        NSData *signature = CFBridgingRelease(SecKeyCreateSignature(key, algorithm, (__bridge CFDataRef)text, NULL));
        CHECK(signature.length == 256 && SecKeyVerifySignature(public, algorithm, (__bridge CFDataRef)text, (__bridge CFDataRef)signature, NULL));
    }
    for (id name in @[KEY(kSecKeyAlgorithmRSAEncryptionPKCS1), KEY(kSecKeyAlgorithmRSAEncryptionOAEPSHA256)]) {
        SecKeyAlgorithm algorithm = (__bridge SecKeyAlgorithm)name;
        NSData *cipher = CFBridgingRelease(SecKeyCreateEncryptedData(public, algorithm, (__bridge CFDataRef)text, NULL));
        CHECK(cipher.length == 256 && [CFBridgingRelease(SecKeyCreateDecryptedData(key, algorithm, (__bridge CFDataRef)cipher, NULL)) isEqual:text]);
    }
    CHECK(!SecKeyIsAlgorithmSupported(key, kSecKeyOperationTypeSign, kSecKeyAlgorithmECDSASignatureMessageX962SHA256));
    CHECK(!SecKeyCreateEncryptedData(public, kSecKeyAlgorithmRSAEncryptionPKCS1, (__bridge CFDataRef)[NSMutableData dataWithLength:300], &error));
    GIVES(Code(error), errSecParam);
    CFRelease(key);
    CFRelease(public);

    struct { CFStringRef type; int bits; long code; } bad[] = {{kSecAttrKeyTypeRSA, 512, -50}, {kSecAttrKeyTypeRSA, 1025, -50}, {kSecAttrKeyTypeRSA, 16384, -50},
        {kSecAttrKeyTypeECSECPrimeRandom, 100, -50}, {CFSTR("9"), 256, -4}};
    for (int i = 0; i < 5; i++) {
        error = NULL;
        CHECK(!NewKey(bad[i].type, bad[i].bits, &error));
        GIVES(Code(error), bad[i].code);
    }
    error = NULL;
    CHECK(!SecKeyCreateWithData((__bridge CFDataRef)text, (__bridge CFDictionaryRef)@{KEY(kSecAttrKeyType): OBJECT(kSecAttrKeyTypeRSA),
        KEY(kSecAttrKeyClass): OBJECT(kSecAttrKeyClassPublic)}, &error));
    GIVES(Code(error), errSecParam);
    unsigned char random[32] = {0}, zero[32] = {0};
    GIVES(SecRandomCopyBytes(kSecRandomDefault, 32, random), 0);
    CHECK(memcmp(random, zero, 32));
}

// MARK: certificates

static void TestCertificates(void) {
    id leaf = Certificate(Leaf);
    SecCertificateRef certificate = (__bridge SecCertificateRef)leaf;
    GIVES(CFGetTypeID(certificate), SecCertificateGetTypeID());
    CHECK([leaf isEqual:Certificate(Leaf)] && ![leaf isEqual:Certificate(Issuer)]);
    CHECK([CFBridgingRelease(SecCertificateCopyData(certificate)) isEqual:Bytes(Leaf)]);
    CHECK([CFBridgingRelease(SecCertificateCopySubjectSummary(certificate)) isEqual:@"www.example.com"]);
    CFStringRef name = NULL;
    GIVES(SecCertificateCopyCommonName(certificate, &name), 0);
    CHECK([CFBridgingRelease(name) isEqual:@"www.example.com"]);
    const unsigned char serial[] = {0x12, 0x34, 0x56, 0x78, 0x90, 0xab};
    CHECK([CFBridgingRelease(SecCertificateCopySerialNumberData(certificate, NULL)) isEqual:[NSData dataWithBytes:serial length:6]]);
    CHECK([CFBridgingRelease(SecCertificateCopyNormalizedIssuerSequence(certificate))
        isEqual:CFBridgingRelease(SecCertificateCopyNormalizedSubjectSequence((__bridge SecCertificateRef)Certificate(Issuer)))]);
    SecKeyRef key = SecCertificateCopyKey(certificate);
    CHECK(key && SecKeyGetBlockSize(key) == 32);
    if (key) CFRelease(key);
    CHECK(!SecCertificateCreateWithData(NULL, (__bridge CFDataRef)Text(@"abc")));
    // QUIRK: what follows a certificate is left out, on macOS 27.0.
    NSMutableData *longer = [Bytes(Leaf) mutableCopy];
    [longer appendBytes:"x" length:1];
    CHECK([CFBridgingRelease(SecCertificateCreateWithData(NULL, (__bridge CFDataRef)longer)) isEqual:leaf]);
#if TARGET_OS_OSX
    NSDictionary *values = CFBridgingRelease(SecCertificateCopyValues(certificate, (__bridge CFArrayRef)@[KEY(kSecOIDX509V1SerialNumber)], NULL));
    CHECK(values.count == 1 && values[KEY(kSecOIDX509V1SerialNumber)][KEY(kSecPropertyKeyValue)] != nil);
#endif
}

// MARK: trust

static SecTrustRef NewTrust(NSArray *certificates, id policy, NSArray *anchors) {
    SecTrustRef trust = NULL;
    GIVES(SecTrustCreateWithCertificates((__bridge CFArrayRef)certificates, (__bridge CFTypeRef)policy, &trust), 0);
    SecTrustSetAnchorCertificates(trust, (__bridge CFArrayRef)anchors);
    SecTrustSetNetworkFetchAllowed(trust, false);
    SecTrustSetVerifyDate(trust, (__bridge CFDateRef)[NSDate dateWithTimeIntervalSince1970:1798000000]);
    return trust;
}

/// What an evaluation says, or 0. The trust is released.
static long Evaluate(NSArray *certificates, id policy, NSArray *anchors) {
    SecTrustRef trust = NewTrust(certificates, policy, anchors);
    CFErrorRef error = NULL;
    bool isTrusted = SecTrustEvaluateWithError(trust, &error);
    CHECK(isTrusted == !error);
    SecTrustResultType result = 0;
    GIVES(SecTrustGetTrustResult(trust, &result), 0);
    GIVES(result, isTrusted ? kSecTrustResultUnspecified : kSecTrustResultRecoverableTrustFailure);
    CFRelease(trust);
    return Code(error);
}

static void TestTrust(void) {
    id leaf = Certificate(Leaf), issuer = Certificate(Issuer), root = Certificate(Root), expired = Certificate(Expired);
    id server = CFBridgingRelease(SecPolicyCreateSSL(true, CFSTR("www.example.com"))), basic = CFBridgingRelease(SecPolicyCreateBasicX509());
    id other = CFBridgingRelease(SecPolicyCreateSSL(true, CFSTR("www.example.org")));
    GIVES(CFGetTypeID((__bridge CFTypeRef)server), SecPolicyGetTypeID());
    GIVES(Evaluate(@[leaf, issuer], server, @[root]), 0);
    GIVES(Evaluate(@[leaf, issuer], basic, @[root]), 0);
    GIVES(Evaluate(@[leaf, issuer], other, @[root]), -67602);
    GIVES(Evaluate(@[expired, issuer], server, @[root]), -67818);
    GIVES(Evaluate(@[leaf], server, @[root]), -25318);
    GIVES(Evaluate(@[leaf, issuer, root], server, @[]), -67843);

    SecTrustRef trust = NewTrust(@[expired, issuer], server, @[root]);
    GIVES(CFGetTypeID(trust), SecTrustGetTypeID());
    GIVES(SecTrustGetCertificateCount(trust), 3);
    NSArray *chain = CFBridgingRelease(SecTrustCopyCertificateChain(trust));
    CHECK([chain isEqual:(@[expired, issuer, root])]);
    NSDictionary *result = CFBridgingRelease(SecTrustCopyResult(trust));
    CHECK([result[KEY(kSecTrustResultValue)] intValue] == 5 && [result[KEY(kSecTrustEvaluationDate)] isKindOfClass:NSDate.class]);
    CFDataRef exceptions = SecTrustCopyExceptions(trust);
    CHECK(exceptions && SecTrustSetExceptions(trust, exceptions) && SecTrustEvaluateWithError(trust, NULL));
    SecTrustResultType kind = 0;
    SecTrustGetTrustResult(trust, &kind);
    GIVES(kind, kSecTrustResultProceed);
    // What the function says about exceptions of no use is not the same for every trust. None is trusted for them.
    SecTrustSetExceptions(trust, (__bridge CFDataRef)Text(@"x"));
    CHECK(!SecTrustEvaluateWithError(trust, NULL));
    SecTrustSetExceptions(trust, NULL);
    CHECK(!SecTrustEvaluateWithError(trust, NULL));
    if (exceptions) CFRelease(exceptions);
    CFRelease(trust);

    trust = NULL;
    GIVES(SecTrustCreateWithCertificates((__bridge CFArrayRef)@[], (__bridge CFTypeRef)server, &trust), errSecParam);
    GIVES(SecTrustCreateWithCertificates((__bridge CFArrayRef)@[@"x"], (__bridge CFTypeRef)server, &trust), errSecParam);
    NSDictionary *properties = CFBridgingRelease(SecPolicyCopyProperties((__bridge SecPolicyRef)server));
    CHECK([properties[KEY(kSecPolicyOid)] isEqual:KEY(kSecPolicyAppleSSL)] && [properties[KEY(kSecPolicyName)] isEqual:@"www.example.com"]);
    CHECK(!SecPolicyCreateRevocation(0));
}

// MARK: files of identities

static void TestIdentities(void) {
    CFArrayRef items = NULL;
    NSMutableDictionary *options = [@{KEY(kSecImportExportPassphrase): @"wrong"} mutableCopy];
#if TARGET_OS_OSX
    options[KEY(kSecImportToMemoryOnly)] = @YES;
#endif
    GIVES(SecPKCS12Import((__bridge CFDataRef)Bytes(IdentityFile), (__bridge CFDictionaryRef)options, &items), errSecAuthFailed);
    options[KEY(kSecImportExportPassphrase)] = @"secret";
    GIVES(SecPKCS12Import((__bridge CFDataRef)Bytes(IdentityFile), (__bridge CFDictionaryRef)options, &items), 0);
    NSArray *all = CFBridgingRelease(items);
    CHECK(all.count == 1);
    if (all.count != 1) return;
    SecIdentityRef identity = (__bridge SecIdentityRef)all[0][KEY(kSecImportItemIdentity)];
    GIVES(CFGetTypeID(identity), SecIdentityGetTypeID());
    CHECK([all[0][KEY(kSecImportItemCertChain)] count] == 2 && all[0][KEY(kSecImportItemTrust)]);
    SecCertificateRef certificate = NULL;
    SecKeyRef key = NULL;
    GIVES(SecIdentityCopyCertificate(identity, &certificate), 0);
    GIVES(SecIdentityCopyPrivateKey(identity, &key), 0);
    CHECK(certificate && key);
    NSData *text = Text(@"text");
    SecKeyRef public = SecCertificateCopyKey(certificate);
    NSData *signature = CFBridgingRelease(SecKeyCreateSignature(key, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)text, NULL));
    CHECK(signature && SecKeyVerifySignature(public, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)text, (__bridge CFDataRef)signature, NULL));

    // The objects for Network.
    sec_identity_t wrapped = sec_identity_create(identity);
    SecIdentityRef copied = sec_identity_copy_ref(wrapped);
    CHECK(copied == identity && !sec_identity_copy_certificates_ref(wrapped));
    wrapped = sec_identity_create_with_certificates(identity, (__bridge CFArrayRef)@[(__bridge id)certificate]);
    CHECK([CFBridgingRelease(sec_identity_copy_certificates_ref(wrapped)) count] == 1);
    __block int count = 0;
    CHECK(sec_identity_access_certificates(wrapped, ^(sec_certificate_t each) { count++; }) && count == 1);
    sec_certificate_t wrappedCertificate = sec_certificate_create(certificate);
    SecCertificateRef same = sec_certificate_copy_ref(wrappedCertificate);
    CHECK(same == certificate);
    for (id object in @[(__bridge_transfer id)certificate, (__bridge_transfer id)key, (__bridge_transfer id)public, (__bridge_transfer id)copied, (__bridge_transfer id)same]) (void)object;
}

// MARK: options

static void TestOptions(void) {
    GIVES(sec_protocol_options_get_default_min_tls_protocol_version(), tls_protocol_version_TLSv12);
    GIVES(sec_protocol_options_get_default_max_tls_protocol_version(), tls_protocol_version_TLSv13);
    GIVES(sec_protocol_options_get_default_min_dtls_protocol_version(), tls_protocol_version_DTLSv12);
    GIVES(sec_protocol_options_get_default_max_dtls_protocol_version(), tls_protocol_version_DTLSv12);
}

// MARK: access

static void TestAccess(void) {
    CFErrorRef error = NULL;
    SecAccessControlRef control = SecAccessControlCreateWithFlags(NULL, kSecAttrAccessibleWhenUnlocked, kSecAccessControlUserPresence, &error);
    CHECK(control && !error);
    if (control) { GIVES(CFGetTypeID(control), SecAccessControlGetTypeID()); CFRelease(control); }
    CHECK(!SecAccessControlCreateWithFlags(NULL, CFSTR("nothing"), 0, &error));
    GIVES(Code(error), errSecParam);
    error = NULL;
    CHECK(!SecAccessControlCreateWithFlags(NULL, kSecAttrAccessibleWhenUnlocked, kSecAccessControlUserPresence | kSecAccessControlDevicePasscode, &error));
    GIVES(Code(error), errSecParam);
#if TARGET_OS_OSX
    SecAccessRef access = NULL;
    GIVES(SecAccessCreate(CFSTR("Name"), NULL, &access), 0);
    if (access) CFRelease(access);
    SecTrustedApplicationRef application = NULL;
    GIVES(SecTrustedApplicationCreateFromPath("/nowhere", &application), 100002);
    GIVES(SecTrustedApplicationCreateFromPath("/bin/ls", &application), 0);
    CFDataRef data = NULL;
    GIVES(SecTrustedApplicationCopyData(application, &data), 0);
    CHECK([CFBridgingRelease(data) isEqual:[NSData dataWithBytes:"/bin/ls" length:8]]);
    if (application) CFRelease(application);
#endif
}

#if TARGET_OS_OSX
// MARK: requirements

static void TestCode(void) {
    SecRequirementRef requirement = NULL, copy = NULL;
    CFStringRef text = NULL;
    CFDataRef data = NULL;
    GIVES(SecRequirementCreateWithString(CFSTR("identifier \"com.example.app\" and ! ! always"), 0, &requirement), 0);
    GIVES(SecRequirementCopyString(requirement, 0, &text), 0);
    CHECK([CFBridgingRelease(text) isEqual:@"identifier \"com.example.app\" and ! ! always"]);
    GIVES(SecRequirementCopyData(requirement, 0, &data), 0);
    GIVES(SecRequirementCreateWithData(data, 0, &copy), 0);
    GIVES(SecRequirementCopyString(copy, 0, &text), 0);
    CHECK([CFBridgingRelease(text) hasPrefix:@"identifier"]);
    CFErrorRef error = NULL;
    SecRequirementRef none = NULL;
    GIVES(SecRequirementCreateWithStringAndErrors(CFSTR("identifier and"), 0, &error, &none), errSecCSReqInvalid);
    GIVES(Code(error), errSecCSReqInvalid);
    GIVES(SecRequirementCreateWithData((__bridge CFDataRef)Text(@"junk"), 0, &none), errSecCSReqInvalid);
    for (id object in @[(__bridge_transfer id)requirement, (__bridge_transfer id)copy, (__bridge_transfer id)data]) (void)object;

    SecStaticCodeRef code = NULL;
    GIVES(SecStaticCodeCreateWithPath((__bridge CFURLRef)[NSURL fileURLWithPath:@"/nowhere"], 0, &code), errSecCSStaticCodeNotFound);
    SecTaskRef task = SecTaskCreateFromSelf(NULL);
    CHECK([CFBridgingRelease(SecTaskCopySigningIdentifier(task, NULL)) isEqual:NSProcessInfo.processInfo.processName]);
    CHECK(!SecTaskCopyValueForEntitlement(task, CFSTR("com.apple.security.app-sandbox"), NULL));
    CFRelease(task);
    AuthorizationRef nothing = NULL;
    GIVES(AuthorizationFree(nothing, 0), errAuthorizationInvalidRef);
}

// MARK: messages

static CMSDecoderRef NewDecoder(NSString *message) {
    CMSDecoderRef decoder = NULL;
    GIVES(CMSDecoderCreate(&decoder), 0);
    NSData *data = Bytes(message);
    // In two parts.
    GIVES(CMSDecoderUpdateMessage(decoder, data.bytes, 100), 0);
    GIVES(CMSDecoderUpdateMessage(decoder, (const char *)data.bytes + 100, data.length - 100), 0);
    size_t count = 0;
    GIVES(CMSDecoderGetNumSigners(decoder, &count), errSecParam);
    GIVES(CMSDecoderFinalizeMessage(decoder), 0);
    GIVES(CMSDecoderGetNumSigners(decoder, &count), 0);
    GIVES(count, 1);
    return decoder;
}

static void TestMessages(void) {
    id basic = CFBridgingRelease(SecPolicyCreateBasicX509());
    CMSDecoderRef decoder = NewDecoder(SignedMessage);
    CFDataRef content = NULL;
    GIVES(CMSDecoderCopyContent(decoder, &content), 0);
    CHECK([CFBridgingRelease(content) isEqual:Text(@"signed content")]);
    CMSSignerStatus status = 77;
    SecTrustRef trust = NULL;
    OSStatus result = 77;
    GIVES(CMSDecoderCopySignerStatus(decoder, 0, (__bridge CFTypeRef)basic, false, &status, &trust, &result), 0);
    CHECK(status == kCMSSignerValid && trust && result == 0);
    if (trust) CFRelease(trust);
    GIVES(CMSDecoderCopySignerStatus(decoder, 1, (__bridge CFTypeRef)basic, false, &status, &trust, &result), 0);
    GIVES(status, kCMSSignerInvalidIndex);
    GIVES(CMSDecoderCopySignerStatus(decoder, 0, (__bridge CFTypeRef)basic, true, &status, &trust, &result), 0);
    CHECK(status == kCMSSignerInvalidCert && result == -2147409622);
    SecCertificateRef certificate = NULL;
    GIVES(CMSDecoderCopySignerCert(decoder, 0, &certificate), 0);
    CHECK(certificate);
    CFAbsoluteTime time = 0;
    GIVES(CMSDecoderCopySignerSigningTime(decoder, 0, &time), 0);
    CHECK(time > 0);
    CFRelease(decoder);

    decoder = NewDecoder(DetachedMessage);
    GIVES(CMSDecoderCopySignerStatus(decoder, 0, (__bridge CFTypeRef)basic, false, &status, &trust, &result), 0);
    GIVES(status, kCMSSignerNeedsDetachedContent);
    GIVES(CMSDecoderSetDetachedContent(decoder, (__bridge CFDataRef)Text(@"signed content")), 0);
    GIVES(CMSDecoderCopySignerStatus(decoder, 0, (__bridge CFTypeRef)basic, false, &status, &trust, &result), 0);
    GIVES(status, kCMSSignerValid);
    GIVES(CMSDecoderCopySignerSigningTime(decoder, 0, &time), -67894);
    CFRelease(decoder);

    CMSDecoderCreate(&decoder);
    GIVES(CMSDecoderFinalizeMessage(decoder), errSecParam);
    GIVES(CMSDecoderUpdateMessage(decoder, "signed content", 14), errSecUnknownFormat);
    CFRelease(decoder);
}

// MARK: connections

static void TestConnections(void) {
    SSLContextRef context = SSLCreateContext(NULL, kSSLClientSide, kSSLStreamType);
    GIVES(CFGetTypeID(context), SSLContextGetTypeID());
    SSLSessionState state = 9;
    SSLProtocol version = 99;
    GIVES(SSLGetSessionState(context, &state), 0);
    GIVES(state, kSSLIdle);
    SSLGetProtocolVersionMin(context, &version);
    GIVES(version, kTLSProtocol1);
    SSLGetProtocolVersionMax(context, &version);
    GIVES(version, kTLSProtocol12);
    GIVES(SSLSetProtocolVersionMin(context, kSSLProtocol2), errSSLIllegalParam);
    GIVES(SSLSetProtocolVersionMin(context, kTLSProtocol13), errSSLIllegalParam);
    GIVES(SSLSetProtocolVersionMax(context, kTLSProtocol1), 0);
    size_t count = 0;
    SSLCipherSuite ciphers[100];
    GIVES(SSLGetNumberEnabledCiphers(context, &count), 0);
    GIVES(count, 21);
    GIVES(SSLGetEnabledCiphers(context, ciphers, &count), 0);
    CHECK(ciphers[0] == TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384 && ciphers[20] == TLS_RSA_WITH_3DES_EDE_CBC_SHA);
    GIVES(SSLGetNegotiatedCipher(context, ciphers), -909);
    GIVES(SSLSetPeerDomainName(context, "abc", 3), 0);
    char name[8] = {0};
    size_t length = 8;
    GIVES(SSLGetPeerDomainName(context, name, &length), 0);
    CHECK(length == 3 && !strcmp(name, "abc"));
    length = 1;
    GIVES(SSLGetPeerDomainName(context, name, &length), errSSLBufferOverflow);
    for (int option = 0; option < 11; option++) {
        Boolean isOn = 9;
        OSStatus status = SSLGetSessionOption(context, option, &isOn);
        BOOL canBeRead = option < 6 || option == 7;
        CHECK(status == (canBeRead ? 0 : errSecParam) && (!canBeRead || isOn == (option == 4)));
    }
    GIVES(SSLSetSessionOption(context, 99, true), errSecParam);
    CFArrayRef protocols = NULL;
    GIVES(SSLCopyALPNProtocols(context, &protocols), errSecParam);
    GIVES(SSLSetALPNProtocols(context, (__bridge CFArrayRef)@[@"h2"]), 0);
    CFRelease(context);
}
#endif

// MARK: the keychain, and what else is ours

static void TestItems(void) {
    NSDictionary *item = @{KEY(kSecClass): KEY(kSecClassGenericPassword), KEY(kSecAttrService): @"service", KEY(kSecAttrAccount): @"account"};
    NSMutableDictionary *whole = [item mutableCopy], *query = [item mutableCopy];
    whole[KEY(kSecValueData)] = Text(@"password");
    CFTypeRef result = NULL;
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)item, NULL), errSecItemNotFound);
    GIVES(SecItemAdd((__bridge CFDictionaryRef)whole, NULL), 0);
    GIVES(SecItemAdd((__bridge CFDictionaryRef)whole, NULL), errSecDuplicateItem);
    query[KEY(kSecReturnData)] = @YES;
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)query, &result), 0);
    CHECK([CFBridgingRelease(result) isEqual:Text(@"password")]);
    query[KEY(kSecReturnAttributes)] = @YES;
    query[KEY(kSecMatchLimit)] = KEY(kSecMatchLimitAll);
    result = NULL;
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)query, &result), 0);
    NSArray *all = CFBridgingRelease(result);
    CHECK([all isKindOfClass:NSArray.class] && all.count == 1 && [all[0][KEY(kSecAttrAccount)] isEqual:@"account"] && [all[0][KEY(kSecValueData)] isEqual:Text(@"password")]);
    GIVES(SecItemUpdate((__bridge CFDictionaryRef)item, (__bridge CFDictionaryRef)@{KEY(kSecValueData): Text(@"new")}), 0);

    // Keys and certificates, and the identity that they are together.
    CFArrayRef items = NULL;
    NSMutableDictionary *options = [@{KEY(kSecImportExportPassphrase): @"secret"} mutableCopy];
#if TARGET_OS_OSX
    options[KEY(kSecImportToMemoryOnly)] = @YES;
#endif
    SecPKCS12Import((__bridge CFDataRef)Bytes(IdentityFile), (__bridge CFDictionaryRef)options, &items);
    NSArray *imported = CFBridgingRelease(items);
    SecIdentityRef identity = (__bridge SecIdentityRef)imported.firstObject[KEY(kSecImportItemIdentity)];
    NSDictionary *anyIdentity = @{KEY(kSecClass): KEY(kSecClassIdentity), KEY(kSecReturnRef): @YES};
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)anyIdentity, &result), errSecItemNotFound);
    GIVES(SecItemAdd((__bridge CFDictionaryRef)@{KEY(kSecValueRef): (__bridge id)identity}, NULL), 0);
    result = NULL;
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)anyIdentity, &result), 0);
    CHECK(result && CFGetTypeID(result) == SecIdentityGetTypeID());
    if (result) CFRelease(result);
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)@{KEY(kSecClass): KEY(kSecClassCertificate)}, NULL), 0);

    // An item that needs the user is refused, as nobody can be asked.
    id control = CFBridgingRelease(SecAccessControlCreateWithFlags(NULL, kSecAttrAccessibleWhenUnlocked, kSecAccessControlUserPresence, NULL));
    NSMutableDictionary *guarded = [whole mutableCopy];
    guarded[KEY(kSecAttrAccount)] = @"guarded";
    guarded[KEY(kSecAttrAccessControl)] = control;
    GIVES(SecItemAdd((__bridge CFDictionaryRef)guarded, NULL), errSecAuthFailed);

    NSString *file = [NSHomeDirectory() stringByAppendingPathComponent:@"Library/Keychains/Items.json"];
    GIVES([[NSFileManager.defaultManager attributesOfItemAtPath:file error:NULL] filePosixPermissions], 0600);
#if TARGET_OS_OSX
    // The older interface sees the same items.
    UInt32 length = 0;
    void *data = NULL;
    SecKeychainItemRef reference = NULL;
    GIVES(SecKeychainFindGenericPassword(NULL, 7, "service", 7, "account", &length, &data, &reference), 0);
    CHECK(length == 3 && data && !memcmp(data, "new", 3));
    SecKeychainItemFreeContent(NULL, data);
    SecKeychainAttribute attribute = {kSecAccountItemAttr, 0, NULL};
    SecKeychainAttributeList list = {1, &attribute};
    SecItemClass class = 0;
    GIVES(SecKeychainItemCopyContent(reference, &class, &list, &length, &data), 0);
    CHECK(class == kSecGenericPasswordItemClass && attribute.length == 7 && !memcmp(attribute.data, "account", 7));
    SecKeychainItemFreeContent(&list, data);
    GIVES(SecKeychainItemModifyAttributesAndData(reference, NULL, 5, "newer"), 0);
    query = [item mutableCopy];
    query[KEY(kSecReturnData)] = @YES;
    GIVES(SecItemCopyMatching((__bridge CFDictionaryRef)query, &result), 0);
    CHECK([CFBridgingRelease(result) isEqual:Text(@"newer")]);
    GIVES(SecKeychainAddInternetPassword(NULL, 11, "example.com", 0, NULL, 2, "me", 1, "/", 443, kSecProtocolTypeHTTPS, kSecAuthenticationTypeDefault, 4, "word", NULL), 0);
    GIVES(SecKeychainAddInternetPassword(NULL, 11, "example.com", 0, NULL, 2, "me", 1, "/", 443, kSecProtocolTypeHTTPS, kSecAuthenticationTypeDefault, 4, "word", NULL),
        errSecDuplicateItem);
    GIVES(SecKeychainFindInternetPassword(NULL, 11, "example.com", 0, NULL, 0, NULL, 0, NULL, 0, kSecProtocolTypeHTTPS, 0, &length, &data, NULL), 0);
    CHECK(length == 4 && !memcmp(data, "word", 4));
    SecKeychainItemFreeContent(NULL, data);
    SecKeychainSearchRef search = NULL;
    GIVES(SecKeychainSearchCreateFromAttributes(NULL, kSecInternetPasswordItemClass, NULL, &search), 0);
    SecKeychainItemRef found = NULL;
    GIVES(SecKeychainSearchCopyNext(search, &found), 0);
    GIVES(SecKeychainSearchCopyNext(search, &found), errSecItemNotFound);
    GIVES(SecKeychainItemDelete(reference), 0);
    GIVES(SecKeychainItemDelete(reference), errSecInvalidItemRef);
    SecKeychainRef other = NULL;
    GIVES(SecKeychainOpen("/nowhere", &other), 0);
    GIVES(SecKeychainFindGenericPassword(other, 0, NULL, 0, NULL, NULL, NULL, NULL), errSecNoSuchKeychain);

    // Signatures of code are never said to be right.
    SecCodeRef code = NULL;
    GIVES(SecCodeCopySelf(0, &code), 0);
    GIVES(SecCodeCheckValidity(code, 0, NULL), errSecCSUnimplemented);
    // No right is granted.
    AuthorizationRef authorization = NULL;
    GIVES(AuthorizationCreate(NULL, NULL, 0, &authorization), 0);
    AuthorizationItem right = {"system.privilege.admin", 0, NULL, 0};
    AuthorizationRights rights = {1, &right};
    GIVES(AuthorizationCopyRights(authorization, &rights, NULL, 0, NULL), errAuthorizationInteractionNotAllowed);
    GIVES(AuthorizationCopyRights(authorization, &rights, NULL, kAuthorizationFlagInteractionAllowed, NULL), errAuthorizationDenied);
    AuthorizationExternalForm form;
    GIVES(AuthorizationMakeExternalForm(authorization, &form), 0);
    AuthorizationRef again = NULL;
    GIVES(AuthorizationCreateFromExternalForm(&form, &again), 0);
    GIVES(AuthorizationFree(again, 0), 0);
    GIVES(AuthorizationFree(authorization, 0), 0);
    GIVES(AuthorizationFree(authorization, 0), errAuthorizationInvalidRef);
    // TLS isn't there.
    SSLContextRef context = SSLCreateContext(NULL, kSSLClientSide, kSSLStreamType);
    GIVES(SSLHandshake(context), errSecUnimplemented);
    CFRelease(context);
#else
    GIVES(SecItemDelete((__bridge CFDictionaryRef)item), 0);
#endif
    GIVES(SecItemDelete((__bridge CFDictionaryRef)item), errSecItemNotFound);
}

int main(int count, char **arguments) {
    @autoreleasepool {
        Dl_info library = {0};
        dladdr(dlsym(RTLD_DEFAULT, "SecItemAdd"), &library);
        BOOL isSystem = !library.dli_fname || !strncmp(library.dli_fname, "/System/", 8) || !strncmp(library.dli_fname, "/usr/", 5);
        // The home folder is read when the program starts, so that it is set by starting it again.
        NSString *home = @(getenv("CFFIXED_USER_HOME") ?: "");
        if (!isSystem && ![home hasPrefix:@"/tmp/security-tests."]) {
            char folder[] = "/tmp/security-tests.XXXXXX";
            if (!mkdtemp(folder)) return 1;
            setenv("CFFIXED_USER_HOME", folder, 1);
            execv(NSProcessInfo.processInfo.arguments[0].fileSystemRepresentation, arguments);
            return 1;
        }
        TestKeys();
        TestCertificates();
        TestTrust();
        TestIdentities();
        TestOptions();
        TestAccess();
#if TARGET_OS_OSX
        TestCode();
        TestMessages();
        TestConnections();
#endif
        if (!isSystem && [NSHomeDirectory().stringByResolvingSymlinksInPath isEqual:home.stringByResolvingSymlinksInPath]) {
            TestItems();
            [NSFileManager.defaultManager removeItemAtPath:home error:NULL];
        } else if (!isSystem) {
            CHECK(!"The home folder is the tests' own.");
        }
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
