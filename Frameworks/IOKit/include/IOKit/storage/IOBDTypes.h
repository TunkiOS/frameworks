#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kBDMediaTypeUnknown = 768,
    kBDMediaTypeROM = 770,
    kBDMediaTypeRE = 771,
    kBDMediaTypeR = 772,
    kBDMediaTypeMin = 768,
    kBDMediaTypeMax = 1023
};
typedef UInt32 BDMediaType;

#define kBDSpeedMin 0x1126
#define kBDSpeedMax 0xFFFF

#pragma pack(push, 1)
struct BDDiscInfo {
    UInt16 dataLength;
    UInt8 discStatus : 2;
    UInt8 stateOfLastSession : 2;
    UInt8 erasable : 1;
    UInt8 dataType : 3;
    UInt8 reserved2;
    UInt8 numberOfSessionsLSB;
    UInt8 firstTrackNumberInLastSessionLSB;
    UInt8 lastTrackNumberInLastSessionLSB;
    UInt8 reserved4[2];
    UInt8 numberOfSessionsMSB;
    UInt8 firstTrackNumberInLastSessionMSB;
    UInt8 lastTrackNumberInLastSessionMSB;
    UInt8 reserved6[22];
};
#pragma pack(pop)
typedef struct BDDiscInfo BDDiscInfo;

#pragma pack(push, 1)
struct BDTrackInfo {
    UInt16 dataLength;
    UInt8 trackNumberLSB;
    UInt8 sessionNumberLSB;
    UInt8 reserved;
    UInt8 reserved2 : 5;
    UInt8 damage : 1;
    UInt8 reserved3 : 2;
    UInt8 reserved4 : 6;
    UInt8 blank : 1;
    UInt8 reservedTrack : 1;
    UInt8 nextWritableAddressValid : 1;
    UInt8 lastRecordedAddressValid : 1;
    UInt8 reserved5 : 6;
    UInt32 trackStartAddress;
    UInt32 nextWritableAddress;
    UInt32 freeBlocks;
    UInt32 clusterSize;
    UInt32 trackSize;
    UInt32 lastRecordedAddress;
    UInt8 trackNumberMSB;
    UInt8 sessionNumberMSB;
    UInt8 reserved6;
    UInt8 reserved7;
};
#pragma pack(pop)
typedef struct BDTrackInfo BDTrackInfo;

#ifdef __cplusplus
}
#endif
