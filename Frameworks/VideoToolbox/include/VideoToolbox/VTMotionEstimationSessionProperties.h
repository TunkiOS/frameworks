#pragma once

#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push)
#pragma pack()
/// Number: the side of the blocks that get a vector each, 4 or 16 pixels.
VT_EXPORT const CFStringRef kVTMotionEstimationSessionCreationOption_MotionVectorSize
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to search several times, for better vectors in more time.
VT_EXPORT const CFStringRef kVTMotionEstimationSessionCreationOption_UseMultiPassSearch
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Former name of `kVTMotionEstimationSessionCreationOption_UseMultiPassSearch`.
VT_EXPORT const CFStringRef kVTMotionEstimationSessionCreationOption_DetectTrueMotion
    API_UNAVAILABLE(macos, ios, tvos, watchos, visionos);
/// String: a name for the session, to recognize it by when debugging.
VT_EXPORT const CFStringRef kVTMotionEstimationSessionCreationOption_Label
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
#pragma pack(pop)
CF_EXTERN_C_END
