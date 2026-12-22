#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOBluetooth/Bluetooth.h>
#include <ICADevices/ICADevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kICD_FileData API_UNAVAILABLE(ios) = 'file',
    kICD_MetaData API_UNAVAILABLE(ios) = 'meta',
    kICD_ThumbnailData API_UNAVAILABLE(ios) = 'thum',
    kICD_ThumbnailDataFormatJPEG API_UNAVAILABLE(ios) = 'tjpg',
    kICD_ThumbnailDataFormatTIFF API_UNAVAILABLE(ios) = 'ttif',
    kICD_ThumbnailDataFormatPNG API_UNAVAILABLE(ios) = 'tpng'
};

enum API_UNAVAILABLE(ios) {
    hasChildrenMask API_UNAVAILABLE(ios) = 1,
    hasThumbnailMask API_UNAVAILABLE(ios) = 2,
    fileLockedMask API_UNAVAILABLE(ios) = 4,
    rawImageFormatMask API_UNAVAILABLE(ios) = 8,
    fileInTempCacheMask API_UNAVAILABLE(ios) = 16,
    largeFileSizeMask API_UNAVAILABLE(ios) = 256,
    addedAfterCCCMask API_UNAVAILABLE(ios) = 32
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ObjectInfo {
    ICAObject icaObject API_UNAVAILABLE(ios);
    unsigned long reserved API_UNAVAILABLE(ios);
    ICAObjectInfo icaObjectInfo API_UNAVAILABLE(ios);
    UInt32 uniqueID API_UNAVAILABLE(ios);
    UInt32 thumbnailSize API_UNAVAILABLE(ios);
    UInt32 dataSize API_UNAVAILABLE(ios);
    UInt32 dataWidth API_UNAVAILABLE(ios);
    UInt32 dataHeight API_UNAVAILABLE(ios);
    UInt8 name[32] API_UNAVAILABLE(ios);
    UInt8 creationDate[20] API_UNAVAILABLE(ios);
    UInt32 flags API_UNAVAILABLE(ios);
    Ptr privateData API_UNAVAILABLE(ios);
    UInt64 uniqueIDFireWire API_UNAVAILABLE(ios);
    UInt32 tag API_UNAVAILABLE(ios);
    UInt64 dataSize64 API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ObjectInfo ObjectInfo API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ObjectSendMessagePB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAMessage message API_UNAVAILABLE(ios);
    UInt32 totalDataSize API_UNAVAILABLE(ios);
    UInt32 result API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ObjectSendMessagePB ICD_ObjectSendMessagePB API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenUSBDevice)(UInt32, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenUSBDeviceWithIORegPath)(UInt32, char *, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenFireWireDevice)(UInt64, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenFireWireDeviceWithIORegPath)(UInt64, char *, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenBluetoothDevice)(CFDictionaryRef, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenTCPIPDevice)(CFDictionaryRef, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_OpenMassStorageDevice)(CFStringRef, DASessionRef, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_CloseDevice)(ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_PeriodicTask)(ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_GetObjectInfo)(const ObjectInfo *, UInt32, ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_Cleanup)(ObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_GetPropertyData)(const ObjectInfo *, void *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_SetPropertyData)(const ObjectInfo *, const void *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ReadFileData)(const ObjectInfo *, UInt32, Ptr, UInt32, UInt32 *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_WriteFileData)(const ObjectInfo *, const char *, UInt32, Ptr, UInt32, UInt32 *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_SendMessage)(const ObjectInfo *, ICD_ObjectSendMessagePB *, ICDCompletion) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_AddPropertiesToCFDictionary)(ObjectInfo *, CFMutableDictionaryRef) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_WriteDataToFile)(const ObjectInfo *, FILE *, UInt32, long *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_WriteDataToFileDescriptor)(const ObjectInfo *, int, UInt32, long *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_WriteDataToFileDescriptor64)(const ObjectInfo *, int) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ReadFileData64)(const ObjectInfo *, UInt32, Ptr, UInt64, UInt64 *) API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) int ICD_main(int argc, const char *argv[]);
API_UNAVAILABLE(ios) ICAError ICDGetStandardPropertyData(const ObjectInfo *objectInfo, void *pb);
API_UNAVAILABLE(ios) ICAError ICDNewObjectInfoCreated(const ObjectInfo *parentInfo, UInt32 index, ICAObject *newICAObject);
typedef void (*ICDNewObjectCreatedCompletion)(const ObjectInfo *) API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) ICAError ICDNewObjectCreated(const ObjectInfo *parentInfo, const ObjectInfo *objectInfo, ICDNewObjectCreatedCompletion completion);
API_UNAVAILABLE(ios) ICAError ICDCopyDeviceInfoDictionary(const char *deviceName, CFDictionaryRef *theDict);
API_UNAVAILABLE(ios) ICAError ICDCreateICAThumbnailFromICNS(const char *fileName, void *thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
API_UNAVAILABLE(ios) ICAError ICDCreateICAThumbnailFromIconRef(const IconRef iconRef, void *thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
API_UNAVAILABLE(ios) ICAError ICDInitiateNotificationCallback(const void *pb) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios) ICAError ICDCreateEventDataCookie(const ICAObject object, ICAEventDataCookie *cookie);
API_UNAVAILABLE(ios) ICAError ICDConnectUSBDevice(UInt32 locationID);
API_UNAVAILABLE(ios) ICAError ICDConnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDDisconnectUSBDevice(UInt32 locationID);
API_UNAVAILABLE(ios) ICAError ICDDisconnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDConnectFWDevice(UInt64 guid);
API_UNAVAILABLE(ios) ICAError ICDConnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDDisconnectFWDevice(UInt64 guid);
API_UNAVAILABLE(ios) ICAError ICDDisconnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDConnectBluetoothDevice(CFDictionaryRef params);
API_UNAVAILABLE(ios) ICAError ICDDisconnectBluetoothDevice(CFDictionaryRef params);
API_UNAVAILABLE(ios) ICAError ICDConnectTCPIPDevice(CFDictionaryRef params);
API_UNAVAILABLE(ios) ICAError ICDDisconnectTCPIPDevice(CFDictionaryRef params);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_callback_functions {
    __ICD_OpenUSBDevice f_ICD_OpenUSBDevice API_UNAVAILABLE(ios);
    __ICD_CloseDevice f_ICD_CloseDevice API_UNAVAILABLE(ios);
    __ICD_PeriodicTask f_ICD_PeriodicTask API_UNAVAILABLE(ios);
    __ICD_GetObjectInfo f_ICD_GetObjectInfo API_UNAVAILABLE(ios);
    __ICD_Cleanup f_ICD_Cleanup API_UNAVAILABLE(ios);
    __ICD_GetPropertyData f_ICD_GetPropertyData API_UNAVAILABLE(ios);
    __ICD_SetPropertyData f_ICD_SetPropertyData API_UNAVAILABLE(ios);
    __ICD_ReadFileData f_ICD_ReadFileData API_UNAVAILABLE(ios);
    __ICD_WriteFileData f_ICD_WriteFileData API_UNAVAILABLE(ios);
    __ICD_SendMessage f_ICD_SendMessage API_UNAVAILABLE(ios);
    __ICD_AddPropertiesToCFDictionary f_ICD_AddPropertiesToCFDictionary API_UNAVAILABLE(ios);
    __ICD_OpenFireWireDevice f_ICD_OpenFireWireDevice API_UNAVAILABLE(ios);
    __ICD_OpenUSBDeviceWithIORegPath f_ICD_OpenUSBDeviceWithIORegPath API_UNAVAILABLE(ios);
    __ICD_OpenFireWireDeviceWithIORegPath f_ICD_OpenFireWireDeviceWithIORegPath API_UNAVAILABLE(ios);
    __ICD_OpenBluetoothDevice f_ICD_OpenBluetoothDevice API_UNAVAILABLE(ios);
    __ICD_OpenTCPIPDevice f_ICD_OpenTCPIPDevice API_UNAVAILABLE(ios);
    __ICD_WriteDataToFile f_ICD_WriteDataToFile API_UNAVAILABLE(ios);
    __ICD_OpenMassStorageDevice f_ICD_OpenMassStorageDevice API_UNAVAILABLE(ios);
    __ICD_WriteDataToFileDescriptor f_ICD_WriteDataToFileDescriptor API_UNAVAILABLE(ios);
    __ICD_WriteDataToFileDescriptor64 f_ICD_WriteDataToFileDescriptor64 API_UNAVAILABLE(ios);
    __ICD_ReadFileData64 f_ICD_ReadFileData64 API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_callback_functions ICD_callback_functions API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICD_callback_functions gICDCallbackFunctions;

#ifdef __cplusplus
}
#endif
