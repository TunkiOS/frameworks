#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    itlcShowIcon = 7,
    itlcDualCaret = 6,
    itlcSysDirection = 15
};

enum {
    itlcDisableKeyScriptSync = 3
};

enum {
    itlcDisableKeyScriptSyncMask = 1 << itlcDisableKeyScriptSync
};

enum {
    tokLeftQuote = 1,
    tokRightQuote = 2,
    tokLeadPlacer = 3,
    tokLeader = 4,
    tokNonLeader = 5,
    tokZeroLead = 6,
    tokPercent = 7,
    tokPlusSign = 8,
    tokMinusSign = 9,
    tokThousands = 10,
    tokReserved = 11,
    tokSeparator = 12,
    tokEscape = 13,
    tokDecPoint = 14,
    tokEPlus = 15,
    tokEMinus = 16,
    tokMaxSymbols = 31,
    curNumberPartsVersion = 1
};

enum {
    currSymLead = 16,
    currNegSym = 32,
    currTrailingZ = 64,
    currLeadingZ = 128
};

enum {
    mdy = 0,
    dmy = 1,
    ymd = 2,
    myd = 3,
    dym = 4,
    ydm = 5
};
typedef SInt8 DateOrders;

enum {
    timeCycle24 = 0,
    timeCycleZero = 1,
    timeCycle12 = 255,
    zeroCycle = 1,
    longDay = 0,
    longWeek = 1,
    longMonth = 2,
    longYear = 3,
    supDay = 1,
    supWeek = 2,
    supMonth = 4,
    supYear = 8,
    dayLdingZ = 32,
    mntLdingZ = 64,
    century = 128,
    secLeadingZ = 32,
    minLeadingZ = 64,
    hrLeadingZ = 128
};

struct OffPair {
    short offFirst;
    short offSecond;
};
typedef struct OffPair OffPair;
typedef OffPair OffsetTable[3];

struct Intl0Rec {
    char decimalPt;
    char thousSep;
    char listSep;
    char currSym1;
    char currSym2;
    char currSym3;
    UInt8 currFmt;
    UInt8 dateOrder;
    UInt8 shrtDateFmt;
    char dateSep;
    UInt8 timeCycle;
    UInt8 timeFmt;
    char mornStr[4];
    char eveStr[4];
    char timeSep;
    char time1Suff;
    char time2Suff;
    char time3Suff;
    char time4Suff;
    char time5Suff;
    char time6Suff;
    char time7Suff;
    char time8Suff;
    UInt8 metricSys;
    short intl0Vers;
};
typedef struct Intl0Rec Intl0Rec;
typedef Intl0Rec *Intl0Ptr;
typedef Intl0Ptr *Intl0Hndl;

struct Intl1Rec {
    Str15 days[7];
    Str15 months[12];
    UInt8 suppressDay;
    UInt8 lngDateFmt;
    UInt8 dayLeading0;
    UInt8 abbrLen;
    char st0[4];
    char st1[4];
    char st2[4];
    char st3[4];
    char st4[4];
    short intl1Vers;
    short localRtn[1];
};
typedef struct Intl1Rec Intl1Rec;
typedef Intl1Rec *Intl1Ptr;
typedef Intl1Ptr *Intl1Hndl;

#pragma pack(push, 2)
struct Itl1ExtRec {
    Intl1Rec base;
    short version;
    short format;
    short calendarCode;
    SInt32 extraDaysTableOffset;
    SInt32 extraDaysTableLength;
    SInt32 extraMonthsTableOffset;
    SInt32 extraMonthsTableLength;
    SInt32 abbrevDaysTableOffset;
    SInt32 abbrevDaysTableLength;
    SInt32 abbrevMonthsTableOffset;
    SInt32 abbrevMonthsTableLength;
    SInt32 extraSepsTableOffset;
    SInt32 extraSepsTableLength;
    short tables[1];
};
#pragma pack(pop)
typedef struct Itl1ExtRec Itl1ExtRec;

struct UntokenTable {
    short len;
    short lastToken;
    short index[256];
};
typedef struct UntokenTable UntokenTable;
typedef UntokenTable *UntokenTablePtr;
typedef UntokenTablePtr *UntokenTableHandle;

#define __WIDE_CHAR_USE_STRUCT__ 1

union WideChar {
    struct {
        char lo;
        char hi;
    } a;
    short b;
};
typedef union WideChar WideChar;

struct WideCharArr {
    short size;
    WideChar data[10];
};
typedef struct WideCharArr WideCharArr;

struct NumberParts {
    short version;
    WideChar data[31];
    WideCharArr pePlus;
    WideCharArr peMinus;
    WideCharArr peMinusPlus;
    WideCharArr altNumTable;
    char reserved[20];
};
typedef struct NumberParts NumberParts;
typedef NumberParts *NumberPartsPtr;

#pragma pack(push, 2)
struct Itl4Rec {
    short flags;
    SInt32 resourceType;
    short resourceNum;
    short version;
    SInt32 resHeader1;
    SInt32 resHeader2;
    short numTables;
    SInt32 mapOffset;
    SInt32 strOffset;
    SInt32 fetchOffset;
    SInt32 unTokenOffset;
    SInt32 defPartsOffset;
    SInt32 resOffset6;
    SInt32 resOffset7;
    SInt32 resOffset8;
};
#pragma pack(pop)
typedef struct Itl4Rec Itl4Rec;
typedef Itl4Rec *Itl4Ptr;
typedef Itl4Ptr *Itl4Handle;

#pragma pack(push, 2)
struct NItl4Rec {
    short flags;
    SInt32 resourceType;
    short resourceNum;
    short version;
    short format;
    short resHeader;
    SInt32 resHeader2;
    short numTables;
    SInt32 mapOffset;
    SInt32 strOffset;
    SInt32 fetchOffset;
    SInt32 unTokenOffset;
    SInt32 defPartsOffset;
    SInt32 whtSpListOffset;
    SInt32 resOffset7;
    SInt32 resOffset8;
    short resLength1;
    short resLength2;
    short resLength3;
    short unTokenLength;
    short defPartsLength;
    short whtSpListLength;
    short resLength7;
    short resLength8;
};
#pragma pack(pop)
typedef struct NItl4Rec NItl4Rec;
typedef NItl4Rec *NItl4Ptr;
typedef NItl4Ptr *NItl4Handle;

#pragma pack(push, 2)
struct TableDirectoryRecord {
    OSType tableSignature;
    UInt32 reserved;
    UInt32 tableStartOffset;
    UInt32 tableSize;
};
#pragma pack(pop)
typedef struct TableDirectoryRecord TableDirectoryRecord;

#pragma pack(push, 2)
struct Itl5Record {
    Fixed versionNumber;
    unsigned short numberOfTables;
    unsigned short reserved[3];
    TableDirectoryRecord tableDirectory[1];
};
#pragma pack(pop)
typedef struct Itl5Record Itl5Record;

struct RuleBasedTrslRecord {
    short sourceType;
    short targetType;
    short formatNumber;
    short propertyFlag;
    short numberOfRules;
};
typedef struct RuleBasedTrslRecord RuleBasedTrslRecord;

struct ItlcRecord {
    short itlcSystem;
    short itlcReserved;
    SInt8 itlcFontForce;
    SInt8 itlcIntlForce;
    SInt8 itlcOldKybd;
    SInt8 itlcFlags;
    short itlcIconOffset;
    SInt8 itlcIconSide;
    SInt8 itlcIconRsvd;
    short itlcRegionCode;
    short itlcSysFlags;
    SInt8 itlcReserved4[32];
};
typedef struct ItlcRecord ItlcRecord;

struct ItlbRecord {
    short itlbNumber;
    short itlbDate;
    short itlbSort;
    short itlbFlags;
    short itlbToken;
    short itlbEncoding;
    short itlbLang;
    SInt8 itlbNumRep;
    SInt8 itlbDateRep;
    short itlbKeys;
    short itlbIcon;
};
typedef struct ItlbRecord ItlbRecord;

#pragma pack(push, 2)
struct ItlbExtRecord {
    ItlbRecord base;
    SInt32 itlbLocalSize;
    short itlbMonoFond;
    short itlbMonoSize;
    short itlbPrefFond;
    short itlbPrefSize;
    short itlbSmallFond;
    short itlbSmallSize;
    short itlbSysFond;
    short itlbSysSize;
    short itlbAppFond;
    short itlbAppSize;
    short itlbHelpFond;
    short itlbHelpSize;
    Style itlbValidStyles;
    Style itlbAliasStyle;
};
#pragma pack(pop)
typedef struct ItlbExtRecord ItlbExtRecord;

#ifdef __cplusplus
}
#endif
