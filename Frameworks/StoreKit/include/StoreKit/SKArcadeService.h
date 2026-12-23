#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What games of a subscription service need.
__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), macCatalyst(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface SKArcadeService : NSObject
/// Registers the game with random bytes.
+ (void)registerArcadeAppWithRandomFromLib:(nonnull NSData *)randomFromLib randomFromLibLength:(uint32_t)randomFromLibLength resultHandler:(nonnull void (^)(NSData * _Nullable __strong, uint32_t, NSData * _Nullable __strong, uint32_t, NSError * _Nullable))resultHandler API_AVAILABLE(ios(13.0), macos(10.15), macCatalyst(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Finds whether the user has subscribed.
+ (void)arcadeSubscriptionStatusWithNonce:(uint64_t)nonce resultHandler:(nonnull void (^)(NSData * _Nullable __strong, uint32_t, NSData * _Nullable __strong, uint32_t, NSError * _Nullable))resultHandler API_AVAILABLE(ios(13.0), macos(10.15), macCatalyst(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Tries to put the game's registration in order.
+ (void)repairArcadeApp API_AVAILABLE(ios(13.0), macos(10.15), macCatalyst(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
