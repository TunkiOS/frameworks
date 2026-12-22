// Placeholder bodies for what ForceFeedback declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ForceFeedback/ForceFeedback.h>
#import <ForceFeedback/ForceFeedbackConstants.h>
#import <ForceFeedback/IOForceFeedbackLib.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ForceFeedback: %s is not implemented\n", name);
    abort();
}

HRESULT FFCreateDevice(io_service_t hidDevice, FFDeviceObjectReference *pDeviceReference) { Stop(__func__); }
HRESULT FFDeviceCreateEffect(FFDeviceObjectReference deviceReference, CFUUIDRef uuidRef, FFEFFECT *pEffectDefinition, FFEffectObjectReference *pEffectReference) { Stop(__func__); }
HRESULT FFDeviceEscape(FFDeviceObjectReference deviceReference, FFEFFESCAPE *pFFEffectEscape) { Stop(__func__); }
HRESULT FFDeviceGetForceFeedbackCapabilities(FFDeviceObjectReference deviceReference, FFCAPABILITIES *pFFCapabilities) { Stop(__func__); }
HRESULT FFDeviceGetForceFeedbackProperty(FFDeviceObjectReference deviceReference, FFProperty property, void *pValue, IOByteCount valueSize) { Stop(__func__); }
HRESULT FFDeviceGetForceFeedbackState(FFDeviceObjectReference deviceReference, FFState *pFFState) { Stop(__func__); }
HRESULT FFDeviceReleaseEffect(FFDeviceObjectReference deviceReference, FFEffectObjectReference effectReference) { Stop(__func__); }
HRESULT FFDeviceSendForceFeedbackCommand(FFDeviceObjectReference deviceReference, FFCommandFlag flags) { Stop(__func__); }
HRESULT FFDeviceSetCooperativeLevel(FFDeviceObjectReference deviceReference, void *taskIdentifier, FFCooperativeLevelFlag flags) { Stop(__func__); }
HRESULT FFDeviceSetForceFeedbackProperty(FFDeviceObjectReference deviceReference, FFProperty property, void *pValue) { Stop(__func__); }
HRESULT FFEffectDownload(FFEffectObjectReference effectReference) { Stop(__func__); }
HRESULT FFEffectEscape(FFEffectObjectReference effectReference, FFEFFESCAPE *pFFEffectEscape) { Stop(__func__); }
HRESULT FFEffectGetEffectStatus(FFEffectObjectReference effectReference, FFEffectStatusFlag *pFlags) { Stop(__func__); }
HRESULT FFEffectGetParameters(FFEffectObjectReference effectReference, FFEFFECT *pFFEffect, FFEffectParameterFlag flags) { Stop(__func__); }
HRESULT FFEffectSetParameters(FFEffectObjectReference effectReference, FFEFFECT *pFFEffect, FFEffectParameterFlag flags) { Stop(__func__); }
HRESULT FFEffectStart(FFEffectObjectReference effectReference, UInt32 iterations, FFEffectStartFlag flags) { Stop(__func__); }
HRESULT FFEffectStop(FFEffectObjectReference effectReference) { Stop(__func__); }
HRESULT FFEffectUnload(FFEffectObjectReference effectReference) { Stop(__func__); }
HRESULT FFIsForceFeedback(io_service_t hidDevice) { Stop(__func__); }
HRESULT FFReleaseDevice(FFDeviceObjectReference deviceReference) { Stop(__func__); }
