/* What went wrong: a code, the domain that gives it its meaning, and words
 * for it. See NSError and "Error Handling Programming Guide" in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_ERROR_H
#define _SYSROOT_NS_ERROR_H

#include <CoreFoundation/CFError.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDictionary<KeyType, ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

/* Domains. The codes of NSCocoaErrorDomain are in FoundationErrors.h, those
 * of NSPOSIXErrorDomain are errno's. */
typedef NSString *NSErrorDomain;
FOUNDATION_EXPORT const NSErrorDomain NSCocoaErrorDomain;
FOUNDATION_EXPORT const NSErrorDomain NSPOSIXErrorDomain;
FOUNDATION_EXPORT const NSErrorDomain NSOSStatusErrorDomain;
FOUNDATION_EXPORT const NSErrorDomain NSMachErrorDomain;

/* Keys of -userInfo: the errors behind this one, */
typedef NSString *NSErrorUserInfoKey NS_SWIFT_NAME(NSError.UserInfoKey);
FOUNDATION_EXPORT const NSErrorUserInfoKey NSUnderlyingErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSMultipleUnderlyingErrorsKey;
/* words for people, */
FOUNDATION_EXPORT const NSErrorUserInfoKey NSLocalizedDescriptionKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSLocalizedFailureReasonErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSLocalizedRecoverySuggestionErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSLocalizedRecoveryOptionsErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSLocalizedFailureErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSRecoveryAttempterErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSHelpAnchorErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSDebugDescriptionErrorKey;
/* and what it happened to. */
FOUNDATION_EXPORT const NSErrorUserInfoKey NSStringEncodingErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSURLErrorKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSFilePathErrorKey;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE _SYSROOT_SWIFT_BRIDGED("Swift.Error")
@interface NSError : NSObject <NSCopying, NSSecureCoding>

- (instancetype)initWithDomain:(NSErrorDomain)domain
                          code:(NSInteger)code
                      userInfo:(nullable NSDictionary<NSErrorUserInfoKey, id> *)userInfo NS_DESIGNATED_INITIALIZER;
+ (instancetype)errorWithDomain:(NSErrorDomain)domain
                           code:(NSInteger)code
                       userInfo:(nullable NSDictionary<NSErrorUserInfoKey, id> *)userInfo;

@property (readonly, copy) NSErrorDomain domain;
@property (readonly) NSInteger code;
@property (readonly, copy) NSDictionary<NSErrorUserInfoKey, id> *userInfo;

/* From -userInfo, or from the domain's provider. */
@property (readonly, copy) NSString *localizedDescription;
@property (nullable, readonly, copy) NSString *localizedFailureReason;
@property (nullable, readonly, copy) NSString *localizedRecoverySuggestion;
@property (nullable, readonly, copy) NSArray<NSString *> *localizedRecoveryOptions;
@property (nullable, readonly, strong) id recoveryAttempter;
@property (nullable, readonly, copy) NSString *helpAnchor;
@property (readonly, copy) NSArray<NSError *> *underlyingErrors;

/* A domain's provider gives the value of a key when it is asked for and
 * the error was not made with one. */
+ (void)setUserInfoValueProviderForDomain:(NSErrorDomain)domain
                                 provider:(id _Nullable (NS_SWIFT_SENDABLE ^_Nullable)(NSError *error, NSErrorUserInfoKey key))provider
    NS_SWIFT_NAME(setUserInfoValueProvider(forDomain:provider:));
+ (id _Nullable (NS_SWIFT_SENDABLE ^_Nullable)(NSError *error, NSErrorUserInfoKey key))userInfoValueProviderForDomain:(NSErrorDomain)domain
    NS_SWIFT_NAME(userInfoValueProvider(forDomain:));

@end

NS_ASSUME_NONNULL_END

#endif
