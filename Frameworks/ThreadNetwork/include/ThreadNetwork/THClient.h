#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ThreadNetwork/THCredentials.h>
#import <ThreadNetwork/THNearbyNetworkCredentials.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0))
@interface THClient : NSObject
- (nonnull instancetype)init API_AVAILABLE(ios(15.0));
- (void)retrieveAllCredentials:(nonnull void (^)(NSSet<THCredentials *> * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(15.0)) __attribute__((swift_async_name("allCredentials()")));
- (void)retrieveAllActiveCredentials:(nonnull void (^)(NSSet<THCredentials *> * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(16.4)) __attribute__((swift_async_name("allActiveCredentials()")));
- (void)retrieveActiveCredentialsForNearbyNetworksWithCompletion:(nonnull void (^)(NSSet<THCredentials *> * _Nullable __strong, NSError * _Nullable))completion API_DEPRECATED("No longer supported.", ios(27.0, 27.3)) __attribute__((swift_async_name("getter:activeCredentialsForNearbyNetworks()")));
- (void)retrieveNearbyNetworkCredentialsWithCompletion:(nonnull void (^)(NSSet<THNearbyNetworkCredentials *> * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(27.3)) __attribute__((swift_async_name("getter:nearbyNetworkCredentials()")));
- (void)deleteCredentialsForBorderAgent:(nonnull NSData *)borderAgentID completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(15.0));
- (void)retrieveCredentialsForBorderAgent:(nonnull NSData *)borderAgentID completion:(nonnull void (^)(THCredentials * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(15.0)) __attribute__((swift_async_name("credentials(forBorderAgentID:)")));
- (void)storeCredentialsForBorderAgent:(nonnull NSData *)borderAgentID activeOperationalDataSet:(nonnull NSData *)activeOperationalDataSet completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(15.0));
- (void)retrievePreferredCredentials:(nonnull void (^)(THCredentials * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(15.0)) __attribute__((swift_async_name("preferredCredentials()")));
- (void)retrieveCredentialsForExtendedPANID:(nonnull NSData *)extendedPANID completion:(nonnull void (^)(THCredentials * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(15.0)) __attribute__((swift_async_name("credentials(forExtendedPANID:)")));
- (void)checkPreferredNetworkForActiveOperationalDataset:(nonnull NSData *)activeOperationalDataSet completion:(nonnull void (^)(BOOL))completion API_AVAILABLE(ios(15.5)) __attribute__((swift_async_name("isPreferred(forActiveOperationalDataset:)")));
- (void)isPreferredNetworkAvailableWithCompletion:(nonnull void (^)(BOOL))completion API_AVAILABLE(ios(16.4)) __attribute__((swift_async_name("isPreferredAvailable()")));
- (void)enableCredentialSharingModeForExtendedPANID:(nonnull NSData *)extendedPANID completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(27.0)) __attribute__((swift_async_name("enableCredentialSharingMode(forExtendedPANID:)")));
@end

#ifdef __cplusplus
}
#endif
