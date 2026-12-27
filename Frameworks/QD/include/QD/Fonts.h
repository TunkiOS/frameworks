#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <ATS/ATSTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct FontRec {
    SInt16 fontType;
    SInt16 firstChar;
    SInt16 lastChar;
    SInt16 widMax;
    SInt16 kernMax;
    SInt16 nDescent;
    SInt16 fRectWidth;
    SInt16 fRectHeight;
    UInt16 owTLoc;
    SInt16 ascent;
    SInt16 descent;
    SInt16 leading;
    SInt16 rowWords;
};
typedef struct FontRec FontRec;
typedef FontRec *FontRecPtr;
typedef FontRecPtr *FontRecHdl;

struct FMInput {
    short family;
    short size;
    Style face;
    Boolean needBits;
    short device;
    Point numer;
    Point denom;
};
typedef struct FMInput FMInput;

#pragma pack(push, 2)
struct FamRec {
    SInt16 ffFlags;
    SInt16 ffFamID;
    SInt16 ffFirstChar;
    SInt16 ffLastChar;
    SInt16 ffAscent;
    SInt16 ffDescent;
    SInt16 ffLeading;
    SInt16 ffWidMax;
    SInt32 ffWTabOff;
    SInt32 ffKernOff;
    SInt32 ffStylOff;
    SInt16 ffProperty[9];
    SInt16 ffIntl[2];
    SInt16 ffVersion;
};
#pragma pack(pop)
typedef struct FamRec FamRec;

struct AsscEntry {
    SInt16 fontSize;
    SInt16 fontStyle;
    SInt16 fontID;
};
typedef struct AsscEntry AsscEntry;

struct FontAssoc {
    SInt16 numAssoc;
};
typedef struct FontAssoc FontAssoc;

#pragma pack(push, 2)
struct StyleTable {
    SInt16 fontClass;
    SInt32 offset;
    SInt32 reserved;
    char indexes[48];
};
#pragma pack(pop)
typedef struct StyleTable StyleTable;

struct NameTable {
    SInt16 stringCount;
    Str255 baseFontName;
};
typedef struct NameTable NameTable;

struct KernPair {
    char kernFirst;
    char kernSecond;
    SInt16 kernWidth;
};
typedef struct KernPair KernPair;

struct KernEntry {
    SInt16 kernStyle;
    SInt16 kernLength;
};
typedef struct KernEntry KernEntry;

struct KernTable {
    SInt16 numKerns;
};
typedef struct KernTable KernTable;

#ifdef __cplusplus
}
#endif
