#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

#pragma pack(push, 2)
struct PEFContainerHeader {
    OSType tag1;
    OSType tag2;
    OSType architecture;
    UInt32 formatVersion;
    UInt32 dateTimeStamp;
    UInt32 oldDefVersion;
    UInt32 oldImpVersion;
    UInt32 currentVersion;
    UInt16 sectionCount;
    UInt16 instSectionCount;
    UInt32 reservedA;
};
#pragma pack(pop)
typedef struct PEFContainerHeader PEFContainerHeader;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFTag1 = 'Joy!',
    kPEFTag2 = 'peff',
    kPEFVersion = 1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFFirstSectionHeaderOffset = sizeof(PEFContainerHeader)
};

#pragma pack(push, 2)
struct PEFSectionHeader {
    SInt32 nameOffset;
    UInt32 defaultAddress;
    UInt32 totalLength;
    UInt32 unpackedLength;
    UInt32 containerLength;
    UInt32 containerOffset;
    UInt8 sectionKind;
    UInt8 shareKind;
    UInt8 alignment;
    UInt8 reservedA;
};
#pragma pack(pop)
typedef struct PEFSectionHeader PEFSectionHeader;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFCodeSection = 0,
    kPEFUnpackedDataSection = 1,
    kPEFPackedDataSection = 2,
    kPEFConstantSection = 3,
    kPEFExecDataSection = 6,
    kPEFLoaderSection = 4,
    kPEFDebugSection = 5,
    kPEFExceptionSection = 7,
    kPEFTracebackSection = 8
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFProcessShare = 1,
    kPEFGlobalShare = 4,
    kPEFProtectedShare = 5
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFPkDataZero = 0,
    kPEFPkDataBlock = 1,
    kPEFPkDataRepeat = 2,
    kPEFPkDataRepeatBlock = 3,
    kPEFPkDataRepeatZero = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFPkDataOpcodeShift = 5,
    kPEFPkDataCount5Mask = 31,
    kPEFPkDataMaxCount5 = 31,
    kPEFPkDataVCountShift = 7,
    kPEFPkDataVCountMask = 127,
    kPEFPkDataVCountEndMask = 128
};

#pragma pack(push, 2)
struct PEFLoaderInfoHeader {
    SInt32 mainSection;
    UInt32 mainOffset;
    SInt32 initSection;
    UInt32 initOffset;
    SInt32 termSection;
    UInt32 termOffset;
    UInt32 importedLibraryCount;
    UInt32 totalImportedSymbolCount;
    UInt32 relocSectionCount;
    UInt32 relocInstrOffset;
    UInt32 loaderStringsOffset;
    UInt32 exportHashOffset;
    UInt32 exportHashTablePower;
    UInt32 exportedSymbolCount;
};
#pragma pack(pop)
typedef struct PEFLoaderInfoHeader PEFLoaderInfoHeader;

#pragma pack(push, 2)
struct PEFImportedLibrary {
    UInt32 nameOffset;
    UInt32 oldImpVersion;
    UInt32 currentVersion;
    UInt32 importedSymbolCount;
    UInt32 firstImportedSymbol;
    UInt8 options;
    UInt8 reservedA;
    UInt16 reservedB;
};
#pragma pack(pop)
typedef struct PEFImportedLibrary PEFImportedLibrary;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFWeakImportLibMask = 64,
    kPEFInitLibBeforeMask = 128
};

#pragma pack(push, 2)
struct PEFImportedSymbol {
    UInt32 classAndName;
};
#pragma pack(pop)
typedef struct PEFImportedSymbol PEFImportedSymbol;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFImpSymClassShift = 24,
    kPEFImpSymNameOffsetMask = 16777215,
    kPEFImpSymMaxNameOffset = 16777215
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFCodeSymbol = 0,
    kPEFDataSymbol = 1,
    kPEFTVectorSymbol = 2,
    kPEFTOCSymbol = 3,
    kPEFGlueSymbol = 4,
    kPEFUndefinedSymbol = 15,
    kPEFWeakImportSymMask = 128
};

#pragma pack(push, 2)
struct PEFExportedSymbolHashSlot {
    UInt32 countAndStart;
};
#pragma pack(pop)
typedef struct PEFExportedSymbolHashSlot PEFExportedSymbolHashSlot;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFHashSlotSymCountShift = 18,
    kPEFHashSlotFirstKeyMask = 262143,
    kPEFHashSlotMaxSymbolCount = 16383,
    kPEFHashSlotMaxKeyIndex = 262143
};

struct PEFSplitHashWord {
    UInt16 nameLength;
    UInt16 hashValue;
};
typedef struct PEFSplitHashWord PEFSplitHashWord;

#pragma pack(push, 2)
struct PEFExportedSymbolKey {
    union {
        UInt32 fullHashWord;
        PEFSplitHashWord splitHashWord;
    } u;
};
#pragma pack(pop)
typedef struct PEFExportedSymbolKey PEFExportedSymbolKey;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFHashLengthShift = 16,
    kPEFHashValueMask = 65535,
    kPEFHashMaxLength = 65535
};

#pragma pack(push, 2)
struct PEFExportedSymbol {
    UInt32 classAndName;
    UInt32 symbolValue;
    SInt16 sectionIndex;
};
#pragma pack(pop)
typedef struct PEFExportedSymbol PEFExportedSymbol;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFExpSymClassShift = 24,
    kPEFExpSymNameOffsetMask = 16777215,
    kPEFExpSymMaxNameOffset = 16777215
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFAbsoluteExport = -2,
    kPEFReexportedImport = -3
};
typedef UInt16 PEFRelocChunk;

#pragma pack(push, 2)
struct PEFLoaderRelocationHeader {
    UInt16 sectionIndex;
    UInt16 reservedA;
    UInt32 relocCount;
    UInt32 firstRelocOffset;
};
#pragma pack(pop)
typedef struct PEFLoaderRelocationHeader PEFLoaderRelocationHeader;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocBasicOpcodeRange = 128
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocBySectDWithSkip = 0,
    kPEFRelocBySectC = 32,
    kPEFRelocBySectD = 33,
    kPEFRelocTVector12 = 34,
    kPEFRelocTVector8 = 35,
    kPEFRelocVTable8 = 36,
    kPEFRelocImportRun = 37,
    kPEFRelocSmByImport = 48,
    kPEFRelocSmSetSectC = 49,
    kPEFRelocSmSetSectD = 50,
    kPEFRelocSmBySection = 51,
    kPEFRelocIncrPosition = 64,
    kPEFRelocSmRepeat = 72,
    kPEFRelocSetPosition = 80,
    kPEFRelocLgByImport = 82,
    kPEFRelocLgRepeat = 88,
    kPEFRelocLgSetOrBySection = 90,
    kPEFRelocUndefinedOpcode = 255
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocLgBySectionSubopcode = 0,
    kPEFRelocLgSetSectCSubopcode = 1,
    kPEFRelocLgSetSectDSubopcode = 2
};

#define PEFMaskedBasicOpcodes kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectDWithSkip, kPEFRelocBySectC, kPEFRelocBySectD, kPEFRelocTVector12, kPEFRelocTVector8, kPEFRelocVTable8, kPEFRelocImportRun, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocSmByImport, kPEFRelocSmSetSectC, kPEFRelocSmSetSectD, kPEFRelocSmBySection, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocIncrPosition, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSmRepeat, kPEFRelocSetPosition, kPEFRelocSetPosition, kPEFRelocLgByImport, kPEFRelocLgByImport, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocLgRepeat, kPEFRelocLgRepeat, kPEFRelocLgSetOrBySection, kPEFRelocLgSetOrBySection, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode, kPEFRelocUndefinedOpcode

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocWithSkipMaxSkipCount = 255,
    kPEFRelocWithSkipMaxRelocCount = 63
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocRunMaxRunLength = 512
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocSmIndexMaxIndex = 511
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocIncrPositionMaxOffset = 4096
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocSmRepeatMaxChunkCount = 16,
    kPEFRelocSmRepeatMaxRepeatCount = 256
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocSetPosMaxOffset = 67108863
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocLgByImportMaxIndex = 67108863
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocLgRepeatMaxChunkCount = 16,
    kPEFRelocLgRepeatMaxRepeatCount = 4194303
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kPEFRelocLgSetOrBySectionMaxIndex = 4194303
};

#pragma pack(push, 2)
struct XLibContainerHeader {
    OSType tag1;
    OSType tag2;
    UInt32 currentFormat;
    UInt32 containerStringsOffset;
    UInt32 exportHashOffset;
    UInt32 exportKeyOffset;
    UInt32 exportSymbolOffset;
    UInt32 exportNamesOffset;
    UInt32 exportHashTablePower;
    UInt32 exportedSymbolCount;
    UInt32 fragNameOffset;
    UInt32 fragNameLength;
    UInt32 dylibPathOffset;
    UInt32 dylibPathLength;
    OSType cpuFamily;
    OSType cpuModel;
    UInt32 dateTimeStamp;
    UInt32 currentVersion;
    UInt32 oldDefVersion;
    UInt32 oldImpVersion;
};
#pragma pack(pop)
typedef struct XLibContainerHeader XLibContainerHeader;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    kXLibTag1 = (int)4031603043U,
    kVLibTag2 = 'VLib',
    kBLibTag2 = 'BLib',
    kXLibVersion = 1
};
typedef PEFExportedSymbolHashSlot XLibExportedSymbolHashSlot;
typedef PEFExportedSymbolKey XLibExportedSymbolKey;

#pragma pack(push, 2)
struct XLibExportedSymbol {
    UInt32 classAndName;
    UInt32 bpOffset;
};
#pragma pack(pop)
typedef struct XLibExportedSymbol XLibExportedSymbol;

#define IncludePEF2Declarations 0

#ifdef __cplusplus
}
#endif
