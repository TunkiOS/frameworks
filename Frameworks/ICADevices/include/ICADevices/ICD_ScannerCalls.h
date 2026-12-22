#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOBluetooth/Bluetooth.h>
#include <ICADevices/ICADevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kICS_FileData API_UNAVAILABLE(ios) = 'file',
    kICS_MetaData API_UNAVAILABLE(ios) = 'meta',
    kICS_ThumbnailData API_UNAVAILABLE(ios) = 'thum',
    kICS_ThumbnailDataFormatJPEG API_UNAVAILABLE(ios) = 'tjpg',
    kICS_ThumbnailDataFormatTIFF API_UNAVAILABLE(ios) = 'ttif',
    kICS_ThumbnailDataFormatPNG API_UNAVAILABLE(ios) = 'tpng'
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ScannerObjectInfo {
    ICAObject icaObject API_UNAVAILABLE(ios);
    unsigned long reserved API_UNAVAILABLE(ios);
    ICAObjectInfo icaObjectInfo API_UNAVAILABLE(ios);
    UInt32 uniqueID API_UNAVAILABLE(ios);
    UInt64 uniqueIDFireWire API_UNAVAILABLE(ios);
    UInt32 thumbnailSize API_UNAVAILABLE(ios);
    UInt32 dataSize API_UNAVAILABLE(ios);
    UInt32 dataWidth API_UNAVAILABLE(ios);
    UInt32 dataHeight API_UNAVAILABLE(ios);
    UInt8 name[32] API_UNAVAILABLE(ios);
    UInt8 creationDate[20] API_UNAVAILABLE(ios);
    UInt32 flags API_UNAVAILABLE(ios);
    Ptr privateData API_UNAVAILABLE(ios);
    UInt32 tag API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ScannerObjectInfo ScannerObjectInfo API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerObjectSendMessagePB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAMessage message API_UNAVAILABLE(ios);
    UInt32 totalDataSize API_UNAVAILABLE(ios);
    UInt32 result API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerObjectSendMessagePB ICD_ScannerObjectSendMessagePB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerOpenSessionPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerOpenSessionPB ICD_ScannerOpenSessionPB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerCloseSessionPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerCloseSessionPB ICD_ScannerCloseSessionPB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerInitializePB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerInitializePB ICD_ScannerInitializePB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerGetParametersPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
    CFMutableDictionaryRef theDict API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerGetParametersPB ICD_ScannerGetParametersPB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerSetParametersPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
    CFMutableDictionaryRef theDict API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerSetParametersPB ICD_ScannerSetParametersPB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerStatusPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
    UInt32 status API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerStatusPB ICD_ScannerStatusPB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_ScannerStartPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAConnectionID connectionID API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_ScannerStartPB ICD_ScannerStartPB API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenUSBDevice)(UInt32, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenUSBDeviceWithIORegPath)(UInt32, char *, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenFireWireDevice)(UInt64, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenFireWireDeviceWithIORegPath)(UInt64, char *, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenBluetoothDevice)(CFDictionaryRef, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenTCPIPDevice)(CFDictionaryRef, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenMassStorageDevice)(CFStringRef, DASessionRef, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerCloseDevice)(ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerPeriodicTask)(ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerGetObjectInfo)(const ScannerObjectInfo *, UInt32, ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerCleanup)(ScannerObjectInfo *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerGetPropertyData)(const ScannerObjectInfo *, void *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerSetPropertyData)(const ScannerObjectInfo *, const void *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerReadFileData)(const ScannerObjectInfo *, UInt32, Ptr, UInt32, UInt32 *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerReadFileData64)(const ScannerObjectInfo *, UInt32, Ptr, UInt64, UInt64 *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerWriteFileData)(const ScannerObjectInfo *, const char *, UInt32, Ptr, UInt32, UInt32 *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerSendMessage)(const ScannerObjectInfo *, ICD_ScannerObjectSendMessagePB *, ICDCompletion) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerAddPropertiesToCFDictionary)(ScannerObjectInfo *, CFMutableDictionaryRef) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerOpenSession)(const ScannerObjectInfo *, ICD_ScannerOpenSessionPB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerCloseSession)(const ScannerObjectInfo *, ICD_ScannerCloseSessionPB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerInitialize)(const ScannerObjectInfo *, ICD_ScannerInitializePB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerGetParameters)(const ScannerObjectInfo *, ICD_ScannerGetParametersPB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerSetParameters)(const ScannerObjectInfo *, ICD_ScannerSetParametersPB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerStatus)(const ScannerObjectInfo *, ICD_ScannerStatusPB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerStart)(const ScannerObjectInfo *, ICD_ScannerStartPB *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerWriteDataToFile)(const ScannerObjectInfo *, FILE *, UInt32, long *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerWriteDataToFileDescriptor)(const ScannerObjectInfo *, int, UInt32, long *) API_UNAVAILABLE(ios);
typedef ICAError (*__ICD_ScannerWriteDataToFileDescriptor64)(const ScannerObjectInfo *, int) API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_Scannerscanner_callback_functions {
    __ICD_ScannerOpenUSBDevice f_ICD_ScannerOpenUSBDevice API_UNAVAILABLE(ios);
    __ICD_ScannerOpenUSBDeviceWithIORegPath f_ICD_ScannerOpenUSBDeviceWithIORegPath API_UNAVAILABLE(ios);
    __ICD_ScannerCloseDevice f_ICD_ScannerCloseDevice API_UNAVAILABLE(ios);
    __ICD_ScannerPeriodicTask f_ICD_ScannerPeriodicTask API_UNAVAILABLE(ios);
    __ICD_ScannerGetObjectInfo f_ICD_ScannerGetObjectInfo API_UNAVAILABLE(ios);
    __ICD_ScannerCleanup f_ICD_ScannerCleanup API_UNAVAILABLE(ios);
    __ICD_ScannerGetPropertyData f_ICD_ScannerGetPropertyData API_UNAVAILABLE(ios);
    __ICD_ScannerSetPropertyData f_ICD_ScannerSetPropertyData API_UNAVAILABLE(ios);
    __ICD_ScannerReadFileData f_ICD_ScannerReadFileData API_UNAVAILABLE(ios);
    __ICD_ScannerWriteFileData f_ICD_ScannerWriteFileData API_UNAVAILABLE(ios);
    __ICD_ScannerSendMessage f_ICD_ScannerSendMessage API_UNAVAILABLE(ios);
    __ICD_ScannerAddPropertiesToCFDictionary f_ICD_ScannerAddPropertiesToCFDictionary API_UNAVAILABLE(ios);
    __ICD_ScannerOpenFireWireDevice f_ICD_ScannerOpenFireWireDevice API_UNAVAILABLE(ios);
    __ICD_ScannerOpenFireWireDeviceWithIORegPath f_ICD_ScannerOpenFireWireDeviceWithIORegPath API_UNAVAILABLE(ios);
    __ICD_ScannerOpenSession f_ICD_ScannerOpenSession API_UNAVAILABLE(ios);
    __ICD_ScannerCloseSession f_ICD_ScannerCloseSession API_UNAVAILABLE(ios);
    __ICD_ScannerInitialize f_ICD_ScannerInitialize API_UNAVAILABLE(ios);
    __ICD_ScannerGetParameters f_ICD_ScannerGetParameters API_UNAVAILABLE(ios);
    __ICD_ScannerSetParameters f_ICD_ScannerSetParameters API_UNAVAILABLE(ios);
    __ICD_ScannerStatus f_ICD_ScannerStatus API_UNAVAILABLE(ios);
    __ICD_ScannerStart f_ICD_ScannerStart API_UNAVAILABLE(ios);
    __ICD_ScannerOpenBluetoothDevice f_ICD_ScannerOpenBluetoothDevice API_UNAVAILABLE(ios);
    __ICD_ScannerOpenTCPIPDevice f_ICD_ScannerOpenTCPIPDevice API_UNAVAILABLE(ios);
    __ICD_ScannerWriteDataToFile f_ICD_ScannerWriteDataToFile API_UNAVAILABLE(ios);
    __ICD_ScannerOpenMassStorageDevice f_ICD_ScannerOpenMassStorageDevice API_UNAVAILABLE(ios);
    __ICD_ScannerWriteDataToFileDescriptor f_ICD_ScannerWriteDataToFileDescriptor API_UNAVAILABLE(ios);
    __ICD_ScannerWriteDataToFileDescriptor64 f_ICD_ScannerWriteDataToFileDescriptor64 API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_Scannerscanner_callback_functions ICD_scanner_callback_functions API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICD_scanner_callback_functions gICDScannerCallbackFunctions;
API_UNAVAILABLE(ios) int ICD_ScannerMain(int argc, const char *argv[]);
API_UNAVAILABLE(ios) ICAError ICDScannerGetStandardPropertyData(const ScannerObjectInfo *objectInfo, void *pb);
API_UNAVAILABLE(ios) ICAError ICDScannerNewObjectInfoCreated(const ScannerObjectInfo *parentInfo, UInt32 index, ICAObject *newICAObject);
API_UNAVAILABLE(ios) ICAError ICDScannerCopyDeviceInfoDictionary(const char *deviceName, CFDictionaryRef *theDict);
API_UNAVAILABLE(ios) ICAError ICDScannerCreateICAThumbnailFromICNS(const char *fileName, void *thumbnail) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
API_UNAVAILABLE(ios) ICAError ICDScannerInitiateNotificationCallback(const void *pb) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios) ICAError ICDScannerCreateEventDataCookie(const ICAObject object, ICAEventDataCookie *cookie);
API_UNAVAILABLE(ios) ICAError ICDScannerConnectUSBDevice(UInt32 locationID);
API_UNAVAILABLE(ios) ICAError ICDScannerConnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDScannerDisconnectUSBDevice(UInt32 locationID);
API_UNAVAILABLE(ios) ICAError ICDScannerDisconnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDScannerConnectFWDevice(UInt64 guid);
API_UNAVAILABLE(ios) ICAError ICDScannerConnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDScannerDisconnectFWDevice(UInt64 guid);
API_UNAVAILABLE(ios) ICAError ICDScannerDisconnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath);
API_UNAVAILABLE(ios) ICAError ICDScannerConnectBluetoothDevice(CFDictionaryRef params);
API_UNAVAILABLE(ios) ICAError ICDScannerDisconnectBluetoothDevice(CFDictionaryRef params);
API_UNAVAILABLE(ios) ICAError ICDScannerConnectTCPIPDevice(CFDictionaryRef params);
API_UNAVAILABLE(ios) ICAError ICDScannerDisconnectTCPIPDevice(CFDictionaryRef params);

#ifdef __cplusplus
}
#endif
