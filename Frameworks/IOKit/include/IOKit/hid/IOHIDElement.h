#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDKeys.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The type of an element.
extern CFTypeID IOHIDElementGetTypeID(void) API_AVAILABLE(macos(10.5));
/// An element that belongs to no device.
extern IOHIDElementRef _Nonnull IOHIDElementCreateWithDictionary(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nonnull dictionary) API_AVAILABLE(macos(10.5));
/// The device of an element.
extern IOHIDDeviceRef _Nonnull IOHIDElementGetDevice(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The collection an element is in, or null.
extern IOHIDElementRef _Nullable IOHIDElementGetParent(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The elements of a collection, or null.
extern CFArrayRef _Nullable IOHIDElementGetChildren(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Notes that two elements belong together.
extern void IOHIDElementAttach(IOHIDElementRef _Nonnull element, IOHIDElementRef _Nonnull toAttach) API_AVAILABLE(macos(10.5));
/// Ends what `IOHIDElementAttach` noted.
extern void IOHIDElementDetach(IOHIDElementRef _Nonnull element, IOHIDElementRef _Nonnull toDetach) API_AVAILABLE(macos(10.5));
/// The elements that belong with one.
extern CFArrayRef _Nullable IOHIDElementCopyAttached(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The number of an element, which no other of its device has.
extern IOHIDElementCookie IOHIDElementGetCookie(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// What an element is, such as a button or a collection.
extern IOHIDElementType IOHIDElementGetType(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// What a collection is for.
extern IOHIDElementCollectionType IOHIDElementGetCollectionType(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The page that an element's usage is on.
extern uint32_t IOHIDElementGetUsagePage(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// What an element is used for, as a number on its page.
extern uint32_t IOHIDElementGetUsage(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether an element is made up from others.
extern Boolean IOHIDElementIsVirtual(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether the values are changes from the one before.
extern Boolean IOHIDElementIsRelative(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether the values go on at the other end of the range.
extern Boolean IOHIDElementIsWrapping(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether the values are the numbers of what is pressed.
extern Boolean IOHIDElementIsArray(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether the values don't follow what is measured in a straight line.
extern Boolean IOHIDElementIsNonLinear(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether an element goes back to one state when it is let go.
extern Boolean IOHIDElementHasPreferredState(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether an element can have no value at all.
extern Boolean IOHIDElementHasNullState(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The name of an element, or null.
extern CFStringRef _Nonnull IOHIDElementGetName(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The report an element's values are in.
extern uint32_t IOHIDElementGetReportID(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The size of one value, in bits.
extern uint32_t IOHIDElementGetReportSize(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// How many values an element has in a report.
extern uint32_t IOHIDElementGetReportCount(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The unit of the values, as the HID standard writes it.
extern uint32_t IOHIDElementGetUnit(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The power of ten the unit has.
extern uint32_t IOHIDElementGetUnitExponent(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The lowest value.
extern CFIndex IOHIDElementGetLogicalMin(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// The highest value.
extern CFIndex IOHIDElementGetLogicalMax(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// What the lowest value stands for.
extern CFIndex IOHIDElementGetPhysicalMin(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// What the highest value stands for.
extern CFIndex IOHIDElementGetPhysicalMax(IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// A property that the program has set, or null.
extern CFTypeRef _Nullable IOHIDElementGetProperty(IOHIDElementRef _Nonnull element, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.5));
/// Sets a property. Those for the calibration change what values are scaled to.
extern Boolean IOHIDElementSetProperty(IOHIDElementRef _Nonnull element, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
