#pragma once

#include <VideoToolbox/VTBase.h>
#include <CoreMedia/CMBase.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// Lets this process use the decoders for professional video formats.
VT_EXPORT void VTRegisterProfessionalVideoWorkflowVideoDecoders(void)
    API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Lets this process use the encoders for professional video formats.
VT_EXPORT void VTRegisterProfessionalVideoWorkflowVideoEncoders(void)
    API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
#pragma pack(pop)
CF_EXTERN_C_END
