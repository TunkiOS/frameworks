#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CGRemoteOperation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <HIServices/AXError.h>
// ApplicationServices includes this module, so building it can't import that one.
#if !__building_module(HIServices)
#include <ApplicationServices/ApplicationServices.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

extern Boolean AXAPIEnabled(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern Boolean AXIsProcessTrustedWithOptions(CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.9));
extern CFStringRef kAXTrustedCheckOptionPrompt API_AVAILABLE(macos(10.9));
extern const CFStringRef kAXTrustedCheckOptionTargetBundleIdentifier API_AVAILABLE(macos(27.3));
extern const CFStringRef kAXTrustedCheckTargetAllApplications API_AVAILABLE(macos(27.3));
extern Boolean AXIsProcessTrusted(void) API_AVAILABLE(macos(10.4));
extern AXError AXMakeProcessTrusted(CFStringRef _Nonnull executablePath) API_DEPRECATED("No longer supported.", macos(10.4, 10.9));
struct __attribute__((objc_bridge(id))) __AXUIElement;
typedef const struct __AXUIElement *AXUIElementRef;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AXCopyMultipleAttributeOptions : UInt32;
typedef enum AXCopyMultipleAttributeOptions AXCopyMultipleAttributeOptions;

enum AXCopyMultipleAttributeOptions : UInt32 {
    kAXCopyMultipleAttributeOptionStopOnError = 1
};
#else
typedef UInt32 AXCopyMultipleAttributeOptions;

enum {
    kAXCopyMultipleAttributeOptionStopOnError = 1
};
#endif
extern CFTypeID AXUIElementGetTypeID(void);
extern AXError AXUIElementCopyAttributeNames(AXUIElementRef _Nonnull element, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *names);
extern AXError AXUIElementCopyAttributeValue(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, __attribute__((cf_returns_retained)) CFTypeRef _Nullable *value);
extern AXError AXUIElementGetAttributeValueCount(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFIndex * _Nonnull count);
extern AXError AXUIElementCopyAttributeValues(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFIndex index, CFIndex maxValues, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *values);
extern AXError AXUIElementIsAttributeSettable(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, Boolean * _Nonnull settable);
extern AXError AXUIElementSetAttributeValue(AXUIElementRef _Nonnull element, CFStringRef _Nonnull attribute, CFTypeRef _Nonnull value);
extern AXError AXUIElementCopyMultipleAttributeValues(AXUIElementRef _Nonnull element, CFArrayRef _Nonnull attributes, AXCopyMultipleAttributeOptions options, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *values) API_AVAILABLE(macos(10.4));
extern AXError AXUIElementCopyParameterizedAttributeNames(AXUIElementRef _Nonnull element, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *names) API_AVAILABLE(macos(10.3));
extern AXError AXUIElementCopyParameterizedAttributeValue(AXUIElementRef _Nonnull element, CFStringRef _Nonnull parameterizedAttribute, CFTypeRef _Nonnull parameter, __attribute__((cf_returns_retained)) CFTypeRef _Nullable *result) API_AVAILABLE(macos(10.3));
extern AXError AXUIElementCopyActionNames(AXUIElementRef _Nonnull element, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *names);
extern AXError AXUIElementCopyActionDescription(AXUIElementRef _Nonnull element, CFStringRef _Nonnull action, __attribute__((cf_returns_retained)) CFStringRef _Nullable *description);
extern AXError AXUIElementPerformAction(AXUIElementRef _Nonnull element, CFStringRef _Nonnull action);
extern AXError AXUIElementCopyElementAtPosition(AXUIElementRef _Nonnull application, float x, float y, __attribute__((cf_returns_retained)) AXUIElementRef _Nullable *element);
extern AXUIElementRef _Nonnull AXUIElementCreateApplication(pid_t pid);
extern AXUIElementRef _Nonnull AXUIElementCreateSystemWide(void);
extern AXError AXUIElementGetPid(AXUIElementRef _Nonnull element, pid_t * _Nonnull pid);
extern AXError AXUIElementSetMessagingTimeout(AXUIElementRef _Nonnull element, float timeoutInSeconds) API_AVAILABLE(macos(10.4));
extern AXError AXUIElementPostKeyboardEvent(AXUIElementRef _Nonnull application, CGCharCode keyChar, CGKeyCode virtualKey, Boolean keyDown) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
struct __attribute__((objc_bridge(id))) __AXTextMarker;
typedef const struct __AXTextMarker *AXTextMarkerRef;
extern CFTypeID AXTextMarkerGetTypeID(void);
extern AXTextMarkerRef _Nonnull AXTextMarkerCreate(CFAllocatorRef _Nullable allocator, const UInt8 * _Nonnull bytes, CFIndex length);
extern CFIndex AXTextMarkerGetLength(AXTextMarkerRef _Nonnull marker);
extern const UInt8 * _Nonnull AXTextMarkerGetBytePtr(AXTextMarkerRef _Nonnull marker);
struct __attribute__((objc_bridge(id))) __AXTextMarkerRange;
typedef const struct __AXTextMarkerRange *AXTextMarkerRangeRef;
extern CFTypeID AXTextMarkerRangeGetTypeID(void);
extern AXTextMarkerRangeRef _Nonnull AXTextMarkerRangeCreate(CFAllocatorRef _Nullable allocator, AXTextMarkerRef _Nonnull startMarker, AXTextMarkerRef _Nonnull endMarker);
extern AXTextMarkerRangeRef _Nonnull AXTextMarkerRangeCreateWithBytes(CFAllocatorRef _Nullable allocator, const UInt8 * _Nonnull startMarkerBytes, CFIndex startMarkerLength, const UInt8 * _Nonnull endMarkerBytes, CFIndex endMarkerLength);
extern AXTextMarkerRef _Nonnull AXTextMarkerRangeCopyStartMarker(AXTextMarkerRangeRef _Nonnull textMarkerRange);
extern AXTextMarkerRef _Nonnull AXTextMarkerRangeCopyEndMarker(AXTextMarkerRangeRef _Nonnull textMarkerRange);
struct __attribute__((objc_bridge(id))) __AXObserver;
typedef struct __AXObserver *AXObserverRef;
typedef void (*AXObserverCallback)(AXObserverRef _Nonnull, AXUIElementRef _Nonnull, CFStringRef _Nonnull, void * _Nullable);
typedef void (*AXObserverCallbackWithInfo)(AXObserverRef _Nonnull, AXUIElementRef _Nonnull, CFStringRef _Nonnull, CFDictionaryRef _Nonnull, void * _Nullable);
CFTypeID AXObserverGetTypeID(void);
extern AXError AXObserverCreate(pid_t application, AXObserverCallback _Nonnull callback, __attribute__((cf_returns_retained)) AXObserverRef _Nullable *outObserver);
extern AXError AXObserverCreateWithInfoCallback(pid_t application, AXObserverCallbackWithInfo _Nonnull callback, __attribute__((cf_returns_retained)) AXObserverRef _Nullable *outObserver);
extern AXError AXObserverAddNotification(AXObserverRef _Nonnull observer, AXUIElementRef _Nonnull element, CFStringRef _Nonnull notification, void * _Nullable refcon);
extern AXError AXObserverRemoveNotification(AXObserverRef _Nonnull observer, AXUIElementRef _Nonnull element, CFStringRef _Nonnull notification);
extern CFRunLoopSourceRef _Nonnull AXObserverGetRunLoopSource(AXObserverRef _Nonnull observer);

#ifdef __cplusplus
}
#endif
