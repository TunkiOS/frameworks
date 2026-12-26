/* What proves who is asking: a user and a password, or trust in a server.
 * See NSURLCredential in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLCREDENTIAL_H
#define _SYSROOT_NS_URLCREDENTIAL_H

#include <Foundation/NSObject.h>

/* Identities and trust are the Security framework's. */
#if __has_include(<Security/SecBase.h>) && __has_include(<Security/SecTrust.h>)
#include <Security/SecBase.h>
#include <Security/SecTrust.h>
#define _SYSROOT_NS_HAS_SECURITY 1
#endif

@class NSArray, NSString, NSURLCredentialInternal;

NS_ASSUME_NONNULL_BEGIN

/* How long a credential is kept. */
typedef NS_ENUM(NSUInteger, NSURLCredentialPersistence) {
    NSURLCredentialPersistenceNone,
    NSURLCredentialPersistenceForSession,
    NSURLCredentialPersistencePermanent,
    NSURLCredentialPersistenceSynchronizable
} NS_SWIFT_NAME(URLCredential.Persistence);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLCredential)
@interface NSURLCredential : NSObject <NSSecureCoding, NSCopying>
{
@private
    /* What the framework that implements the class keeps. */
    NSURLCredentialInternal *_internal;
}
@property (readonly) NSURLCredentialPersistence persistence;
@end

@interface NSURLCredential (NSInternetPassword)

- (instancetype)initWithUser:(NSString *)user
                    password:(NSString *)password
                 persistence:(NSURLCredentialPersistence)persistence;
+ (NSURLCredential *)credentialWithUser:(NSString *)user
                               password:(NSString *)password
                            persistence:(NSURLCredentialPersistence)persistence;
@property (nullable, readonly, copy) NSString *user;
@property (nullable, readonly, copy) NSString *password;
/* Asking for the password itself may show an alert; this does not. */
@property (readonly) BOOL hasPassword;

@end

#ifdef _SYSROOT_NS_HAS_SECURITY
/* A certificate with its key, and those between it and the server's root. */
@interface NSURLCredential (NSClientCertificate)
- (instancetype)initWithIdentity:(SecIdentityRef)identity
                    certificates:(nullable NSArray *)certificates
                     persistence:(NSURLCredentialPersistence)persistence;
+ (NSURLCredential *)credentialWithIdentity:(SecIdentityRef)identity
                               certificates:(nullable NSArray *)certificates
                                persistence:(NSURLCredentialPersistence)persistence;
@property (nullable, readonly) SecIdentityRef identity;
@property (readonly, copy) NSArray *certificates;
@end

/* The word that a server's certificates are good. */
@interface NSURLCredential (NSServerTrust)
- (instancetype)initWithTrust:(SecTrustRef)trust;
+ (NSURLCredential *)credentialForTrust:(SecTrustRef)trust NS_SWIFT_NAME(init(forTrust:));
@end
#endif

NS_ASSUME_NONNULL_END

#endif
