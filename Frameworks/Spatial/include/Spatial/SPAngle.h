#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <math.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPAngle SPAngleMakeWithDegrees(double degrees) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Angle2D.init(degrees:)")));
static inline SPAngle SPAngleMakeWithRadians(double radians) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Angle2D.init(radians:)")));
static inline double SPAngleGetDegrees(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Angle2D.degrees(self:)")));
static inline bool SPAngleEqualToAngle(SPAngle angle1, SPAngle angle2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAcos(double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAsin(double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAtan(double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAcosh(double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAsinh(double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAtanh(double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleAtan2(double y, double x) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline double SPAngleCos(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline double SPAngleSin(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline double SPAngleTan(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline double SPAngleCosh(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline double SPAngleSinh(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline double SPAngleTanh(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleNormalize(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPAngle SPAngleNegate(SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
