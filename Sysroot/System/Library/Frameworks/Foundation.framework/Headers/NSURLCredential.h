/* What proves who is asking: a user and a password, or trust in a server.
 * See NSURLCredential in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLCREDENTIAL_H
#define _SYSROOT_NS_URLCREDENTIAL_H

#include <Foundation/NSObject.h>

@class NSString;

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

NS_ASSUME_NONNULL_END

#endif
