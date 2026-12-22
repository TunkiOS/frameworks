#pragma once
#include <os/availability.h>
#import <GameKit/GKBasePlayer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A player of a session in the cloud.
API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos)
@interface GKCloudPlayer : GKBasePlayer
/// Finds who is signed in.
+ (void)getCurrentSignedInPlayerForContainer:(NSString * _Nullable)containerName completionHandler:(nonnull void (^)(GKCloudPlayer * _Nullable __strong, NSError * _Nullable))handler;
@end

#ifdef __cplusplus
}
#endif
