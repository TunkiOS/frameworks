// Placeholder bodies for what ICADevices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ICADevices/ICADevices.h>
#import <ICADevices/ICAApplication.h>
#import <ICADevices/ICACamera.h>
#import <ICADevices/ICADevice.h>
#import <ICADevices/ICD_CameraCalls.h>
#import <ICADevices/ICD_ScannerCalls.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"IOBluetooth\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ICADevices: %s is not implemented\n", name);
    abort();
}

ICAError ICACloseSession(ICACloseSessionPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICACopyObjectData(ICACopyObjectDataPB *params, ICACompletion completionProc) { Stop(__func__); }
ICAError ICACopyObjectPropertyDictionary(ICACopyObjectPropertyDictionaryPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICACopyObjectThumbnail(ICACopyObjectThumbnailPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICADownloadFile(ICADownloadFilePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAGetDeviceList(ICAGetDeviceListPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAImportImage(ICAImportImagePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICALoadDeviceModule(ICALoadDeviceModulePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAObjectSendMessage(ICAObjectSendMessagePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAOpenSession(ICAOpenSessionPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICARegisterForEventNotification(ICARegisterForEventNotificationPB *params, ICACompletion completionProc) { Stop(__func__); }
ICAError ICAScannerCloseSession(ICAScannerCloseSessionPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAScannerGetParameters(ICAScannerGetParametersPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAScannerInitialize(ICAScannerInitializePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAScannerOpenSession(ICAScannerOpenSessionPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAScannerSetParameters(ICAScannerSetParametersPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAScannerStart(ICAScannerStartPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAScannerStatus(ICAScannerStatusPB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICASendNotification(ICASendNotificationPB *pb) { Stop(__func__); }
ICAError ICASendNotificationAndWaitForReply(ICASendNotificationPB *pb) { Stop(__func__); }
ICAError ICAShowDeviceBrowser(CFDictionaryRef options) { Stop(__func__); }
ICAError ICAUnloadDeviceModule(ICAUnloadDeviceModulePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICAUploadFile(ICAUploadFilePB *pb, ICACompletion completion) { Stop(__func__); }
ICAError ICDAddBandInfoToNotificationDictionary(CFMutableDictionaryRef dict, UInt32 width, UInt32 height, UInt32 bitsPerPixel, UInt32 bitsPerComponent, UInt32 numComponents, UInt32 endianness, UInt32 pixelDataType, UInt32 bytesPerRow, UInt32 dataStartRow, UInt32 dataNumberOfRows, UInt32 dataSize, void *dataBuffer) { Stop(__func__); }
ICAError ICDAddImageInfoToNotificationDictionary(CFMutableDictionaryRef dict, UInt32 width, UInt32 height, UInt32 bytesPerRow, UInt32 dataStartRow, UInt32 dataNumberOfRows, UInt32 dataSize, void *dataBuffer) { Stop(__func__); }
ICAError ICDConnectBluetoothDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDConnectFWDevice(UInt64 guid) { Stop(__func__); }
ICAError ICDConnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDConnectTCPIPDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDConnectUSBDevice(UInt32 locationID) { Stop(__func__); }
ICAError ICDConnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDCopyDeviceInfoDictionary(const char *deviceName, CFDictionaryRef *theDict) { Stop(__func__); }
CGColorSpaceRef ICDCreateColorSpace(UInt32 bitsPerPixel, UInt32 samplesPerPixel, ICAObject icaObject, CFStringRef colorSyncMode, CFDataRef abstractProfile, char *tmpProfilePath) { Stop(__func__); }
ICAError ICDCreateEventDataCookie(const ICAObject object, ICAEventDataCookie *cookie) { Stop(__func__); }
ICAError ICDCreateICAThumbnailFromICNS(const char *fileName, void *thumbnail) { Stop(__func__); }
ICAError ICDCreateICAThumbnailFromIconRef(const IconRef iconRef, void *thumbnail) { Stop(__func__); }
ICAError ICDDisconnectBluetoothDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDDisconnectFWDevice(UInt64 guid) { Stop(__func__); }
ICAError ICDDisconnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDDisconnectTCPIPDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDDisconnectUSBDevice(UInt32 locationID) { Stop(__func__); }
ICAError ICDDisconnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDDisposeObject(ICD_DisposeObjectPB *pb, ICDCompletion completion) { Stop(__func__); }
ICAError ICDGetStandardPropertyData(const ObjectInfo *objectInfo, void *pb) { Stop(__func__); }
ICAError ICDInitiateNotificationCallback(const void *pb) { Stop(__func__); }
ICAError ICDNewObject(ICD_NewObjectPB *pb, ICDCompletion completion) { Stop(__func__); }
ICAError ICDNewObjectCreated(const ObjectInfo *parentInfo, const ObjectInfo *objectInfo, ICDNewObjectCreatedCompletion completion) { Stop(__func__); }
ICAError ICDNewObjectInfoCreated(const ObjectInfo *parentInfo, UInt32 index, ICAObject *newICAObject) { Stop(__func__); }
ICAError ICDScannerConnectBluetoothDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDScannerConnectFWDevice(UInt64 guid) { Stop(__func__); }
ICAError ICDScannerConnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDScannerConnectTCPIPDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDScannerConnectUSBDevice(UInt32 locationID) { Stop(__func__); }
ICAError ICDScannerConnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDScannerCopyDeviceInfoDictionary(const char *deviceName, CFDictionaryRef *theDict) { Stop(__func__); }
ICAError ICDScannerCreateEventDataCookie(const ICAObject object, ICAEventDataCookie *cookie) { Stop(__func__); }
ICAError ICDScannerCreateICAThumbnailFromICNS(const char *fileName, void *thumbnail) { Stop(__func__); }
ICAError ICDScannerDisconnectBluetoothDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDScannerDisconnectFWDevice(UInt64 guid) { Stop(__func__); }
ICAError ICDScannerDisconnectFWDeviceWithIORegPath(UInt64 guid, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDScannerDisconnectTCPIPDevice(CFDictionaryRef params) { Stop(__func__); }
ICAError ICDScannerDisconnectUSBDevice(UInt32 locationID) { Stop(__func__); }
ICAError ICDScannerDisconnectUSBDeviceWithIORegPath(UInt32 locationID, io_string_t ioregPath) { Stop(__func__); }
ICAError ICDScannerGetStandardPropertyData(const ScannerObjectInfo *objectInfo, void *pb) { Stop(__func__); }
ICAError ICDScannerInitiateNotificationCallback(const void *pb) { Stop(__func__); }
ICAError ICDScannerNewObjectInfoCreated(const ScannerObjectInfo *parentInfo, UInt32 index, ICAObject *newICAObject) { Stop(__func__); }
ICAError ICDSendNotification(ICASendNotificationPB *pb) { Stop(__func__); }
ICAError ICDSendNotificationAndWaitForReply(ICASendNotificationPB *pb) { Stop(__func__); }
int ICD_ScannerMain(int argc, const char *argv[]) { Stop(__func__); }
int ICD_main(int argc, const char *argv[]) { Stop(__func__); }
