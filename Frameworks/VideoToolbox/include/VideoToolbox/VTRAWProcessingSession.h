#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreMedia/CMFormatDescription.h>
#include <VideoToolbox/VTSession.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CM_ASSUME_NONNULL_BEGIN

/// A session that turns RAW pictures into viewable ones.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTRAWProcessingSession *VTRAWProcessingSessionRef
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CM_SWIFT_NONSENDABLE;

/// Swift's unavailable initializer for RAW processing sessions.
CM_SWIFT_INIT_FOR_CF_TYPE(VTRAWProcessingSession,
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos));

/// Receives the session's processing parameters after they change.
typedef void (^VTRAWProcessingParameterChangeHandler)(CM_NULLABLE CFArrayRef newParameters)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Creates a session for RAW video of a format. The caller releases it.
VT_EXPORT OSStatus VTRAWProcessingSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CMVideoFormatDescriptionRef formatDescription,
    CM_NULLABLE CFDictionaryRef outputPixelBufferAttributes,
    CM_NULLABLE CFDictionaryRef processingSessionOptions,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTRAWProcessingSessionRef *CM_NONNULL processingSessionOut)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Ends a session, which can't be used afterwards.
VT_EXPORT void VTRAWProcessingSessionInvalidate(VTRAWProcessingSessionRef session)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// The Core Foundation type of RAW processing sessions.
VT_EXPORT CFTypeID VTRAWProcessingSessionGetTypeID(void)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Sets the block to call when the processing parameters change, or removes it with NULL.
VT_EXPORT OSStatus VTRAWProcessingSessionSetParameterChangedHandler(
    VTRAWProcessingSessionRef session,
    CM_NULLABLE VTRAWProcessingParameterChangeHandler parameterChangeHandler)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Former, misspelled name of `VTRAWProcessingSessionSetParameterChangedHandler`.
VT_EXPORT OSStatus VTRAWProcessingSessionSetParameterChangedHander(
    VTRAWProcessingSessionRef session,
    CM_NULLABLE VTRAWProcessingParameterChangeHandler parameterChangeHandler)
    CF_REFINED_FOR_SWIFT API_DEPRECATED_WITH_REPLACEMENT("VTRAWProcessingSessionSetParameterChangedHandler", macos(15.0, 26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Receives one processed picture, or NULL if processing failed.
typedef void (^VTRAWProcessingOutputHandler)(
    OSStatus status,
    CM_NULLABLE CVPixelBufferRef processedPixelBuffer)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Submits a RAW picture; the processed one goes to the block.
VT_EXPORT OSStatus VTRAWProcessingSessionProcessFrame(
    VTRAWProcessingSessionRef session,
    CVPixelBufferRef inputPixelBuffer,
    CM_NULLABLE CFDictionaryRef frameOptions,
    VTRAWProcessingOutputHandler outputHandler)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Waits until every submitted picture has been delivered.
VT_EXPORT OSStatus VTRAWProcessingSessionCompleteFrames(VTRAWProcessingSessionRef session)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Copies an array of dictionaries, one describing each parameter. The caller releases it.
VT_EXPORT OSStatus VTRAWProcessingSessionCopyProcessingParameters(
    VTRAWProcessingSessionRef session,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFArrayRef *CM_NONNULL outParameterArray)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Changes parameters, from a dictionary of new values by parameter key.
VT_EXPORT OSStatus VTRAWProcessingSessionSetProcessingParameters(
    VTRAWProcessingSessionRef session,
    CFDictionaryRef processingParameters)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// String: what identifies the parameter when setting it.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_Key
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// String: the parameter's name, for display.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_Name
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// String: an explanation of the parameter, for display.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_Description
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Boolean: whether the parameter can be used at the moment.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_Enabled
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// String: the kind of value the parameter takes.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_ValueType
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The parameter is on or off.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterValueType_Boolean
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The parameter is a whole number.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterValueType_Integer
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The parameter is a floating-point number.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterValueType_Float
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The parameter is one choice from a list.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterValueType_List
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The parameter is a group of other parameters.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterValueType_SubGroup
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Array of dictionaries: the choices of a list parameter.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_ListArray
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// String: a choice's name, for display.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterListElement_Label
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// String: an explanation of a choice, for display.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterListElement_Description
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Number: a choice's identifier, which is the parameter's value when it is chosen.
VT_EXPORT const CFStringRef kVTRAWProcessingParameterListElement_ListElementID
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Array of dictionaries: the parameters inside a group.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_SubGroup
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The greatest value the parameter takes.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_MaximumValue
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The least value the parameter takes.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_MinimumValue
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The value the parameter starts with.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_InitialValue
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The value at which the parameter has no effect.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_NeutralValue
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The value the camera recorded.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_CameraValue
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The value in use now.
VT_EXPORT const CFStringRef kVTRAWProcessingParameter_CurrentValue
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
CM_ASSUME_NONNULL_END
#pragma pack(pop)
CF_EXTERN_C_END
