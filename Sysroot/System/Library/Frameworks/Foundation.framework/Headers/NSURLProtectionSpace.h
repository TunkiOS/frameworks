/* What a credential is good for: a server, or a part of one (a realm, in
 * RFC 9110). See NSURLProtectionSpace in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLPROTECTIONSPACE_H
#define _SYSROOT_NS_URLPROTECTIONSPACE_H

#include <Foundation/NSObject.h>

#if __has_include(<Security/SecTrust.h>)
#include <Security/SecTrust.h>
#endif

@class NSArray<ObjectType>, NSData, NSString, NSURLProtectionSpaceInternal;

NS_ASSUME_NONNULL_BEGIN

/* The protocol of a server, */
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceHTTP;
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceHTTPS;
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceFTP;
/* and the kind of a proxy. */
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceHTTPProxy;
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceHTTPSProxy;
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceFTPProxy;
FOUNDATION_EXPORT NSString *const NSURLProtectionSpaceSOCKSProxy;

/* How the server asks who is there. */
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodDefault;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodHTTPBasic;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodHTTPDigest;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodHTMLForm;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodNTLM;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodNegotiate;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodClientCertificate;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodServerTrust;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLProtectionSpace)
@interface NSURLProtectionSpace : NSObject <NSSecureCoding, NSCopying>
{
@private
    /* What the framework that implements the class keeps. */
    NSURLProtectionSpaceInternal *_internal;
}

- (instancetype)initWithHost:(NSString *)host
                        port:(NSInteger)port
                    protocol:(nullable NSString *)protocol
                       realm:(nullable NSString *)realm
        authenticationMethod:(nullable NSString *)method;
- (instancetype)initWithProxyHost:(NSString *)host
                             port:(NSInteger)port
                             type:(nullable NSString *)type
                            realm:(nullable NSString *)realm
             authenticationMethod:(nullable NSString *)method;

@property (readonly, copy) NSString *host;
@property (readonly) NSInteger port;
@property (nullable, readonly, copy) NSString *protocol;
@property (nullable, readonly, copy) NSString *realm;
@property (readonly, copy) NSString *authenticationMethod;
@property (readonly) BOOL receivesCredentialSecurely;
@property (readonly) BOOL isProxy;
@property (nullable, readonly, copy) NSString *proxyType;

@end

/* The issuers the server accepts a certificate from, as DER (ITU-T X.690). */
@interface NSURLProtectionSpace (NSClientCertificateSpace)
@property (nullable, readonly, copy) NSArray<NSData *> *distinguishedNames;
@end

/* The server's own certificates, to be judged. */
#if __has_include(<Security/SecTrust.h>)
@interface NSURLProtectionSpace (NSServerTrustValidationSpace)
@property (nullable, readonly) SecTrustRef serverTrust;
@end
#endif

NS_ASSUME_NONNULL_END

#endif
