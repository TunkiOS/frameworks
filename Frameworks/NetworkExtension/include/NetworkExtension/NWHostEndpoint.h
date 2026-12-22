#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface NWHostEndpoint : NWEndpoint
+ (nonnull instancetype)endpointWithHostname:(nonnull NSString *)hostname port:(nonnull NSString *)port API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSString *hostname API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSString *port API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
