#pragma once
#include <os/availability.h>
#include <CoreMediaIO/CMIOHardware.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFPlugInCOM.h>

#pragma pack(push, 4)
struct CMIOHardwarePlugInInterface;
#pragma pack(pop)
typedef struct CMIOHardwarePlugInInterface CMIOHardwarePlugInInterface;
typedef CMIOHardwarePlugInInterface **CMIOHardwarePlugInRef;

#pragma pack(push, 4)
struct API_DEPRECATED("No longer supported.", macos(10.7, 12.3)) CMIOHardwarePlugInInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    OSStatus (*Initialize)(CMIOHardwarePlugInRef);
    OSStatus (*InitializeWithObjectID)(CMIOHardwarePlugInRef, CMIOObjectID);
    OSStatus (*Teardown)(CMIOHardwarePlugInRef);
    void (*ObjectShow)(CMIOHardwarePlugInRef, CMIOObjectID);
    Boolean (*ObjectHasProperty)(CMIOHardwarePlugInRef, CMIOObjectID, const CMIOObjectPropertyAddress *);
    OSStatus (*ObjectIsPropertySettable)(CMIOHardwarePlugInRef, CMIOObjectID, const CMIOObjectPropertyAddress *, Boolean *);
    OSStatus (*ObjectGetPropertyDataSize)(CMIOHardwarePlugInRef, CMIOObjectID, const CMIOObjectPropertyAddress *, UInt32, const void *, UInt32 *);
    OSStatus (*ObjectGetPropertyData)(CMIOHardwarePlugInRef, CMIOObjectID, const CMIOObjectPropertyAddress *, UInt32, const void *, UInt32, UInt32 *, void *);
    OSStatus (*ObjectSetPropertyData)(CMIOHardwarePlugInRef, CMIOObjectID, const CMIOObjectPropertyAddress *, UInt32, const void *, UInt32, const void *);
    OSStatus (*DeviceSuspend)(CMIOHardwarePlugInRef, CMIODeviceID);
    OSStatus (*DeviceResume)(CMIOHardwarePlugInRef, CMIODeviceID);
    OSStatus (*DeviceStartStream)(CMIOHardwarePlugInRef, CMIODeviceID, CMIOStreamID);
    OSStatus (*DeviceStopStream)(CMIOHardwarePlugInRef, CMIODeviceID, CMIOStreamID);
    OSStatus (*DeviceProcessAVCCommand)(CMIOHardwarePlugInRef, CMIODeviceID, CMIODeviceAVCCommand *);
    OSStatus (*DeviceProcessRS422Command)(CMIOHardwarePlugInRef, CMIODeviceID, CMIODeviceRS422Command *);
    OSStatus (*StreamCopyBufferQueue)(CMIOHardwarePlugInRef, CMIOStreamID, CMIODeviceStreamQueueAlteredProc, void *, CMSimpleQueueRef *);
    OSStatus (*StreamDeckPlay)(CMIOHardwarePlugInRef, CMIOStreamID);
    OSStatus (*StreamDeckStop)(CMIOHardwarePlugInRef, CMIOStreamID);
    OSStatus (*StreamDeckJog)(CMIOHardwarePlugInRef, CMIOStreamID, SInt32);
    OSStatus (*StreamDeckCueTo)(CMIOHardwarePlugInRef, CMIOStreamID, Float64, Boolean);
};
#pragma pack(pop)

#ifdef __cplusplus
extern "C" {
#endif

extern OSStatus CMIOObjectCreate(CMIOHardwarePlugInRef owningPlugIn, CMIOObjectID owningObjectID, CMIOClassID classID, CMIOObjectID *objectID) API_DEPRECATED("No longer supported.", macos(10.7, 12.3));
extern OSStatus CMIOObjectsPublishedAndDied(CMIOHardwarePlugInRef owningPlugIn, CMIOObjectID owningObjectID, UInt32 numberPublishedCMIOObjects, const CMIOObjectID publishedCMIOObjects[], UInt32 numberDeadCMIOObjects, const CMIOObjectID deadCMIOObjects[]) API_DEPRECATED("No longer supported.", macos(10.7, 12.3));
extern OSStatus CMIOObjectPropertiesChanged(CMIOHardwarePlugInRef owningPlugIn, CMIOObjectID objectID, UInt32 numberAddresses, const CMIOObjectPropertyAddress addresses[]) API_DEPRECATED("No longer supported.", macos(10.7, 12.3));

#ifdef __cplusplus
}
#endif
