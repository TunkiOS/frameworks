#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

/// Names a promise to games.
typedef NSInteger NSDeviceCertification __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(18.0), macos(15.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The device is fast enough for demanding games.
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSDeviceCertification NSDeviceCertificationiPhonePerformanceGaming;
/// Names how fast a device is now.
typedef NSInteger NSProcessPerformanceProfile __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(18.0), macos(15.0));
/// As usual.
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSProcessPerformanceProfile NSProcessPerformanceProfileDefault;
/// It can go on like this for long.
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSProcessPerformanceProfile NSProcessPerformanceProfileSustained;
/// Sent when that has changed.
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSNotificationName NSProcessInfoPerformanceProfileDidChangeNotification;

/// What a device promises to games.
API_AVAILABLE(ios(18.0), macos(15.0))
@interface NSProcessInfo(NSDeviceCertification)
/// Whether the device makes a promise.
- (BOOL)isDeviceCertifiedFor:(NSDeviceCertification)performanceTier;
/// Whether the device is this fast now.
- (BOOL)hasPerformanceProfile:(NSProcessPerformanceProfile)performanceProfile;
@end

#ifdef __cplusplus
}
#endif
