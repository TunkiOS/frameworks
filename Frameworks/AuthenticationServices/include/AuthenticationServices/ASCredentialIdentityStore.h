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

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) extern const NSErrorDomain _Nonnull ASCredentialIdentityStoreErrorDomain;
enum ASCredentialIdentityStoreErrorCode : NSInteger;
typedef enum ASCredentialIdentityStoreErrorCode ASCredentialIdentityStoreErrorCode;

enum __attribute__((ns_error_domain(ASCredentialIdentityStoreErrorDomain))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) ASCredentialIdentityStoreErrorCode : NSInteger {
    ASCredentialIdentityStoreErrorCodeInternalError = 0,
    ASCredentialIdentityStoreErrorCodeStoreDisabled = 1,
    ASCredentialIdentityStoreErrorCodeStoreBusy = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) ASCredentialIdentityTypes : NSUInteger;
typedef enum ASCredentialIdentityTypes ASCredentialIdentityTypes;

enum __attribute__((swift_name("ASCredentialIdentityStore.IdentityTypes"))) API_AVAILABLE(ios(17.4), macos(14.4), visionos(1.1)) API_UNAVAILABLE(tvos, watchos) ASCredentialIdentityTypes : NSUInteger {
    ASCredentialIdentityTypesAll = 0,
    ASCredentialIdentityTypesPassword = 1,
    ASCredentialIdentityTypesPasskey = 1 << 1,
    ASCredentialIdentityTypesOneTimeCode = 1 << 2
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialIdentityStore : NSObject
@property (readonly, nonatomic, class) ASCredentialIdentityStore * _Nonnull sharedStore;
- (nonnull instancetype)init __attribute__((unavailable));
- (void)getCredentialIdentityStoreStateWithCompletion:(nonnull void (^)(ASCredentialIdentityStoreState * _Nonnull))completion __attribute__((swift_async_name("state()")));
- (void)getCredentialIdentitiesForService:(nullable ASCredentialServiceIdentifier *)serviceIdentifier credentialIdentityTypes:(ASCredentialIdentityTypes)credentialIdentityTypes completionHandler:(nonnull void (^)(NSArray<id<ASCredentialIdentity>> * _Nonnull))completionHandler API_AVAILABLE(ios(17.4), macos(14.4), visionos(1.1)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private));
- (void)saveCredentialIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_attr("@_disfavoredOverload"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
- (void)saveCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("saveCredentialIdentities(_:completion:)"))) API_AVAILABLE(ios(17.0), macos(14.0));
- (void)removeCredentialIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_attr("@_disfavoredOverload"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
- (void)removeCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("removeCredentialIdentities(_:completion:)"))) API_AVAILABLE(ios(17.0), macos(14.0));
- (void)removeAllCredentialIdentitiesWithCompletion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)replaceCredentialIdentitiesWithIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)newCredentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_attr("@_disfavoredOverload"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
- (void)replaceCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)newCredentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("replaceCredentialIdentities(_:completion:)"))) API_AVAILABLE(ios(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
