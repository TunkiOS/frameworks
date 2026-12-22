#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <MacTypes.h>
#include <IOKit/IOTypes.h>
#include <ForceFeedback/ForceFeedback.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kFFPlugInAPIMajorRev = 1,
    kFFPlugInAPIMinorAndBugRev = 0,
    kFFPlugInAPIStage = finalStage,
    kFFPlugInAPINonRelRev = 0
};
#ifndef __OBJC__

#define FFDEVICESTATE ForceFeedbackDeviceState
#define PFFDEVICESTATE ForceFeedbackDeviceStatePtr
#endif

struct ForceFeedbackDeviceState {
    UInt32 dwSize;
    UInt32 dwState;
    UInt32 dwLoad;
};
typedef struct ForceFeedbackDeviceState ForceFeedbackDeviceState;
typedef ForceFeedbackDeviceState *ForceFeedbackDeviceStatePtr;

struct ForceFeedbackVersion {
    NumVersion apiVersion;
    NumVersion plugInVersion;
};
typedef struct ForceFeedbackVersion ForceFeedbackVersion;
typedef ForceFeedbackVersion *ForceFeedbackVersionPtr;
typedef UInt32 FFEffectDownloadID;

struct IOForceFeedbackDeviceInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    HRESULT (*ForceFeedbackGetVersion)(void *, ForceFeedbackVersion *);
    HRESULT (*InitializeTerminate)(void *, NumVersion, io_object_t, boolean_t);
    HRESULT (*DestroyEffect)(void *, FFEffectDownloadID);
    HRESULT (*DownloadEffect)(void *, CFUUIDRef, FFEffectDownloadID *, FFEFFECT *, FFEffectParameterFlag);
    HRESULT (*Escape)(void *, FFEffectDownloadID, FFEFFESCAPE *);
    HRESULT (*GetEffectStatus)(void *, FFEffectDownloadID, FFEffectStatusFlag *);
    HRESULT (*GetForceFeedbackCapabilities)(void *, FFCAPABILITIES *);
    HRESULT (*GetForceFeedbackState)(void *, ForceFeedbackDeviceState *);
    HRESULT (*SendForceFeedbackCommand)(void *, FFCommandFlag);
    HRESULT (*SetProperty)(void *, FFProperty, void *);
    HRESULT (*StartEffect)(void *, FFEffectDownloadID, FFEffectStartFlag, UInt32);
    HRESULT (*StopEffect)(void *, FFEffectDownloadID);
};
typedef struct IOForceFeedbackDeviceInterface IOForceFeedbackDeviceInterface;
typedef IOForceFeedbackDeviceInterface *IOForceFeedbackDeviceInterfacePtr;

#ifdef __cplusplus
}
#endif
