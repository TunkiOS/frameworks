#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/storage/IOStorageDeviceCharacteristics.h>
#include <TargetConditionals.h>

#define kIOMessageTrayStateChange 0x69000035
#define kIOMessageTrayStateHasChanged kIOMessageTrayStateChange

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kMessageTrayStateChangeRequestAccepted = 0,
    kMessageTrayStateChangeRequestRejected = 1
};

#define kIOMessageMediaAccessChange 0x69000036

enum {
    kMessageDeterminingMediaPresence = 0,
    kMessageFoundMedia = 1,
    kMessageMediaTypeDetermined = 2
};

#define kIOPropertySupportedCDFeatures kIOPropertySupportedCDFeaturesKey
#define kIOPropertySupportedDVDFeatures kIOPropertySupportedDVDFeaturesKey
#define kIOPropertySupportedBDFeatures kIOPropertySupportedBDFeaturesKey
#define kIOPropertyLowPowerPolling "Low Power Polling"

typedef UInt32 CDFeatures;

enum {
    kCDFeaturesAnalogAudioBit = 0,
    kCDFeaturesReadStructuresBit = 1,
    kCDFeaturesWriteOnceBit = 2,
    kCDFeaturesReWriteableBit = 3,
    kCDFeaturesCDDAStreamAccurateBit = 4,
    kCDFeaturesPacketWriteBit = 5,
    kCDFeaturesTAOWriteBit = 6,
    kCDFeaturesSAOWriteBit = 7,
    kCDFeaturesRawWriteBit = 8,
    kCDFeaturesTestWriteBit = 9,
    kCDFeaturesBUFWriteBit = 10
};

enum {
    kCDFeaturesAnalogAudioMask = (1 << kCDFeaturesAnalogAudioBit),
    kCDFeaturesReadStructuresMask = (1 << kCDFeaturesReadStructuresBit),
    kCDFeaturesWriteOnceMask = (1 << kCDFeaturesWriteOnceBit),
    kCDFeaturesReWriteableMask = (1 << kCDFeaturesReWriteableBit),
    kCDFeaturesCDDAStreamAccurateMask = (1 << kCDFeaturesCDDAStreamAccurateBit),
    kCDFeaturesPacketWriteMask = (1 << kCDFeaturesPacketWriteBit),
    kCDFeaturesTAOWriteMask = (1 << kCDFeaturesTAOWriteBit),
    kCDFeaturesSAOWriteMask = (1 << kCDFeaturesSAOWriteBit),
    kCDFeaturesRawWriteMask = (1 << kCDFeaturesRawWriteBit),
    kCDFeaturesTestWriteMask = (1 << kCDFeaturesTestWriteBit),
    kCDFeaturesBUFWriteMask = (1 << kCDFeaturesBUFWriteBit)
};
typedef UInt32 DVDFeatures;

enum {
    kDVDFeaturesCSSBit = 0,
    kDVDFeaturesReadStructuresBit = 1,
    kDVDFeaturesWriteOnceBit = 2,
    kDVDFeaturesRandomWriteableBit = 3,
    kDVDFeaturesReWriteableBit = 4,
    kDVDFeaturesTestWriteBit = 5,
    kDVDFeaturesBUFWriteBit = 6,
    kDVDFeaturesPlusRBit = 7,
    kDVDFeaturesPlusRWBit = 8,
    kDVDFeaturesHDReadBit = 9,
    kDVDFeaturesHDRBit = 10,
    kDVDFeaturesHDRAMBit = 11,
    kDVDFeaturesHDRWBit = 12
};

enum {
    kDVDFeaturesCSSMask = (1 << kDVDFeaturesCSSBit),
    kDVDFeaturesReadStructuresMask = (1 << kDVDFeaturesReadStructuresBit),
    kDVDFeaturesWriteOnceMask = (1 << kDVDFeaturesWriteOnceBit),
    kDVDFeaturesRandomWriteableMask = (1 << kDVDFeaturesRandomWriteableBit),
    kDVDFeaturesReWriteableMask = (1 << kDVDFeaturesReWriteableBit),
    kDVDFeaturesTestWriteMask = (1 << kDVDFeaturesTestWriteBit),
    kDVDFeaturesBUFWriteMask = (1 << kDVDFeaturesBUFWriteBit),
    kDVDFeaturesPlusRMask = (1 << kDVDFeaturesPlusRBit),
    kDVDFeaturesPlusRWMask = (1 << kDVDFeaturesPlusRWBit),
    kDVDFeaturesHDReadMask = (1 << kDVDFeaturesHDReadBit),
    kDVDFeaturesHDRMask = (1 << kDVDFeaturesHDRBit),
    kDVDFeaturesHDRAMMask = (1 << kDVDFeaturesHDRAMBit),
    kDVDFeaturesHDRWMask = (1 << kDVDFeaturesHDRWBit)
};
typedef UInt32 BDFeatures;

enum {
    kBDFeaturesReadBit = 0,
    kBDFeaturesWriteBit = 1
};

enum {
    kBDFeaturesReadMask = (1 << kBDFeaturesReadBit),
    kBDFeaturesWriteMask = (1 << kBDFeaturesWriteBit)
};

enum {
    kDiscStatusEmpty = 0,
    kDiscStatusIncomplete = 1,
    kDiscStatusComplete = 2,
    kDiscStatusOther = 3,
    kDiscStatusMask = 3,
    kDiscStatusErasableMask = 16
};

#ifdef __cplusplus
}
#endif
