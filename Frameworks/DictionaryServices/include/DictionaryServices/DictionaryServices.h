#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __DCSDictionary;
typedef const struct __DCSDictionary *DCSDictionaryRef;
extern CFRange DCSGetTermRangeInString(DCSDictionaryRef _Nullable dictionary, CFStringRef _Nonnull textString, CFIndex offset) API_AVAILABLE(macos(10.5), ios(5.0));
extern CFStringRef _Nullable DCSCopyTextDefinition(DCSDictionaryRef _Nullable dictionary, CFStringRef _Nonnull textString, CFRange range) API_AVAILABLE(macos(10.5), ios(5.0));

#ifdef __cplusplus
}
#endif
