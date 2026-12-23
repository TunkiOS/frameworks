#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A place in a store to start from. A store makes them.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogPosition : NSObject
/// Not for programs: a store makes positions.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#endif

#ifdef __cplusplus
}
#endif
