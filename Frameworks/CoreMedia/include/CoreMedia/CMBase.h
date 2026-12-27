#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <stdint.h>
#include <stddef.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFAvailability.h>

#define COREMEDIA_TRUE (1 && 1)
#define COREMEDIA_FALSE (0 && 1)
#define COREMEDIA_EXPORTS_USE_EXPLICIT_VISIBILITY 0

/// Marks a pointer that is never null, one that may be, and a region whose pointers never are unless they say so.
#define CM_NONNULL _Nonnull
#define CM_NULLABLE _Nullable
#define CM_ASSUME_NONNULL_BEGIN _Pragma("clang assume_nonnull begin")
#define CM_ASSUME_NONNULL_END _Pragma("clang assume_nonnull end")

/// Marks a Core Foundation type with the Objective-C class its values can be cast to.
#define CM_BRIDGED_TYPE(type) __attribute__((objc_bridge(type)))
/// Marks a parameter that receives an object the caller has to release.
#define CM_RETURNS_RETAINED_PARAMETER __attribute__((cf_returns_retained))

/// Whether Swift lets a type's values pass between threads.
#ifdef __swift__
#define CM_SWIFT_SENDABLE __attribute__((swift_attr("@Sendable")))
#define CM_SWIFT_NONSENDABLE __attribute__((swift_attr("@_nonSendable")))
#else
#define CM_SWIFT_SENDABLE
#define CM_SWIFT_NONSENDABLE
#endif

/// What Swift is to know of making objects of a Core Foundation type. Swift already offers no initializer for one, so this declares nothing.
#define CM_SWIFT_INIT_FOR_CF_TYPE(type, ...)

/// How many there are of something.
typedef CFIndex CMItemCount;
/// A place among several, from 0.
typedef CFIndex CMItemIndex;

#define COREMEDIA_USE_ALIGNED_CMBASECLASS_VERSION COREMEDIA_TRUE

/// The version of a table of functions for a kind of object.
typedef uintptr_t CMBaseClassVersion;
/// The version of a structure.
typedef uintptr_t CMStructVersion;

#define COREMEDIA_CMBASECLASS_VERSION_IS_POINTER_ALIGNED COREMEDIA_TRUE
#ifdef __OBJC__
#define COREMEDIA_USE_DERIVED_ENUMS_FOR_CONSTANTS COREMEDIA_TRUE
#else
#define COREMEDIA_USE_DERIVED_ENUMS_FOR_CONSTANTS COREMEDIA_FALSE
#endif
#define COREMEDIA_DECLARE_NULLABILITY COREMEDIA_TRUE
#define COREMEDIA_DECLARE_NULLABILITY_BEGIN_END COREMEDIA_TRUE
#define COREMEDIA_DECLARE_BRIDGED_TYPES COREMEDIA_TRUE
#define COREMEDIA_DECLARE_RETURNS_RETAINED COREMEDIA_TRUE
#define COREMEDIA_DECLARE_RETURNS_RETAINED_ON_PARAMETERS COREMEDIA_TRUE
#define COREMEDIA_DECLARE_RETURNS_NOT_RETAINED_ON_PARAMETERS COREMEDIA_TRUE
#define COREMEDIA_DECLARE_RETURNS_RETAINED_BLOCK COREMEDIA_TRUE
#define COREMEDIA_DECLARE_RELEASES_ARGUMENT COREMEDIA_TRUE

/// A number that names a track for good.
typedef int32_t CMPersistentTrackID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum : CMPersistentTrackID {
    /// No track.
    kCMPersistentTrackID_Invalid = 0
};
#else

enum {
    /// No track.
    kCMPersistentTrackID_Invalid = 0
};
#endif

#ifdef __cplusplus
}
#endif
