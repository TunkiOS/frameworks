#pragma once
#include <os/availability.h>
#include <IOSurface/IOSurfaceBase.h>
#include <IOSurface/IOSurfaceTypes.h>

#ifdef __cplusplus
extern "C" {
#endif
CF_IMPLICIT_BRIDGING_ENABLED

struct __attribute__((objc_bridge(id))) __attribute__((objc_bridge_mutable(IOSurface))) __IOSurface;
/// Memory for an image that programs and processors can share. An ``IOSurface`` object can be used as one.
typedef struct __IOSurface *IOSurfaceRef __attribute__((swift_name("IOSurfaceRef")));
/// Key for the bytes of memory to get.
extern const CFStringRef _Nonnull kIOSurfaceAllocSize API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the width in pixels.
extern const CFStringRef _Nonnull kIOSurfaceWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the height in pixels.
extern const CFStringRef _Nonnull kIOSurfaceHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes from one row of elements to the next. Usually it is worked out.
extern const CFStringRef _Nonnull kIOSurfaceBytesPerRow API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes of an element, which is 1 unless it is given.
extern const CFStringRef _Nonnull kIOSurfaceBytesPerElement API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels wide an element is, which is 1 unless it is given.
extern const CFStringRef _Nonnull kIOSurfaceElementWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels high an element is, which is 1 unless it is given.
extern const CFStringRef _Nonnull kIOSurfaceElementHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes in front of the contents.
extern const CFStringRef _Nonnull kIOSurfaceOffset API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for an array with a dictionary for each plane.
extern const CFStringRef _Nonnull kIOSurfacePlaneInfo API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the width of a plane in pixels.
extern const CFStringRef _Nonnull kIOSurfacePlaneWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the height of a plane in pixels.
extern const CFStringRef _Nonnull kIOSurfacePlaneHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes from one row of a plane to the next. Usually it is worked out.
extern const CFStringRef _Nonnull kIOSurfacePlaneBytesPerRow API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for where a plane starts in the memory. Usually that is the next free page.
extern const CFStringRef _Nonnull kIOSurfacePlaneOffset API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes that a plane takes. Usually it is worked out.
extern const CFStringRef _Nonnull kIOSurfacePlaneSize API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the address of a plane. A surface can't be made with it.
extern const CFStringRef _Nonnull kIOSurfacePlaneBase API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bits of an element of a plane, where they are no whole bytes.
extern const CFStringRef _Nonnull kIOSurfacePlaneBitsPerElement API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes of an element of a plane, which is 1 unless it is given.
extern const CFStringRef _Nonnull kIOSurfacePlaneBytesPerElement API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels wide an element of a plane is.
extern const CFStringRef _Nonnull kIOSurfacePlaneElementWidth API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels high an element of a plane is.
extern const CFStringRef _Nonnull kIOSurfacePlaneElementHeight API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how the processor's cache is used. Here it has no effect.
extern const CFStringRef _Nonnull kIOSurfaceCacheMode API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for whether every program can look the surface up by its number. Here it has no effect.
extern const CFStringRef _Nonnull kIOSurfaceIsGlobal API_DEPRECATED("No longer supported.", macos(10.6, 10.11), ios(11.0, 11.0), watchos(4.0, 4.0), tvos(11.0, 11.0));
/// Key for the code of the pixel format.
extern const CFStringRef _Nonnull kIOSurfacePixelFormat API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for whether pixels may be viewed as ones of another size, which is so unless it is given.
extern const CFStringRef _Nonnull kIOSurfacePixelSizeCastingAllowed API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for an array with the bits of each component.
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentBitDepths API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for an array with the place of each component's lowest bit.
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentBitOffsets API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for a name that helps to tell surfaces apart. It is the program's name unless it is given.
extern const CFStringRef _Nonnull kIOSurfaceName API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceComponentName : int32_t;
typedef enum IOSurfaceComponentName IOSurfaceComponentName;

/// What a component of a pixel holds.
enum IOSurfaceComponentName : int32_t {
    /// It isn't said.
    kIOSurfaceComponentNameUnknown = 0,
    /// How opaque the pixel is.
    kIOSurfaceComponentNameAlpha = 1,
    /// Red.
    kIOSurfaceComponentNameRed = 2,
    /// Green.
    kIOSurfaceComponentNameGreen = 3,
    /// Blue.
    kIOSurfaceComponentNameBlue = 4,
    /// Brightness.
    kIOSurfaceComponentNameLuma = 5,
    /// How far red is from the brightness.
    kIOSurfaceComponentNameChromaRed = 6,
    /// How far blue is from the brightness.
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
/// Key for an array of ``IOSurfaceComponentName``, one for each component.
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentNames API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceComponentType : int32_t;
typedef enum IOSurfaceComponentType IOSurfaceComponentType;

/// The kind of number a component is.
enum IOSurfaceComponentType : int32_t {
    /// It isn't said.
    kIOSurfaceComponentTypeUnknown = 0,
    /// A whole number without a sign.
    kIOSurfaceComponentTypeUnsignedInteger = 1,
    /// A whole number with a sign.
    kIOSurfaceComponentTypeSignedInteger = 2,
    /// A floating-point number.
    kIOSurfaceComponentTypeFloat = 3,
    /// A whole number with a sign that stands for one from -1 to 1.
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
/// Key for an array of ``IOSurfaceComponentType``, one for each component.
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentTypes API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceComponentRange : int32_t;
typedef enum IOSurfaceComponentRange IOSurfaceComponentRange;

/// Which of its values a component uses.
enum IOSurfaceComponentRange : int32_t {
    /// It isn't said.
    kIOSurfaceComponentRangeUnknown = 0,
    /// All values.
    kIOSurfaceComponentRangeFullRange = 1,
    /// The part that video uses, with room at both ends.
    kIOSurfaceComponentRangeVideoRange = 2,
    /// A part that leaves room for colors outside the usual ones.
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
/// Key for an array of ``IOSurfaceComponentRange``, one for each component.
extern const CFStringRef _Nonnull kIOSurfacePlaneComponentRanges API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceSubsampling : int32_t;
typedef enum IOSurfaceSubsampling IOSurfaceSubsampling;

/// How much coarser color is stored than brightness.
enum IOSurfaceSubsampling : int32_t {
    /// It isn't said.
    kIOSurfaceSubsamplingUnknown = 0,
    /// Every pixel has its own color.
    kIOSurfaceSubsamplingNone = 1,
    /// Two pixels side by side share their color.
    kIOSurfaceSubsampling422 = 2,
    /// Two by two pixels share their color.
    kIOSurfaceSubsampling420 = 3,
    /// Four pixels side by side share their color.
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
/// Key for an ``IOSurfaceSubsampling``.
extern const CFStringRef _Nonnull kIOSurfaceSubsampling API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// What `CFGetTypeID` answers for a surface.
CFTypeID IOSurfaceGetTypeID(void) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Makes a surface with some properties, or NULL if they describe none. The caller releases it.
IOSurfaceRef _Nullable IOSurfaceCreate(CFDictionaryRef _Nonnull properties) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The surface with a number, or NULL. The caller releases it. Here it finds those that this program has.
IOSurfaceRef _Nullable IOSurfaceLookup(IOSurfaceID csid) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The number of a surface.
IOSurfaceID IOSurfaceGetID(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Starts access by the processor. A lock that isn't read-only raises the seed. Gives the seed if `seed` isn't NULL.
kern_return_t IOSurfaceLock(IOSurfaceRef _Nonnull buffer, IOSurfaceLockOptions options, uint32_t * _Nullable seed) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Ends access that was started with the same options. Fails if there was none.
kern_return_t IOSurfaceUnlock(IOSurfaceRef _Nonnull buffer, IOSurfaceLockOptions options, uint32_t * _Nullable seed) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The bytes of memory that the surface has.
size_t IOSurfaceGetAllocSize(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The width in pixels.
size_t IOSurfaceGetWidth(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The height in pixels.
size_t IOSurfaceGetHeight(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The bytes of an element.
size_t IOSurfaceGetBytesPerElement(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The bytes from one row to the next.
size_t IOSurfaceGetBytesPerRow(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Where the contents start in memory. Use it between a lock and its unlock.
void * _Nonnull IOSurfaceGetBaseAddress(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The width of an element in pixels.
size_t IOSurfaceGetElementWidth(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The height of an element in pixels.
size_t IOSurfaceGetElementHeight(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The code of the pixel format that the surface was made with, or 0.
OSType IOSurfaceGetPixelFormat(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// A count that rises whenever the surface is locked for writing.
uint32_t IOSurfaceGetSeed(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// How many planes there are, which is 0 for a surface that isn't split into planes.
size_t IOSurfaceGetPlaneCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The width of a plane in pixels, or 0 if there is no such plane.
size_t IOSurfaceGetWidthOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The height of a plane in pixels, or 0 if there is no such plane.
size_t IOSurfaceGetHeightOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The bytes of an element of a plane.
size_t IOSurfaceGetBytesPerElementOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The bytes from one row of a plane to the next.
size_t IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Where a plane starts in memory, or NULL if there is no such plane.
void * _Nonnull IOSurfaceGetBaseAddressOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The width of an element of a plane in pixels.
size_t IOSurfaceGetElementWidthOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The height of an element of a plane in pixels.
size_t IOSurfaceGetElementHeightOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// How many components of a plane's elements were described.
size_t IOSurfaceGetNumberOfComponentsOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// What a component of a plane holds.
IOSurfaceComponentName IOSurfaceGetNameOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// The kind of number a component of a plane is.
IOSurfaceComponentType IOSurfaceGetTypeOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Which values a component of a plane uses.
IOSurfaceComponentRange IOSurfaceGetRangeOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// How many bits a component of a plane has.
size_t IOSurfaceGetBitDepthOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Where the bits of a component start in an element of a plane.
size_t IOSurfaceGetBitOffsetOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// How much coarser color is stored than brightness, as the surface was made with.
IOSurfaceSubsampling IOSurfaceGetSubsampling(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Key of an attached value: the color space.
extern const CFStringRef _Nonnull kIOSurfaceColorSpace API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key of an attached value: the data of an ICC profile.
extern const CFStringRef _Nonnull kIOSurfaceICCProfile API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Key of an attached value: how much brighter than white the contents get.
extern const CFStringRef _Nonnull kIOSurfaceContentHeadroom API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
/// Attaches a value to the surface under a key. This doesn't change how its memory is laid out.
void IOSurfaceSetValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The value attached under a key, or NULL. The caller releases it.
CFTypeRef _Nullable IOSurfaceCopyValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Takes away the value under a key.
void IOSurfaceRemoveValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Attaches every value of a dictionary, next to those that are there.
void IOSurfaceSetValues(IOSurfaceRef _Nonnull buffer, CFDictionaryRef _Nonnull keysAndValues) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// All attached values, with the properties it was made with under `CreationProperties`. The caller releases them.
CFDictionaryRef _Nullable IOSurfaceCopyAllValues(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Takes away the values that were attached.
void IOSurfaceRemoveAllValues(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// A new port that stands for the surface. The caller deallocates it.
mach_port_t IOSurfaceCreateMachPort(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The surface that a port stands for, or NULL. The caller releases it, and still owns the port.
IOSurfaceRef _Nullable IOSurfaceLookupFromMachPort(mach_port_t port) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The largest value that a property can have, or 0 if no limit is known.
size_t IOSurfaceGetPropertyMaximum(CFStringRef _Nonnull property) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// The number that a property's value should be a multiple of, which is 1 if any will do.
size_t IOSurfaceGetPropertyAlignment(CFStringRef _Nonnull property) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// A value rounded up to what suits a property.
size_t IOSurfaceAlignProperty(CFStringRef _Nonnull property, size_t value) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Says that this program uses the surface once more.
void IOSurfaceIncrementUseCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Ends one use by this program.
void IOSurfaceDecrementUseCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// How many uses by this program haven't ended.
int32_t IOSurfaceGetUseCount(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Whether any program uses the surface.
Boolean IOSurfaceIsInUse(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.6), ios(11.0), watchos(4.0), tvos(11.0));
/// Whether a graphics processor may view the pixels as ones of another size.
Boolean IOSurfaceAllowsPixelSizeCasting(IOSurfaceRef _Nonnull buffer) API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Changes whether the system may take the memory back, and gives the state before.
kern_return_t IOSurfaceSetPurgeable(IOSurfaceRef _Nonnull buffer, uint32_t newState, uint32_t * _Nullable oldState) API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOSurfaceMemoryLedgerTags : int;
typedef enum IOSurfaceMemoryLedgerTags IOSurfaceMemoryLedgerTags;

/// What memory is counted as.
enum IOSurfaceMemoryLedgerTags : int {
    /// Ordinary memory.
    kIOSurfaceMemoryLedgerTagDefault = 1,
    /// Memory for networking.
    kIOSurfaceMemoryLedgerTagNetwork = 2,
    /// Memory for sound and video.
    kIOSurfaceMemoryLedgerTagMedia = 3,
    /// Memory for graphics.
    kIOSurfaceMemoryLedgerTagGraphics = 4,
    /// Memory for machine learning.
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

/// How memory is counted.
enum IOSurfaceMemoryLedgerFlags : uint32_t {
    /// It isn't part of the task's footprint.
    kIOSurfaceMemoryLedgerFlagNoFootprint = (1 << 0)
};
#else
typedef uint32_t IOSurfaceMemoryLedgerFlags;

enum {
    kIOSurfaceMemoryLedgerFlagNoFootprint = (1 << 0)
};
#endif
/// Has the memory counted as another task's. Here this always fails.
kern_return_t IOSurfaceSetOwnershipIdentity(IOSurfaceRef _Nonnull buffer, task_id_token_t task_id_token, int newLedgerTag, uint32_t newLedgerOptions) API_AVAILABLE(ios(17.4), watchos(10.4), tvos(17.4), macos(14.4));

CF_IMPLICIT_BRIDGING_DISABLED
#ifdef __cplusplus
}
#endif
