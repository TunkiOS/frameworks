#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

typedef NSInteger NSDeviceCertification __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(18.0), macos(15.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSDeviceCertification NSDeviceCertificationiPhonePerformanceGaming;
typedef NSInteger NSProcessPerformanceProfile __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(18.0), macos(15.0));
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSProcessPerformanceProfile NSProcessPerformanceProfileDefault;
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSProcessPerformanceProfile NSProcessPerformanceProfileSustained;
API_AVAILABLE(ios(18.0), macos(15.0)) extern const NSNotificationName NSProcessInfoPerformanceProfileDidChangeNotification;

API_AVAILABLE(ios(18.0), macos(15.0))
@interface NSProcessInfo(NSDeviceCertification)
- (BOOL)isDeviceCertifiedFor:(NSDeviceCertification)performanceTier;
- (BOOL)hasPerformanceProfile:(NSProcessPerformanceProfile)performanceProfile;
@end

#ifdef __cplusplus
}
#endif
