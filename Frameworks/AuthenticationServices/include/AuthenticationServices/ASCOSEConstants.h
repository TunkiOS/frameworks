#pragma once
#include <os/availability.h>
#ifdef __OBJC__

typedef NSInteger ASCOSEAlgorithmIdentifier API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_wrapper(struct)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) static const ASCOSEAlgorithmIdentifier ASCOSEAlgorithmIdentifierES256 = -7;
#else
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) static const int ASCOSEAlgorithmIdentifierES256 = <recovery-expr>(-7);
#endif
typedef NSInteger ASCOSEEllipticCurveIdentifier API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_wrapper(struct)));
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) static const ASCOSEEllipticCurveIdentifier ASCOSEEllipticCurveIdentifierP256 = 1;

#ifdef __cplusplus
}
#endif
