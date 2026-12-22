#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <CoreServices/CoreServices.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) AXValueType : UInt32;
typedef enum AXValueType AXValueType;

enum AXValueType : UInt32 {
    kAXValueTypeCGPoint API_AVAILABLE(macos(10.11)) = 1,
    kAXValueTypeCGSize API_AVAILABLE(macos(10.11)) = 2,
    kAXValueTypeCGRect API_AVAILABLE(macos(10.11)) = 3,
    kAXValueTypeCFRange API_AVAILABLE(macos(10.11)) = 4,
    kAXValueTypeAXError API_AVAILABLE(macos(10.11)) = 5,
    kAXValueTypeIllegal API_AVAILABLE(macos(10.11)) = 0
};
#else
typedef UInt32 AXValueType;

enum {
    kAXValueTypeCGPoint API_AVAILABLE(macos(10.11)) = 1,
    kAXValueTypeCGSize API_AVAILABLE(macos(10.11)) = 2,
    kAXValueTypeCGRect API_AVAILABLE(macos(10.11)) = 3,
    kAXValueTypeCFRange API_AVAILABLE(macos(10.11)) = 4,
    kAXValueTypeAXError API_AVAILABLE(macos(10.11)) = 5,
    kAXValueTypeIllegal API_AVAILABLE(macos(10.11)) = 0
};
#endif
static const UInt32 kAXValueCGPointType = kAXValueTypeCGPoint;
static const UInt32 kAXValueCGSizeType = kAXValueTypeCGSize;
static const UInt32 kAXValueCGRectType = kAXValueTypeCGRect;
static const UInt32 kAXValueCFRangeType = kAXValueTypeCFRange;
static const UInt32 kAXValueAXErrorType = kAXValueTypeAXError;
static const UInt32 kAXValueIllegalType = kAXValueTypeIllegal;
struct __attribute__((objc_bridge(id))) __AXValue;
typedef const struct __AXValue *AXValueRef;
extern CFTypeID AXValueGetTypeID() API_AVAILABLE(macos(10.3));
extern AXValueRef _Nullable AXValueCreate(AXValueType theType, const void * _Nonnull valuePtr);
extern AXValueType AXValueGetType(AXValueRef _Nonnull value);
extern Boolean AXValueGetValue(AXValueRef _Nonnull value, AXValueType theType, void * _Nonnull valuePtr);

#ifdef __cplusplus
}
#endif
