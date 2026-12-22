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

typedef CFIndex CMItemCount;
typedef CFIndex CMItemIndex;

#define COREMEDIA_USE_ALIGNED_CMBASECLASS_VERSION COREMEDIA_TRUE

typedef uintptr_t CMBaseClassVersion;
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

typedef int32_t CMPersistentTrackID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum : CMPersistentTrackID {
    kCMPersistentTrackID_Invalid = 0
};
#else

enum {
    kCMPersistentTrackID_Invalid = 0
};
#endif

#ifdef __cplusplus
}
#endif
