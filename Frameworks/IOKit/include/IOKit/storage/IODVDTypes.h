#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDVDMediaTypeUnknown = 512,
    kDVDMediaTypeROM = 514,
    kDVDMediaTypeRAM = 515,
    kDVDMediaTypeR = 516,
    kDVDMediaTypeRW = 517,
    kDVDMediaTypePlusRW = 518,
    kDVDMediaTypePlusR = 519,
    kDVDMediaTypeHDROM = 530,
    kDVDMediaTypeHDRAM = 531,
    kDVDMediaTypeHDR = 532,
    kDVDMediaTypeHDRW = 533,
    kDVDMediaTypeMin = 512,
    kDVDMediaTypeMax = 767
};
typedef UInt32 DVDMediaType;

#define kDVDSpeedMin 0x0546
#define kDVDSpeedMax 0xFFFF

typedef UInt8 DVDCPRMRegionCode;

enum {
    kDVDCPRMRegion1 = 254,
    kDVDCPRMRegion2 = 253,
    kDVDCPRMRegion3 = 251,
    kDVDCPRMRegion4 = 247,
    kDVDCPRMRegion5 = 239,
    kDVDCPRMRegion6 = 223
};
typedef UInt8 DVDRegionalPlaybackControlScheme;

enum {
    kDVDRegionalPlaybackControlSchemePhase1 = 0,
    kDVDRegionalPlaybackControlSchemePhase2 = 1
};
typedef UInt8 DVDBookType;

enum {
    kDVDBookTypeROM = 0,
    kDVDBookTypeRAM = 1,
    kDVDBookTypeR = 2,
    kDVDBookTypeRW = 3,
    kDVDBookTypeHDROM = 4,
    kDVDBookTypeHDRAM = 5,
    kDVDBookTypeHDR = 6,
    kDVDBookTypeHDRW = 7,
    kDVDBookTypePlusRW = 9,
    kDVDBookTypePlusR = 10,
    kDVDBookTypePlusRWDoubleLayer = 13,
    kDVDBookTypePlusRDoubleLayer = 14
};
typedef UInt8 DVDKeyClass;

enum {
    kDVDKeyClassCSS_CPPM_CPRM = 0,
    kDVDKeyClassRSSA = 1
};
typedef UInt8 DVDKeyFormat;

enum {
    kDVDKeyFormatAGID_CSS = 0,
    kDVDKeyFormatChallengeKey = 1,
    kDVDKeyFormatKey1 = 2,
    kDVDKeyFormatKey2 = 3,
    kDVDKeyFormatTitleKey = 4,
    kDVDKeyFormatASF = 5,
    kDVDKeyFormatSetRegion = 6,
    kDVDKeyFormatRegionState = 8,
    kDVDKeyFormatAGID_CSS2 = 16,
    kDVDKeyFormatAGID_CPRM = 17,
    kDVDKeyFormatAGID_Invalidate = 63
};
typedef UInt8 DVDStructureFormat;

enum {
    kDVDStructureFormatPhysicalFormatInfo = 0,
    kDVDStructureFormatCopyrightInfo = 1,
    kDVDStructureFormatDiscKeyInfo = 2,
    kDVDStructureFormatManufacturingInfo = 4
};

struct DVDPhysicalFormatInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 partVersion : 4;
    UInt8 bookType : 4;
    UInt8 minimumRate : 4;
    UInt8 discSize : 4;
    UInt8 layerType : 4;
    UInt8 trackPath : 1;
    UInt8 numberOfLayers : 2;
    UInt8 reserved2 : 1;
    UInt8 trackDensity : 4;
    UInt8 linearDensity : 4;
    UInt8 zero1;
    UInt8 startingPhysicalSectorNumberOfDataArea[3];
    UInt8 zero2;
    UInt8 endPhysicalSectorNumberOfDataArea[3];
    UInt8 zero3;
    UInt8 endSectorNumberInLayerZero[3];
    UInt8 reserved1 : 7;
    UInt8 bcaFlag : 1;
    UInt8 mediaSpecific[2031];
};
typedef struct DVDPhysicalFormatInfo DVDPhysicalFormatInfo;

struct DVDCopyrightInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 copyrightProtectionSystemType;
    DVDCPRMRegionCode regionMask;
    UInt8 reserved2[2];
};
typedef struct DVDCopyrightInfo DVDCopyrightInfo;

struct DVDDiscKeyInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 discKeyStructures[2048];
};
typedef struct DVDDiscKeyInfo DVDDiscKeyInfo;

struct DVDManufacturingInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 discManufacturingInfo[2048];
};
typedef struct DVDManufacturingInfo DVDManufacturingInfo;

struct DVDAuthenticationGrantIDInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 reserved2[3];
    UInt8 reservedBits : 6;
    UInt8 grantID : 2;
};
typedef struct DVDAuthenticationGrantIDInfo DVDAuthenticationGrantIDInfo;

struct DVDChallengeKeyInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 challengeKeyValue[10];
    UInt8 reserved2[2];
};
typedef struct DVDChallengeKeyInfo DVDChallengeKeyInfo;

struct DVDKey1Info {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 key1Value[5];
    UInt8 reserved2[3];
};
typedef struct DVDKey1Info DVDKey1Info;

struct DVDKey2Info {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 key2Value[5];
    UInt8 reserved2[3];
};
typedef struct DVDKey2Info DVDKey2Info;

struct DVDTitleKeyInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 CP_MOD : 4;
    UInt8 CGMS : 2;
    UInt8 CP_SEC : 1;
    UInt8 CPM : 1;
    UInt8 titleKeyValue[5];
    UInt8 reserved2[2];
};
typedef struct DVDTitleKeyInfo DVDTitleKeyInfo;

struct DVDAuthenticationSuccessFlagInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 reserved2[3];
    UInt8 successFlag : 1;
    UInt8 reservedBits : 7;
};
typedef struct DVDAuthenticationSuccessFlagInfo DVDAuthenticationSuccessFlagInfo;

struct DVDRegionPlaybackControlInfo {
    UInt8 dataLength[2];
    UInt8 reserved[2];
    UInt8 numberUserResets : 3;
    UInt8 numberVendorResets : 3;
    UInt8 typeCode : 2;
    DVDCPRMRegionCode driveRegion;
    DVDRegionalPlaybackControlScheme rpcScheme;
    UInt8 reserved2;
};
typedef struct DVDRegionPlaybackControlInfo DVDRegionPlaybackControlInfo;

#pragma pack(push, 1)
struct DVDDiscInfo {
    UInt16 dataLength;
    UInt8 discStatus : 2;
    UInt8 stateOfLastBorder : 2;
    UInt8 erasable : 1;
    UInt8 reserved : 3;
    UInt8 reserved2;
    UInt8 numberOfBordersLSB;
    UInt8 firstRZoneNumberInLastBorderLSB;
    UInt8 lastRZoneNumberInLastBorderLSB;
    UInt8 reserved3 : 5;
    UInt8 unrestrictedUse : 1;
    UInt8 discBarCodeValid : 1;
    UInt8 reserved4 : 1;
    UInt8 reserved5;
    UInt8 numberOfBordersMSB;
    UInt8 firstRZoneNumberInLastBorderMSB;
    UInt8 lastRZoneNumberInLastBorderMSB;
    UInt8 reserved6[4];
    UInt8 reserved7[4];
    UInt8 reserved8[4];
    UInt8 discBarCode[8];
    UInt8 reserved9;
    UInt8 numberOfOPCTableEntries;
    UInt8 opcTableEntries[0];
};
#pragma pack(pop)
typedef struct DVDDiscInfo DVDDiscInfo;
typedef UInt8 DVDRZoneInfoAddressType;

enum {
    kDVDRZoneInfoAddressTypeLBA = 0,
    kDVDRZoneInfoAddressTypeRZoneNumber = 1,
    kDVDRZoneInfoAddressTypeBorderNumber = 2
};

#pragma pack(push, 1)
struct DVDRZoneInfo {
    UInt16 dataLength;
    UInt8 rzoneNumberLSB;
    UInt8 borderNumberLSB;
    UInt8 reserved;
    UInt8 reserved2 : 4;
    UInt8 copy : 1;
    UInt8 damage : 1;
    UInt8 reserved3 : 2;
    UInt8 reserved4 : 4;
    UInt8 restrictedOverwrite : 1;
    UInt8 incremental : 1;
    UInt8 blank : 1;
    UInt8 reservedRZone : 1;
    UInt8 nextWritableAddressValid : 1;
    UInt8 lastRecordedAddressValid : 1;
    UInt8 reserved5 : 6;
    UInt32 rzoneStartAddress;
    UInt32 nextWritableAddress;
    UInt32 freeBlocks;
    UInt32 blockingFactor;
    UInt32 rzoneSize;
    UInt32 lastRecordedAddress;
    UInt8 rzoneNumberMSB;
    UInt8 borderNumberMSB;
    UInt8 reserved6;
    UInt8 reserved7;
};
#pragma pack(pop)
typedef struct DVDRZoneInfo DVDRZoneInfo;

#ifdef __cplusplus
}
#endif
