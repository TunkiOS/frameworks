#pragma once
#include <os/availability.h>
#include <ICADevices/ICD_CameraCalls.h>
#include <ICADevices/ICD_ScannerCalls.h>
#include <ICADevices/ICAApplication.h>
#include <CoreGraphics/CGColorSpace.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern const CFStringRef kICUTTypeRaw API_AVAILABLE(macos(10.6));

struct API_UNAVAILABLE(ios) ICARawFileHeader {
    UInt32 imageDataOffset API_UNAVAILABLE(ios);
    UInt32 version API_UNAVAILABLE(ios);
    UInt32 imageWidth API_UNAVAILABLE(ios);
    UInt32 imageHeight API_UNAVAILABLE(ios);
    UInt32 bytesPerRow API_UNAVAILABLE(ios);
    UInt32 numberOfComponents API_UNAVAILABLE(ios);
    UInt32 bitsPerComponent API_UNAVAILABLE(ios);
    UInt32 bitsPerPixel API_UNAVAILABLE(ios);
    UInt32 cgColorSpaceModel API_UNAVAILABLE(ios);
    UInt32 bitmapInfo API_UNAVAILABLE(ios);
    UInt32 orientation API_UNAVAILABLE(ios);
    UInt32 dpi API_UNAVAILABLE(ios);
    char colorSyncModeStr[64] API_UNAVAILABLE(ios);
};
typedef struct ICARawFileHeader ICARawFileHeader API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) CGColorSpaceRef ICDCreateColorSpace(UInt32 bitsPerPixel, UInt32 samplesPerPixel, ICAObject icaObject, CFStringRef colorSyncMode, CFDataRef abstractProfile, char *tmpProfilePath);
API_UNAVAILABLE(ios) ICAError ICDAddImageInfoToNotificationDictionary(CFMutableDictionaryRef dict, UInt32 width, UInt32 height, UInt32 bytesPerRow, UInt32 dataStartRow, UInt32 dataNumberOfRows, UInt32 dataSize, void *dataBuffer);
API_UNAVAILABLE(ios) ICAError ICDAddBandInfoToNotificationDictionary(CFMutableDictionaryRef dict, UInt32 width, UInt32 height, UInt32 bitsPerPixel, UInt32 bitsPerComponent, UInt32 numComponents, UInt32 endianness, UInt32 pixelDataType, UInt32 bytesPerRow, UInt32 dataStartRow, UInt32 dataNumberOfRows, UInt32 dataSize, void *dataBuffer);
API_UNAVAILABLE(ios) ICAError ICDSendNotification(ICASendNotificationPB *pb);
API_UNAVAILABLE(ios) ICAError ICDSendNotificationAndWaitForReply(ICASendNotificationPB *pb);

#ifdef __cplusplus
}
#endif
