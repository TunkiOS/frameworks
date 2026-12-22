#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface NWTLSParameters : NSObject
@property (copy, nullable) NSData *TLSSessionID API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSSet<NSNumber *> *SSLCipherSuites API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (assign) NSUInteger minimumSSLProtocolVersion API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (assign) NSUInteger maximumSSLProtocolVersion API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
