#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKOperation.h>

@class CKUserIdentity;

#ifdef __cplusplus
extern "C" {
#endif

/// Finds those of the user's contacts who use the program.
API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos)
@interface CKDiscoverAllUserIdentitiesOperation : CKOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Called for each person that is found.
@property (copy, nonatomic, nullable) void (^userIdentityDiscoveredBlock)(CKUserIdentity * _Nonnull);
/// Called at the end.
@property (copy, nonatomic, nullable) void (^discoverAllUserIdentitiesCompletionBlock)(NSError * _Nullable) API_DEPRECATED("No longer supported.", ios(10.0, 17.0), macos(10.12, 14.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
