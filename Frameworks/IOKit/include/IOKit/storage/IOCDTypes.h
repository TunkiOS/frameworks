#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <libkern/OSByteOrder.h>

typedef struct {
    UInt8 minute;
    UInt8 second;
    UInt8 frame;
} CDMSF;

#define kCDMCNMaxLength 13
#define kCDISRCMaxLength 12

typedef char CDMCN[14];
typedef char CDISRC[13];

#define kCDAudioStatusUnsupported 0x00
#define kCDAudioStatusActive 0x11
#define kCDAudioStatusPaused 0x12
#define kCDAudioStatusSuccess 0x13
#define kCDAudioStatusFailure 0x14
#define kCDAudioStatusNone 0x15

typedef struct {
    UInt8 status;
    struct {
        CDMSF time;
        struct {
            UInt8 index;
            UInt8 number;
            CDMSF time;
        } track;
    } position;
} CDAudioStatus;

typedef struct {
    UInt8 session;
    UInt8 control : 4;
    UInt8 adr : 4;
    UInt8 tno;
    UInt8 point;
    CDMSF address;
    UInt8 zero;
    CDMSF p;
} CDTOCDescriptor;

#pragma pack(push, 1)
typedef struct {
    UInt16 length;
    UInt8 sessionFirst;
    UInt8 sessionLast;
    CDTOCDescriptor descriptors[0];
} CDTOC;
#pragma pack(pop)

typedef enum {
    kCDSectorAreaSync = 128,
    kCDSectorAreaHeader = 32,
    kCDSectorAreaSubHeader = 64,
    kCDSectorAreaUser = 16,
    kCDSectorAreaAuxiliary = 8,
    kCDSectorAreaErrorFlags = 2,
    kCDSectorAreaSubChannel = 1,
    kCDSectorAreaSubChannelQ = 4
} CDSectorArea;

typedef enum {
    kCDSectorTypeUnknown = 0,
    kCDSectorTypeCDDA = 1,
    kCDSectorTypeMode1 = 2,
    kCDSectorTypeMode2 = 3,
    kCDSectorTypeMode2Form1 = 4,
    kCDSectorTypeMode2Form2 = 5,
    kCDSectorTypeCount = 6
} CDSectorType;

typedef enum {
    kCDSectorSizeCDDA = 2352,
    kCDSectorSizeMode1 = 2048,
    kCDSectorSizeMode2 = 2336,
    kCDSectorSizeMode2Form1 = 2048,
    kCDSectorSizeMode2Form2 = 2328,
    kCDSectorSizeWhole = 2352
} CDSectorSize;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCDMediaTypeUnknown = 256,
    kCDMediaTypeROM = 258,
    kCDMediaTypeR = 260,
    kCDMediaTypeRW = 261,
    kCDMediaTypeMin = 256,
    kCDMediaTypeMax = 511
};
typedef UInt32 CDMediaType;

#define kCDSpeedMin 0x00B0
#define kCDSpeedMax 0xFFFF

typedef UInt8 CDTOCFormat;

enum {
    kCDTOCFormatTOC = 2,
    kCDTOCFormatPMA = 3,
    kCDTOCFormatATIP = 4,
    kCDTOCFormatTEXT = 5
};

struct CDPMADescriptor {
    UInt8 reserved;
    UInt8 control : 4;
    UInt8 adr : 4;
    UInt8 tno;
    UInt8 point;
    CDMSF address;
    UInt8 zero;
    CDMSF p;
};
typedef struct CDPMADescriptor CDPMADescriptor;

#pragma pack(push, 1)
struct CDPMA {
    UInt16 dataLength;
    UInt8 reserved;
    UInt8 reserved2;
    CDPMADescriptor descriptors[0];
};
#pragma pack(pop)
typedef struct CDPMA CDPMA;

#pragma pack(push, 1)
struct CDATIP {
    UInt16 dataLength;
    UInt8 reserved[2];
    UInt8 referenceSpeed : 3;
    UInt8 reserved3 : 1;
    UInt8 indicativeTargetWritingPower : 3;
    UInt8 reserved2 : 1;
    UInt8 reserved5 : 6;
    UInt8 unrestrictedUse : 1;
    UInt8 reserved4 : 1;
    UInt8 a3Valid : 1;
    UInt8 a2Valid : 1;
    UInt8 a1Valid : 1;
    UInt8 discSubType : 3;
    UInt8 discType : 1;
    UInt8 reserved6 : 1;
    UInt8 reserved7;
    CDMSF startTimeOfLeadIn;
    UInt8 reserved8;
    CDMSF lastPossibleStartTimeOfLeadOut;
    UInt8 reserved9;
    UInt8 a1[3];
    UInt8 reserved10;
    UInt8 a2[3];
    UInt8 reserved11;
    UInt8 a3[3];
    UInt8 reserved12;
};
#pragma pack(pop)
typedef struct CDATIP CDATIP;

struct CDTEXTDescriptor {
    UInt8 packType;
    UInt8 trackNumber;
    UInt8 sequenceNumber;
    UInt8 characterPosition : 4;
    UInt8 blockNumber : 3;
    UInt8 doubleByteCharacterCode : 1;
    UInt8 textData[12];
    UInt8 reserved[2];
};
typedef struct CDTEXTDescriptor CDTEXTDescriptor;

#pragma pack(push, 1)
struct CDTEXT {
    UInt16 dataLength;
    UInt8 reserved;
    UInt8 reserved2;
    CDTEXTDescriptor descriptors[0];
};
#pragma pack(pop)
typedef struct CDTEXT CDTEXT;

#pragma pack(push, 1)
struct CDDiscInfo {
    UInt16 dataLength;
    UInt8 discStatus : 2;
    UInt8 stateOfLastSession : 2;
    UInt8 erasable : 1;
    UInt8 reserved : 3;
    UInt8 numberOfFirstTrack;
    UInt8 numberOfSessionsLSB;
    UInt8 firstTrackNumberInLastSessionLSB;
    UInt8 lastTrackNumberInLastSessionLSB;
    UInt8 reserved3 : 5;
    UInt8 unrestrictedUse : 1;
    UInt8 discBarCodeValid : 1;
    UInt8 discIdentificationValid : 1;
    UInt8 discType;
    UInt8 numberOfSessionsMSB;
    UInt8 firstTrackNumberInLastSessionMSB;
    UInt8 lastTrackNumberInLastSessionMSB;
    UInt32 discIdentification;
    UInt8 reserved7;
    CDMSF lastSessionLeadInStartTime;
    UInt8 reserved8;
    CDMSF lastPossibleStartTimeOfLeadOut;
    UInt8 discBarCode[8];
    UInt8 reserved9;
    UInt8 numberOfOPCTableEntries;
    UInt8 opcTableEntries[0];
};
#pragma pack(pop)
typedef struct CDDiscInfo CDDiscInfo;
typedef UInt8 CDTrackInfoAddressType;

enum {
    kCDTrackInfoAddressTypeLBA = 0,
    kCDTrackInfoAddressTypeTrackNumber = 1,
    kCDTrackInfoAddressTypeSessionNumber = 2
};

#pragma pack(push, 1)
struct CDTrackInfo {
    UInt16 dataLength;
    UInt8 trackNumberLSB;
    UInt8 sessionNumberLSB;
    UInt8 reserved;
    UInt8 trackMode : 4;
    UInt8 copy : 1;
    UInt8 damage : 1;
    UInt8 reserved3 : 2;
    UInt8 dataMode : 4;
    UInt8 fixedPacket : 1;
    UInt8 packet : 1;
    UInt8 blank : 1;
    UInt8 reservedTrack : 1;
    UInt8 nextWritableAddressValid : 1;
    UInt8 lastRecordedAddressValid : 1;
    UInt8 reserved5 : 6;
    UInt32 trackStartAddress;
    UInt32 nextWritableAddress;
    UInt32 freeBlocks;
    UInt32 fixedPacketSize;
    UInt32 trackSize;
    UInt32 lastRecordedAddress;
    UInt8 trackNumberMSB;
    UInt8 sessionNumberMSB;
    UInt8 reserved6;
    UInt8 reserved7;
};
#pragma pack(pop)
typedef struct CDTrackInfo CDTrackInfo;

#ifdef __cplusplus
}
#endif
