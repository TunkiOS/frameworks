/* What a credential is good for: a server, or a part of one (a realm, in
 * RFC 9110). See NSURLProtectionSpace in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLPROTECTIONSPACE_H
#define _SYSROOT_NS_URLPROTECTIONSPACE_H

#include <Foundation/NSObject.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

/* How the server asks who is there. */
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodDefault;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodHTTPBasic;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodHTTPDigest;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodClientCertificate;
FOUNDATION_EXPORT NSString *const NSURLAuthenticationMethodServerTrust;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLProtectionSpace)
@interface NSURLProtectionSpace : NSObject <NSSecureCoding, NSCopying>

- (instancetype)initWithHost:(NSString *)host
                        port:(NSInteger)port
                    protocol:(nullable NSString *)protocol
                       realm:(nullable NSString *)realm
        authenticationMethod:(nullable NSString *)method;

@property (readonly, copy) NSString *host;
@property (readonly) NSInteger port;
@property (nullable, readonly, copy) NSString *protocol;
@property (nullable, readonly, copy) NSString *realm;
@property (readonly, copy) NSString *authenticationMethod;
@property (readonly) BOOL receivesCredentialSecurely;
@property (readonly) BOOL isProxy;

@end

NS_ASSUME_NONNULL_END

#endif
