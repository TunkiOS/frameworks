#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct RGBColor {
    unsigned short red;
    unsigned short green;
    unsigned short blue;
};
typedef struct RGBColor RGBColor;
typedef RGBColor *RGBColorPtr;
typedef RGBColorPtr *RGBColorHdl;

struct ColorSpec {
    short value;
    RGBColor rgb;
};
typedef struct ColorSpec ColorSpec;
typedef ColorSpec *ColorSpecPtr;

struct GammaTbl {
    short gVersion;
    short gType;
    short gFormulaSize;
    short gChanCnt;
    short gDataCnt;
    short gDataWidth;
    short gFormulaData[1];
};
typedef struct GammaTbl GammaTbl;
typedef GammaTbl *GammaTblPtr;

struct RegEntryID {
    void *opaque[4];
};
typedef struct RegEntryID RegEntryID;
typedef RegEntryID *RegEntryIDPtr;

struct IONDRVControlParameters {
    UInt8 __reservedA[26];
    UInt16 code;
    void *params;
    UInt8 __reservedB[18];
};

enum {
    kIONDRVOpenCommand = 128 + 0,
    kIONDRVCloseCommand = 128 + 1,
    kIONDRVReadCommand = 128 + 2,
    kIONDRVWriteCommand = 128 + 3,
    kIONDRVControlCommand = 128 + 4,
    kIONDRVStatusCommand = 128 + 5,
    kIONDRVKillIOCommand = 128 + 6,
    kIONDRVInitializeCommand = 128 + 7,
    kIONDRVFinalizeCommand = 128 + 8,
    kIONDRVReplaceCommand = 128 + 9,
    kIONDRVSupersededCommand = 128 + 10
};

enum {
    kIONDRVSynchronousIOCommandKind = 1,
    kIONDRVAsynchronousIOCommandKind = 2,
    kIONDRVImmediateIOCommandKind = 4
};

#ifdef __cplusplus
}
#endif
