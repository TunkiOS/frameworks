#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@protocol ASCredentialIdentity;
@class ASCredentialIdentityStoreState;
@class ASPasswordCredentialIdentity;
@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the store's errors.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) extern const NSErrorDomain _Nonnull ASCredentialIdentityStoreErrorDomain;
enum ASCredentialIdentityStoreErrorCode : NSInteger;
typedef enum ASCredentialIdentityStoreErrorCode ASCredentialIdentityStoreErrorCode;

/// Why the store didn't change.
enum __attribute__((ns_error_domain(ASCredentialIdentityStoreErrorDomain))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) ASCredentialIdentityStoreErrorCode : NSInteger {
    ASCredentialIdentityStoreErrorCodeInternalError = 0,
    ASCredentialIdentityStoreErrorCodeStoreDisabled = 1,
    ASCredentialIdentityStoreErrorCodeStoreBusy = 2
};
/// Kinds of identities.
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) ASCredentialIdentityTypes : NSUInteger;
typedef enum ASCredentialIdentityTypes ASCredentialIdentityTypes;

/// Kinds of identities.
enum __attribute__((swift_name("ASCredentialIdentityStore.IdentityTypes"))) API_AVAILABLE(ios(17.4), macos(14.4), visionos(1.1)) API_UNAVAILABLE(tvos, watchos) ASCredentialIdentityTypes : NSUInteger {
    ASCredentialIdentityTypesAll = 0,
    ASCredentialIdentityTypesPassword = 1,
    ASCredentialIdentityTypesPasskey = 1 << 1,
    ASCredentialIdentityTypesOneTimeCode = 1 << 2
};

/// Where a program that keeps credentials lists whom it has them for. Nothing fills in credentials here, so it is off and empty.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialIdentityStore : NSObject
/// The one store.
@property (readonly, nonatomic, class) ASCredentialIdentityStore * _Nonnull sharedStore;
- (nonnull instancetype)init __attribute__((unavailable));
/// Gives the state on another queue.
- (void)getCredentialIdentityStoreStateWithCompletion:(nonnull void (^)(ASCredentialIdentityStoreState * _Nonnull))completion __attribute__((swift_async_name("state()")));
/// Gives no identities, on another queue.
- (void)getCredentialIdentitiesForService:(nullable ASCredentialServiceIdentifier *)serviceIdentifier credentialIdentityTypes:(ASCredentialIdentityTypes)credentialIdentityTypes completionHandler:(nonnull void (^)(NSArray<id<ASCredentialIdentity>> * _Nonnull))completionHandler API_AVAILABLE(ios(17.4), macos(14.4), visionos(1.1)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private));
/// Fails, because the store is off.
- (void)saveCredentialIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_attr("@_disfavoredOverload"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
/// Fails, because the store is off.
- (void)saveCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("saveCredentialIdentities(_:completion:)"))) API_AVAILABLE(ios(17.0), macos(14.0));
/// Fails, because the store is off.
- (void)removeCredentialIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_attr("@_disfavoredOverload"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
/// Fails, because the store is off.
- (void)removeCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("removeCredentialIdentities(_:completion:)"))) API_AVAILABLE(ios(17.0), macos(14.0));
/// Fails, because the store is off.
- (void)removeAllCredentialIdentitiesWithCompletion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
/// Fails, because the store is off.
- (void)replaceCredentialIdentitiesWithIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)newCredentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_attr("@_disfavoredOverload"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
/// Fails, because the store is off.
- (void)replaceCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)newCredentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("replaceCredentialIdentities(_:completion:)"))) API_AVAILABLE(ios(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
