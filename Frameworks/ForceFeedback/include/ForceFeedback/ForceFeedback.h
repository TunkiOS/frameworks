#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <MacTypes.h>
#include <IOKit/IOTypes.h>
#include <ForceFeedback/ForceFeedbackConstants.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kFFAPIMajorRev = 1,
    kFFAPIMinorAndBugRev = 0,
    kFFAPIStage = finalStage,
    kFFAPINonRelRev = 0
};

struct FFCONSTANTFORCE {
    LONG lMagnitude;
};
typedef struct FFCONSTANTFORCE FFCONSTANTFORCE;
typedef FFCONSTANTFORCE *PFFCONSTANTFORCE;

struct FFRAMPFORCE {
    LONG lStart;
    LONG lEnd;
};
typedef struct FFRAMPFORCE FFRAMPFORCE;
typedef FFRAMPFORCE *PFFRAMPFORCE;

struct FFPERIODIC {
    DWORD dwMagnitude;
    LONG lOffset;
    DWORD dwPhase;
    DWORD dwPeriod;
};
typedef struct FFPERIODIC FFPERIODIC;
typedef FFPERIODIC *PFFPERIODIC;

struct FFCONDITION {
    LONG lOffset;
    LONG lPositiveCoefficient;
    LONG lNegativeCoefficient;
    DWORD dwPositiveSaturation;
    DWORD dwNegativeSaturation;
    LONG lDeadBand;
};
typedef struct FFCONDITION FFCONDITION;
typedef FFCONDITION *PFFCONDITION;

struct FFCUSTOMFORCE {
    DWORD cChannels;
    DWORD dwSamplePeriod;
    DWORD cSamples;
    LPLONG rglForceData;
};
typedef struct FFCUSTOMFORCE FFCUSTOMFORCE;
typedef FFCUSTOMFORCE *PFFCUSTOMFORCE;

struct FFENVELOPE {
    DWORD dwSize;
    DWORD dwAttackLevel;
    DWORD dwAttackTime;
    DWORD dwFadeLevel;
    DWORD dwFadeTime;
};
typedef struct FFENVELOPE FFENVELOPE;
typedef FFENVELOPE *PFFENVELOPE;

struct FFEFFECT {
    DWORD dwSize;
    DWORD dwFlags;
    DWORD dwDuration;
    DWORD dwSamplePeriod;
    DWORD dwGain;
    DWORD dwTriggerButton;
    DWORD dwTriggerRepeatInterval;
    DWORD cAxes;
    LPDWORD rgdwAxes;
    LPLONG rglDirection;
    PFFENVELOPE lpEnvelope;
    DWORD cbTypeSpecificParams;
    void *lpvTypeSpecificParams;
    DWORD dwStartDelay;
};
typedef struct FFEFFECT FFEFFECT;
typedef FFEFFECT *PFFEFFECT;

struct FFEFFESCAPE {
    DWORD dwSize;
    DWORD dwCommand;
    void *lpvInBuffer;
    DWORD cbInBuffer;
    void *lpvOutBuffer;
    DWORD cbOutBuffer;
};
typedef struct FFEFFESCAPE FFEFFESCAPE;
typedef FFEFFESCAPE *PFFEFFESCAPE;

struct FFCAPABILITIES {
    NumVersion ffSpecVer;
    UInt32 supportedEffects;
    UInt32 emulatedEffects;
    UInt32 subType;
    UInt32 numFfAxes;
    UInt8 ffAxes[32];
    UInt32 storageCapacity;
    UInt32 playbackCapacity;
    NumVersion firmwareVer;
    NumVersion hardwareVer;
    NumVersion driverVer;
};
typedef struct FFCAPABILITIES FFCAPABILITIES;
typedef FFCAPABILITIES *PFFCAPABILITIES;
struct __FFDHIDDEN;
typedef struct __FFDHIDDEN *FFDeviceObjectReference;
struct __FFEHIDDEN;
typedef struct __FFEHIDDEN *FFEffectObjectReference;
extern HRESULT FFCreateDevice(io_service_t hidDevice, FFDeviceObjectReference *pDeviceReference);
extern HRESULT FFReleaseDevice(FFDeviceObjectReference deviceReference);
extern HRESULT FFIsForceFeedback(io_service_t hidDevice);
extern HRESULT FFDeviceCreateEffect(FFDeviceObjectReference deviceReference, CFUUIDRef uuidRef, FFEFFECT *pEffectDefinition, FFEffectObjectReference *pEffectReference);
extern HRESULT FFDeviceReleaseEffect(FFDeviceObjectReference deviceReference, FFEffectObjectReference effectReference);
extern HRESULT FFDeviceEscape(FFDeviceObjectReference deviceReference, FFEFFESCAPE *pFFEffectEscape);
extern HRESULT FFDeviceGetForceFeedbackState(FFDeviceObjectReference deviceReference, FFState *pFFState);
extern HRESULT FFDeviceSendForceFeedbackCommand(FFDeviceObjectReference deviceReference, FFCommandFlag flags);
extern HRESULT FFDeviceSetForceFeedbackProperty(FFDeviceObjectReference deviceReference, FFProperty property, void *pValue);
extern HRESULT FFDeviceGetForceFeedbackProperty(FFDeviceObjectReference deviceReference, FFProperty property, void *pValue, IOByteCount valueSize);
extern HRESULT FFDeviceSetCooperativeLevel(FFDeviceObjectReference deviceReference, void *taskIdentifier, FFCooperativeLevelFlag flags);
extern HRESULT FFDeviceGetForceFeedbackCapabilities(FFDeviceObjectReference deviceReference, FFCAPABILITIES *pFFCapabilities);
extern HRESULT FFEffectDownload(FFEffectObjectReference effectReference);
extern HRESULT FFEffectEscape(FFEffectObjectReference effectReference, FFEFFESCAPE *pFFEffectEscape);
extern HRESULT FFEffectGetEffectStatus(FFEffectObjectReference effectReference, FFEffectStatusFlag *pFlags);
extern HRESULT FFEffectGetParameters(FFEffectObjectReference effectReference, FFEFFECT *pFFEffect, FFEffectParameterFlag flags);
extern HRESULT FFEffectSetParameters(FFEffectObjectReference effectReference, FFEFFECT *pFFEffect, FFEffectParameterFlag flags);
extern HRESULT FFEffectStart(FFEffectObjectReference effectReference, UInt32 iterations, FFEffectStartFlag flags);
extern HRESULT FFEffectStop(FFEffectObjectReference effectReference);
extern HRESULT FFEffectUnload(FFEffectObjectReference effectReference);

#ifdef __cplusplus
}
#endif
