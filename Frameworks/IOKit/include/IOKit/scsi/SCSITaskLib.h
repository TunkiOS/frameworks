#pragma once
#include <os/availability.h>
#include <IOKit/scsi/SCSITask.h>
#include <IOKit/scsi/SCSICommandDefinitions.h>
#include <IOKit/scsi/SCSICmds_INQUIRY_Definitions.h>
#include <IOKit/scsi/SCSICmds_REQUEST_SENSE_Defs.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOReturn.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOCFPlugIn.h>

#define OLD_UUIDS 1
#define kIOPropertySCSITaskUserClientInstanceGUID "SCSITaskUserClient GUID"
#define kIOPropertySCSITaskDeviceCategory "SCSITaskDeviceCategory"
#define kIOPropertySCSITaskUserClientDevice "SCSITaskUserClientDevice"
#define kIOPropertySCSITaskAuthoringDevice "SCSITaskAuthoringDevice"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kMMCDeviceTrayClosed = 0,
    kMMCDeviceTrayOpen = 1,
    kMMCDeviceTrayMask = 1
};
typedef IOAddressRange SCSITaskSGElement;
typedef void (*SCSITaskCallbackFunction)(SCSIServiceResponse, SCSITaskStatus, UInt64, void *);

struct SCSITaskInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    Boolean (*IsTaskActive)(void *);
    IOReturn (*SetTaskAttribute)(void *, SCSITaskAttribute);
    IOReturn (*GetTaskAttribute)(void *, SCSITaskAttribute *);
    IOReturn (*SetCommandDescriptorBlock)(void *, UInt8 *, UInt8);
    UInt8 (*GetCommandDescriptorBlockSize)(void *);
    IOReturn (*GetCommandDescriptorBlock)(void *, UInt8 *);
    IOReturn (*SetScatterGatherEntries)(void *, SCSITaskSGElement *, UInt8, UInt64, UInt8);
    IOReturn (*SetTimeoutDuration)(void *, UInt32);
    UInt32 (*GetTimeoutDuration)(void *);
    IOReturn (*SetTaskCompletionCallback)(void *, SCSITaskCallbackFunction, void *);
    IOReturn (*ExecuteTaskAsync)(void *);
    IOReturn (*ExecuteTaskSync)(void *, SCSI_Sense_Data *, SCSITaskStatus *, UInt64 *);
    IOReturn (*AbortTask)(void *);
    IOReturn (*GetSCSIServiceResponse)(void *, SCSIServiceResponse *);
    IOReturn (*GetTaskState)(void *, SCSITaskState *);
    IOReturn (*GetTaskStatus)(void *, SCSITaskStatus *);
    UInt64 (*GetRealizedDataTransferCount)(void *);
    IOReturn (*GetAutoSenseData)(void *, SCSI_Sense_Data *);
    IOReturn (*SetAutoSenseDataBuffer)(void *, SCSI_Sense_Data *, UInt8);
    IOReturn (*ResetForNewTask)(void *);
};
typedef struct SCSITaskInterface SCSITaskInterface;

struct SCSITaskDeviceInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    Boolean (*IsExclusiveAccessAvailable)(void *);
    IOReturn (*AddCallbackDispatcherToRunLoop)(void *, CFRunLoopRef);
    void (*RemoveCallbackDispatcherFromRunLoop)(void *);
    IOReturn (*ObtainExclusiveAccess)(void *);
    IOReturn (*ReleaseExclusiveAccess)(void *);
    SCSITaskInterface **(*CreateSCSITask)(void *);
};
typedef struct SCSITaskDeviceInterface SCSITaskDeviceInterface;

struct MMCDeviceInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*Inquiry)(void *, SCSICmd_INQUIRY_StandardData *, UInt32, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*TestUnitReady)(void *, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*GetPerformance)(void *, SCSICmdField2Bit, SCSICmdField1Bit, SCSICmdField2Bit, SCSICmdField4Byte, SCSICmdField2Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*GetConfiguration)(void *, SCSICmdField1Byte, SCSICmdField2Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ModeSense10)(void *, SCSICmdField1Bit, SCSICmdField1Bit, SCSICmdField2Bit, SCSICmdField6Bit, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*SetWriteParametersModePage)(void *, void *, SCSICmdField1Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*GetTrayState)(void *, UInt8 *);
    IOReturn (*SetTrayState)(void *, UInt8);
    IOReturn (*ReadTableOfContents)(void *, SCSICmdField1Bit, SCSICmdField4Bit, SCSICmdField1Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadDiscInformation)(void *, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadTrackInformation)(void *, SCSICmdField2Bit, SCSICmdField4Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadDVDStructure)(void *, SCSICmdField4Byte, SCSICmdField1Byte, SCSICmdField1Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    SCSITaskDeviceInterface **(*GetSCSITaskDeviceInterface)(void *);
    IOReturn (*GetPerformanceV2)(void *, SCSICmdField5Bit, SCSICmdField4Byte, SCSICmdField2Byte, SCSICmdField1Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*SetCDSpeed)(void *, SCSICmdField2Byte, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadFormatCapacities)(void *, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadDiscStructure)(void *, SCSICmdField4Bit, SCSICmdField4Byte, SCSICmdField1Byte, SCSICmdField1Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadDiscInformationV2)(void *, SCSICmdField3Bit, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*ReadTrackInformationV2)(void *, SCSICmdField1Bit, SCSICmdField2Bit, SCSICmdField4Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
    IOReturn (*SetStreaming)(void *, SCSICmdField1Byte, void *, SCSICmdField2Byte, SCSITaskStatus *, SCSI_Sense_Data *);
};
typedef struct MMCDeviceInterface MMCDeviceInterface;

#ifdef __cplusplus
}
#endif
