/// The 32-bit types of HIToolbox's lower frameworks (QuickDraw, Carbon Core,
/// ATS and others) that HIToolboxDeclared32.h names, for 32-bit builds
/// without Apple's SDK.
///
/// Written by Scripts/hitoolbox-placeholders.py: do not edit. Declarations
/// leave this file as they move, with comments, into the header they belong to.
#ifndef __HITOOLBOXPORTABLETYPES32__
#define __HITOOLBOXPORTABLETYPES32__

#if !defined(__APPLE__) && !defined(__LP64__)

#ifdef __cplusplus
extern "C" {
#endif

typedef SInt32 Fract;
typedef UInt8 *BytePtr;
typedef SInt32 Duration;
typedef long (*ProcPtr)(void);
typedef ProcPtr UniversalProcPtr;
typedef unsigned char Str31[32];
#pragma pack(push, 2)
struct ProcessSerialNumber {
    UInt32 highLongOfPSN;
    UInt32 lowLongOfPSN;
};
#pragma pack(pop)
typedef struct ProcessSerialNumber ProcessSerialNumber;
typedef short CharParameter;
typedef short StyleParameter;
typedef SInt64 LongDateTime;
struct FSRef {
    UInt8 hidden[80];
};
typedef struct FSRef FSRef;
struct AliasRecord {
    UInt8 hidden[6];
};
typedef struct AliasRecord AliasRecord;
typedef AliasRecord *AliasPtr;
typedef AliasPtr *AliasHandle;
typedef SInt16 FMFontFamily;
typedef SInt16 FMFontStyle;
typedef uint32_t CGWindowID;
typedef uint32_t CGDirectDisplayID;
struct Pattern {
    UInt8 pat[8];
};
typedef struct Pattern Pattern;
#pragma pack(push, 2)
struct PixPat {
    short patType;
    PixMapHandle patMap;
    Handle patData;
    Handle patXData;
    short patXValid;
    Handle patXMap;
    Pattern pat1Data;
};
#pragma pack(pop)
typedef struct PixPat PixPat;
typedef PixPat *PixPatPtr;
typedef PixPatPtr *PixPatHandle;
struct Picture {
    short picSize;
    Rect picFrame;
};
typedef struct Picture Picture;
typedef Picture *PicPtr;
typedef PicPtr *PicHandle;
typedef short TruncCode;
typedef void (*DragGrayRgnProcPtr)(void);
typedef DragGrayRgnProcPtr DragGrayRgnUPP;
typedef SInt16 IconTransformType;
struct OpaquePasteboardRef;
typedef struct OpaquePasteboardRef *PasteboardRef;
struct __AXUIElement;
typedef const struct __AXUIElement *AXUIElementRef;

#ifdef __cplusplus
}
#endif

#endif
#endif /* __HITOOLBOXPORTABLETYPES32__ */
