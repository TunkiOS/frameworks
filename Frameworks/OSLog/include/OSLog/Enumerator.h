#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class OSLogPosition;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) OSLogEnumeratorOptions : NSUInteger;
typedef enum OSLogEnumeratorOptions OSLogEnumeratorOptions;

/// How to go through a store.
enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEnumerator.Options"))) OSLogEnumeratorOptions : NSUInteger {
    /// From the newest entry to the oldest.
    OSLogEnumeratorReverse = 1
};
#else
typedef NSUInteger OSLogEnumeratorOptions;

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEnumerator.Options"))) {
    OSLogEnumeratorReverse = 1
};
#endif
#ifdef __OBJC__

/// Goes through the entries of a store.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEnumerator : NSEnumerator
@end

#endif

#ifdef __cplusplus
}
#endif
