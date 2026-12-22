#pragma once
#include <os/availability.h>
#include <DiscRecording/DRCoreDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __DRTrack;
typedef struct __DRTrack *DRTrackRef;
extern CFTypeID DRTrackGetTypeID(void) API_AVAILABLE(macos(10.2));
typedef UInt32 DRTrackMessage;
typedef OSStatus (*DRTrackCallbackProc)(DRTrackRef, DRTrackMessage, void *);
struct DRTrackProductionInfo;
typedef struct DRTrackProductionInfo DRTrackProductionInfo;
extern DRTrackRef DRTrackCreate(CFDictionaryRef properties, DRTrackCallbackProc callback) API_AVAILABLE(macos(10.2));
extern void DRTrackSetProperties(DRTrackRef track, CFDictionaryRef properties) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DRTrackGetProperties(DRTrackRef track) API_AVAILABLE(macos(10.2));
extern float DRTrackSpeedTest(DRTrackRef track, UInt32 howManyMilliseconds, UInt32 howManyBytes) API_AVAILABLE(macos(10.2));
extern UInt64 DRTrackEstimateLength(DRTrackRef track) API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackLengthKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBlockSizeKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBlockTypeKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRDataFormKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRSessionFormatKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRTrackModeKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRVerificationTypeKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRDVDCopyrightInfoKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRDVDTimestampKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBufferZone1DataKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRMaxBurnSpeedKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRPreGapLengthKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRPreGapIsRequiredKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRTrackISRCKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRIndexPointsKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRAudioPreEmphasisKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRAudioFourChannelKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRSerialCopyManagementStateKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRVerificationTypeNone API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRVerificationTypeProduceAgain API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRVerificationTypeReceiveData API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRVerificationTypeChecksum API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRSCMSCopyrightFree API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRSCMSCopyrightProtectedOriginal API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRSCMSCopyrightProtectedCopy API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRNextWritableAddressKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackStartAddressKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRFreeBlocksKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackNumberKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRSessionNumberKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackTypeKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackIsEmptyKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackPacketTypeKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackPacketSizeKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackTypeInvisible API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackTypeIncomplete API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackTypeReserved API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackTypeClosed API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackPacketTypeFixed API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRTrackPacketTypeVariable API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRSubchannelDataFormKey API_AVAILABLE(macos(10.5));
extern const CFStringRef kDRSubchannelDataFormNone API_AVAILABLE(macos(10.5));
extern const CFStringRef kDRSubchannelDataFormPack API_AVAILABLE(macos(10.5));
extern const CFStringRef kDRSubchannelDataFormRaw API_AVAILABLE(macos(10.5));

enum {
    kDRBlockSizeAudio = 2352,
    kDRBlockSizeMode1Data = 2048,
    kDRBlockSizeMode2Data = 2332,
    kDRBlockSizeMode2Form1Data = 2048,
    kDRBlockSizeMode2Form2Data = 2324,
    kDRBlockSizeDVDData = 2048
};

enum {
    kDRBlockTypeAudio = 0,
    kDRBlockTypeMode1Data = 8,
    kDRBlockTypeMode2Data = 13,
    kDRBlockTypeMode2Form1Data = 10,
    kDRBlockTypeMode2Form2Data = 12,
    kDRBlockTypeDVDData = 8
};

enum {
    kDRDataFormAudio = 0,
    kDRDataFormMode1Data = 16,
    kDRDataFormMode2Data = 32,
    kDRDataFormMode2Form1Data = 32,
    kDRDataFormMode2Form2Data = 32,
    kDRDataFormDVDData = 16
};

enum {
    kDRTrackModeAudio = 0,
    kDRTrackMode1Data = 4,
    kDRTrackMode2Data = 4,
    kDRTrackMode2Form1Data = 4,
    kDRTrackMode2Form2Data = 4,
    kDRTrackModeDVDData = 5
};

enum {
    kDRSessionFormatAudio = 0,
    kDRSessionFormatMode1Data = 0,
    kDRSessionFormatCDI = 16,
    kDRSessionFormatCDXA = 32,
    kDRSessionFormatDVDData = 0
};

enum {
    kDRFlagSubchannelDataRequested = (1 << 1),
    kDRFlagNoMoreData = (1 << 0)
};

enum {
    kDRTrackMessagePreBurn = 'pre ',
    kDRTrackMessageProduceData = 'prod',
    kDRTrackMessageVerificationStarting = 'vstr',
    kDRTrackMessageVerifyData = 'vrfy',
    kDRTrackMessageVerificationDone = 'vdon',
    kDRTrackMessagePostBurn = 'post',
    kDRTrackMessageEstimateLength = 'esti',
    kDRTrackMessageProducePreGap = 'prpr',
    kDRTrackMessageVerifyPreGap = 'vrpr'
};

struct DRTrackProductionInfo {
    void *buffer;
    UInt32 reqCount;
    UInt32 actCount;
    UInt32 flags;
    UInt32 blockSize;
    UInt64 requestedAddress;
};

#ifdef __cplusplus
}
#endif
