/* A server's question who is asking, passed on to the app. See
 * NSURLAuthenticationChallenge in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLAUTHENTICATIONCHALLENGE_H
#define _SYSROOT_NS_URLAUTHENTICATIONCHALLENGE_H

#include <Foundation/NSObject.h>

@class NSError, NSURLCredential, NSURLProtectionSpace, NSURLResponse;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLAuthenticationChallenge)
@interface NSURLAuthenticationChallenge : NSObject <NSSecureCoding>

@property (readonly, copy) NSURLProtectionSpace *protectionSpace;
@property (nullable, readonly, copy) NSURLCredential *proposedCredential;
/* What was tried before, and what came of it. */
@property (readonly) NSInteger previousFailureCount;
@property (nullable, readonly, copy) NSURLResponse *failureResponse;
@property (nullable, readonly, copy) NSError *error;

@end

NS_ASSUME_NONNULL_END

#endif
