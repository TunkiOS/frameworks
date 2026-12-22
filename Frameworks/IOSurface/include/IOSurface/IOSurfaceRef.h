#pragma once
#include <os/availability.h>
#include <IOSurface/IOSurfaceBase.h>
#include <IOSurface/IOSurfaceTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __attribute__((objc_bridge_mutable(IOSurface))) __IOSurface;
typedef struct __IOSurface *IOSurfaceRef __attribute__((swift_name("IOSurfaceRef")));
extern const CFStringRef _Nonnull kIOSurfaceAllocSize API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceBytesPerRow API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceBytesPerElement API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceElementWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceElementHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceOffset API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneInfo API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneBytesPerRow API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneOffset API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneSize API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneBase API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneBitsPerElement API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneBytesPerElement API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneElementWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneElementHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceCacheMode API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceIsGlobal API_DEPRECATED("No longer supported.", macos(10.6, 10.11), ios(11.0, 11.0), watchos(4.0, 4.0), tvos(11.0, 11.0));
extern const CFStringRef _Nonnull kIOSurfacePixelFormat API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePixelSizeCastingAllowed API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentBitDepths API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentBitOffsets API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceName API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceComponentName : int32_t;
typedef enum IOSurfaceComponentName IOSurfaceComponentName;

enum IOSurfaceComponentName : int32_t {
    kIOSurfaceComponentNameUnknown = 0,
    kIOSurfaceComponentNameAlpha = 1,
    kIOSurfaceComponentNameRed = 2,
    kIOSurfaceComponentNameGreen = 3,
    kIOSurfaceComponentNameBlue = 4,
    kIOSurfaceComponentNameLuma = 5,
    kIOSurfaceComponentNameChromaRed = 6,
    kIOSurfaceComponentNameChromaBlue = 7
};
#else
typedef int32_t IOSurfaceComponentName;

enum {
    kIOSurfaceComponentNameUnknown = 0,
    kIOSurfaceComponentNameAlpha = 1,
    kIOSurfaceComponentNameRed = 2,
    kIOSurfaceComponentNameGreen = 3,
    kIOSurfaceComponentNameBlue = 4,
    kIOSurfaceComponentNameLuma = 5,
    kIOSurfaceComponentNameChromaRed = 6,
    kIOSurfaceComponentNameChromaBlue = 7
};
#endif
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentNames API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceComponentType : int32_t;
typedef enum IOSurfaceComponentType IOSurfaceComponentType;

enum IOSurfaceComponentType : int32_t {
    kIOSurfaceComponentTypeUnknown = 0,
    kIOSurfaceComponentTypeUnsignedInteger = 1,
    kIOSurfaceComponentTypeSignedInteger = 2,
    kIOSurfaceComponentTypeFloat = 3,
    kIOSurfaceComponentTypeSignedNormalized = 4
};
#else
typedef int32_t IOSurfaceComponentType;

enum {
    kIOSurfaceComponentTypeUnknown = 0,
    kIOSurfaceComponentTypeUnsignedInteger = 1,
    kIOSurfaceComponentTypeSignedInteger = 2,
    kIOSurfaceComponentTypeFloat = 3,
    kIOSurfaceComponentTypeSignedNormalized = 4
};
#endif
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentTypes API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceComponentRange : int32_t;
typedef enum IOSurfaceComponentRange IOSurfaceComponentRange;

enum IOSurfaceComponentRange : int32_t {
    kIOSurfaceComponentRangeUnknown = 0,
    kIOSurfaceComponentRangeFullRange = 1,
    kIOSurfaceComponentRangeVideoRange = 2,
    kIOSurfaceComponentRangeWideRange = 3
};
#else
typedef int32_t IOSurfaceComponentRange;

enum {
    kIOSurfaceComponentRangeUnknown = 0,
    kIOSurfaceComponentRangeFullRange = 1,
    kIOSurfaceComponentRangeVideoRange = 2,
    kIOSurfaceComponentRangeWideRange = 3
};
#endif
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentRanges API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceSubsampling : int32_t;
typedef enum IOSurfaceSubsampling IOSurfaceSubsampling;

enum IOSurfaceSubsampling : int32_t {
    kIOSurfaceSubsamplingUnknown = 0,
    kIOSurfaceSubsamplingNone = 1,
    kIOSurfaceSubsampling422 = 2,
    kIOSurfaceSubsampling420 = 3,
    kIOSurfaceSubsampling411 = 4
};
#else
typedef int32_t IOSurfaceSubsampling;

enum {
    kIOSurfaceSubsamplingUnknown = 0,
    kIOSurfaceSubsamplingNone = 1,
    kIOSurfaceSubsampling422 = 2,
    kIOSurfaceSubsampling420 = 3,
    kIOSurfaceSubsampling411 = 4
};
#endif
extern const CFStringRef _Nonnull kIOSurfaceSubsampling API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
CFTypeID IOSurfaceGetTypeID(void) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceRef _Nullable IOSurfaceCreate(CFDictionaryRef _Nonnull properties) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceRef _Nullable IOSurfaceLookup(IOSurfaceID csid) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceID IOSurfaceGetID(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
kern_return_t IOSurfaceLock(IOSurfaceRef _Nonnull buffer, IOSurfaceLockOptions options, uint32_t * _Nullable seed) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
kern_return_t IOSurfaceUnlock(IOSurfaceRef _Nonnull buffer, IOSurfaceLockOptions options, uint32_t * _Nullable seed) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetAllocSize(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetWidth(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetHeight(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetBytesPerElement(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetBytesPerRow(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void * _Nonnull IOSurfaceGetBaseAddress(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetElementWidth(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetElementHeight(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
OSType IOSurfaceGetPixelFormat(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
uint32_t IOSurfaceGetSeed(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetPlaneCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetWidthOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetHeightOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetBytesPerElementOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void * _Nonnull IOSurfaceGetBaseAddressOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetElementWidthOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetElementHeightOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetNumberOfComponentsOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceComponentName IOSurfaceGetNameOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceComponentType IOSurfaceGetTypeOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceComponentRange IOSurfaceGetRangeOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetBitDepthOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetBitOffsetOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceSubsampling IOSurfaceGetSubsampling(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceColorSpace API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceICCProfile API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
extern const CFStringRef _Nonnull kIOSurfaceContentHeadroom API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void IOSurfaceSetValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
CFTypeRef _Nullable IOSurfaceCopyValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void IOSurfaceRemoveValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void IOSurfaceSetValues(IOSurfaceRef _Nonnull buffer, CFDictionaryRef _Nonnull keysAndValues) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
CFDictionaryRef _Nullable IOSurfaceCopyAllValues(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void IOSurfaceRemoveAllValues(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
mach_port_t IOSurfaceCreateMachPort(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceRef _Nullable IOSurfaceLookupFromMachPort(mach_port_t port) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetPropertyMaximum(CFStringRef _Nonnull property) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceGetPropertyAlignment(CFStringRef _Nonnull property) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
size_t IOSurfaceAlignProperty(CFStringRef _Nonnull property, size_t value) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void IOSurfaceIncrementUseCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
void IOSurfaceDecrementUseCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
int32_t IOSurfaceGetUseCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
Boolean IOSurfaceIsInUse(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
Boolean IOSurfaceAllowsPixelSizeCasting(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
kern_return_t IOSurfaceSetPurgeable(IOSurfaceRef _Nonnull buffer, uint32_t newState, uint32_t * _Nullable oldState) API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceMemoryLedgerTags : int;
typedef enum IOSurfaceMemoryLedgerTags IOSurfaceMemoryLedgerTags;

enum IOSurfaceMemoryLedgerTags : int {
    kIOSurfaceMemoryLedgerTagDefault = 1,
    kIOSurfaceMemoryLedgerTagNetwork = 2,
    kIOSurfaceMemoryLedgerTagMedia = 3,
    kIOSurfaceMemoryLedgerTagGraphics = 4,
    kIOSurfaceMemoryLedgerTagNeural = 5
};
#else
typedef int IOSurfaceMemoryLedgerTags;

enum {
    kIOSurfaceMemoryLedgerTagDefault = 1,
    kIOSurfaceMemoryLedgerTagNetwork = 2,
    kIOSurfaceMemoryLedgerTagMedia = 3,
    kIOSurfaceMemoryLedgerTagGraphics = 4,
    kIOSurfaceMemoryLedgerTagNeural = 5
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOSurfaceMemoryLedgerFlags : uint32_t;
typedef enum IOSurfaceMemoryLedgerFlags IOSurfaceMemoryLedgerFlags;

enum IOSurfaceMemoryLedgerFlags : uint32_t {
    kIOSurfaceMemoryLedgerFlagNoFootprint = (1 << 0)
};
#else
typedef uint32_t IOSurfaceMemoryLedgerFlags;

enum {
    kIOSurfaceMemoryLedgerFlagNoFootprint = (1 << 0)
};
#endif
kern_return_t IOSurfaceSetOwnershipIdentity(IOSurfaceRef _Nonnull buffer, task_id_token_t task_id_token, int newLedgerTag, uint32_t newLedgerOptions) API_AVAILABLE(ios(17.4), watchos(10.4), tvos(17.4), macos(14.4));

#ifdef __cplusplus
}
#endif
