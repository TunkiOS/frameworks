#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDKeys.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID IOHIDElementGetTypeID(void) API_AVAILABLE(macos(10.5));
extern IOHIDElementRef _Nonnull IOHIDElementCreateWithDictionary(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nonnull dictionary) API_AVAILABLE(macos(10.5));
extern IOHIDDeviceRef _Nonnull IOHIDElementGetDevice(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern IOHIDElementRef _Nullable IOHIDElementGetParent(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFArrayRef _Nullable IOHIDElementGetChildren(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern void IOHIDElementAttach(IOHIDElementRef _Nonnull element, IOHIDElementRef _Nonnull toAttach) API_AVAILABLE(macos(10.5));
extern void IOHIDElementDetach(IOHIDElementRef _Nonnull element, IOHIDElementRef _Nonnull toDetach) API_AVAILABLE(macos(10.5));
extern CFArrayRef _Nullable IOHIDElementCopyAttached(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern IOHIDElementCookie IOHIDElementGetCookie(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern IOHIDElementType IOHIDElementGetType(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern IOHIDElementCollectionType IOHIDElementGetCollectionType(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetUsagePage(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetUsage(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementIsVirtual(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementIsRelative(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementIsWrapping(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementIsArray(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementIsNonLinear(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementHasPreferredState(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementHasNullState(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFStringRef _Nonnull IOHIDElementGetName(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetReportID(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetReportSize(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetReportCount(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetUnit(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern uint32_t IOHIDElementGetUnitExponent(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDElementGetLogicalMin(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDElementGetLogicalMax(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDElementGetPhysicalMin(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDElementGetPhysicalMax(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern CFTypeRef _Nullable IOHIDElementGetProperty(IOHIDElementRef _Nonnull element, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDElementSetProperty(IOHIDElementRef _Nonnull element, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
