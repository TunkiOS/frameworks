/* A server's question who is asking, passed on to the app. See
 * NSURLAuthenticationChallenge in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLAUTHENTICATIONCHALLENGE_H
#define _SYSROOT_NS_URLAUTHENTICATIONCHALLENGE_H

#include <Foundation/NSObject.h>

@class NSError, NSURLAuthenticationChallenge, NSURLAuthenticationChallengeInternal, NSURLCredential,
    NSURLProtectionSpace, NSURLResponse;

NS_ASSUME_NONNULL_BEGIN

/* Who asked, and waits for one of these. */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLAuthenticationChallengeSender)
@protocol NSURLAuthenticationChallengeSender <NSObject>
- (void)useCredential:(NSURLCredential *)credential forAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)continueWithoutCredentialForAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)cancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
@optional
- (void)performDefaultHandlingForAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)rejectProtectionSpaceAndContinueWithChallenge:(NSURLAuthenticationChallenge *)challenge;
@end

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLAuthenticationChallenge)
@interface NSURLAuthenticationChallenge : NSObject <NSSecureCoding>
{
@private
    /* What the framework that implements the class keeps. */
    NSURLAuthenticationChallengeInternal *_internal;
}

- (instancetype)initWithProtectionSpace:(NSURLProtectionSpace *)space
                     proposedCredential:(nullable NSURLCredential *)credential
                   previousFailureCount:(NSInteger)failures
                        failureResponse:(nullable NSURLResponse *)response
                                  error:(nullable NSError *)error
                                 sender:(id<NSURLAuthenticationChallengeSender>)sender;
/* The same, asked by another. */
- (instancetype)initWithAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge
                                         sender:(id<NSURLAuthenticationChallengeSender>)sender;
@property (nullable, readonly, retain) id<NSURLAuthenticationChallengeSender> sender;

@property (readonly, copy) NSURLProtectionSpace *protectionSpace;
@property (nullable, readonly, copy) NSURLCredential *proposedCredential;
/* What was tried before, and what came of it. */
@property (readonly) NSInteger previousFailureCount;
@property (nullable, readonly, copy) NSURLResponse *failureResponse;
@property (nullable, readonly, copy) NSError *error;

@end

NS_ASSUME_NONNULL_END

#endif
