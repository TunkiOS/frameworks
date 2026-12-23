#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Tells programs which identifier advertising may use.
API_AVAILABLE(ios(6), macos(10.14), tvos(6))
@interface ASIdentifierManager : NSObject
/// The one manager.
+ (nonnull ASIdentifierManager *)sharedManager;
/// All zeros, as for a person who doesn't allow tracking.
@property (readonly, nonatomic) NSUUID * _Nonnull advertisingIdentifier;
/// Always false.
@property (readonly, getter=isAdvertisingTrackingEnabled, nonatomic) BOOL advertisingTrackingEnabled API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.14, 11.0), tvos(6.0, 14.0));
@end

#ifdef __cplusplus
}
#endif
