#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern void MTRegisterProfessionalVideoWorkflowFormatReaders(void) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

#ifdef __cplusplus
}
#endif
