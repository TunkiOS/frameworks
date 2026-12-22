#pragma once
#include <os/availability.h>
#include <CoreGraphics/CoreGraphics.h>
#include <AvailabilityMacros.h>
#include <QD/ColorSyncDeprecated.h>

#define QD_HEADERS_ARE_PRIVATE 1

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueGrafPtr;
typedef struct OpaqueGrafPtr *GrafPtr;
typedef GrafPtr CGrafPtr;
typedef CGrafPtr GWorldPtr;
typedef short QDErr;
typedef unsigned long GWorldFlags;

enum {
    srcCopy = 0
};

#pragma pack(push, 2)
struct BitMap {
    Ptr baseAddr;
    short rowBytes;
    Rect bounds;
};
#pragma pack(pop)
typedef struct BitMap BitMap;
typedef BitMap *BitMapPtr;
typedef BitMapPtr *BitMapHandle;

struct RGBColor {
    unsigned short red;
    unsigned short green;
    unsigned short blue;
};
typedef struct RGBColor RGBColor;

struct ColorSpec {
    short value;
    RGBColor rgb;
};
typedef struct ColorSpec ColorSpec;
typedef ColorSpec *ColorSpecPtr;
typedef ColorSpec CSpecArray[1];

#pragma pack(push, 2)
struct ColorTable {
    SInt32 ctSeed;
    short ctFlags;
    short ctSize;
    CSpecArray ctTable;
};
#pragma pack(pop)
typedef struct ColorTable ColorTable;
typedef ColorTable *CTabPtr;
typedef CTabPtr *CTabHandle;

#pragma pack(push, 2)
struct PixMap {
    Ptr baseAddr;
    short rowBytes;
    Rect bounds;
    short pmVersion;
    short packType;
    SInt32 packSize;
    Fixed hRes;
    Fixed vRes;
    short pixelType;
    short pixelSize;
    short cmpCount;
    short cmpSize;
    OSType pixelFormat;
    CTabHandle pmTable;
    void *pmExt;
};
#pragma pack(pop)
typedef struct PixMap PixMap;
typedef PixMap *PixMapPtr;
typedef PixMapPtr *PixMapHandle;

enum {
    k1MonochromePixelFormat = 1,
    k2IndexedPixelFormat = 2,
    k4IndexedPixelFormat = 4,
    k8IndexedPixelFormat = 8,
    k16BE555PixelFormat = 16,
    k24RGBPixelFormat = 24,
    k32ARGBPixelFormat = 32,
    k1IndexedGrayPixelFormat = 33,
    k2IndexedGrayPixelFormat = 34,
    k4IndexedGrayPixelFormat = 36,
    k8IndexedGrayPixelFormat = 40,
    k16LE555PixelFormat = 'L555',
    k16LE5551PixelFormat = '5551',
    k16BE565PixelFormat = 'B565',
    k16LE565PixelFormat = 'L565',
    k24BGRPixelFormat = '24BG',
    k32BGRAPixelFormat = 'BGRA',
    k32ABGRPixelFormat = 'ABGR',
    k32RGBAPixelFormat = 'RGBA',
    kYUVSPixelFormat = 'yuvs',
    kYUVUPixelFormat = 'yuvu',
    kYVU9PixelFormat = 'YVU9',
    kYUV411PixelFormat = 'Y411',
    kYVYU422PixelFormat = 'YVYU',
    kUYVY422PixelFormat = 'UYVY',
    kYUV211PixelFormat = 'Y211',
    k2vuyPixelFormat = '2vuy'
};

struct Pattern {
    UInt8 pat[8];
};
typedef struct Pattern Pattern;
typedef Pattern *PatPtr;
typedef PatPtr *PatHandle;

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
struct OpaqueRgnHandle;
typedef struct OpaqueRgnHandle *RgnHandle;

#pragma pack(push, 2)
struct GDevice;
#pragma pack(pop)
typedef struct GDevice GDevice;
typedef GDevice *GDPtr;
typedef GDPtr *GDHandle;

#pragma pack(push, 2)
struct GDevice {
    short gdRefNum;
    short gdID;
    short gdType;
    Handle gdITable;
    short gdResPref;
    Handle gdSearchProc;
    Handle gdCompProc;
    short gdFlags;
    PixMapHandle gdPMap;
    SInt32 gdRefCon;
    GDHandle gdNextGD;
    Rect gdRect;
    SInt32 gdMode;
    short gdCCBytes;
    short gdCCDepth;
    Handle gdCCXData;
    Handle gdCCXMask;
    Handle gdExt;
};
#pragma pack(pop)

struct Picture {
    short picSize;
    Rect picFrame;
};
typedef struct Picture Picture;
typedef Picture *PicPtr;
typedef PicPtr *PicHandle;

#pragma pack(push, 2)
struct OpenCPicParams {
    Rect srcRect;
    Fixed hRes;
    Fixed vRes;
    short version;
    short reserved1;
    SInt32 reserved2;
};
#pragma pack(pop)
typedef struct OpenCPicParams OpenCPicParams;

struct FontInfo {
    short ascent;
    short descent;
    short widMax;
    short leading;
};
typedef struct FontInfo FontInfo;
typedef SInt32 QDRegionParseDirection;
typedef OSStatus (*RegionToRectsProcPtr)(UInt16, RgnHandle, const Rect *, void *);
typedef RegionToRectsProcPtr RegionToRectsUPP;
typedef short TruncCode;
typedef UInt16 DragConstraint;

enum {
    kNoConstraint = 0,
    kVerticalConstraint = 1,
    kHorizontalConstraint = 2
};
typedef void (*DragGrayRgnProcPtr)(void);
typedef Boolean (*ColorSearchProcPtr)(RGBColor *, long *);
typedef Boolean (*ColorComplementProcPtr)(RGBColor *);
typedef DragGrayRgnProcPtr DragGrayRgnUPP;
typedef ColorSearchProcPtr ColorSearchUPP;
typedef ColorComplementProcPtr ColorComplementUPP;
struct OpaqueWindowPtr;
typedef struct OpaqueWindowPtr *WindowPtr;
struct OpaqueDialogPtr;
typedef struct OpaqueDialogPtr *DialogPtr;
typedef WindowPtr WindowRef;

#pragma pack(push, 2)
struct VDGammaRecord {
    Ptr csGTable;
};
#pragma pack(pop)
typedef struct VDGammaRecord VDGammaRecord;
typedef VDGammaRecord *VDGamRecPtr;

struct MacPolygon {
    short polySize;
    Rect polyBBox;
    Point polyPoints[1];
};
typedef struct MacPolygon MacPolygon;
typedef MacPolygon Polygon;
typedef MacPolygon *PolyPtr;
typedef PolyPtr *PolyHandle;
typedef SInt8 GrafVerb;
typedef SInt32 PrinterStatusOpcode;
typedef void (*QDTextProcPtr)(short, const void *, Point, Point);
typedef void (*QDLineProcPtr)(Point);
typedef void (*QDRectProcPtr)(GrafVerb, const Rect *);
typedef void (*QDRRectProcPtr)(GrafVerb, const Rect *, short, short);
typedef void (*QDOvalProcPtr)(GrafVerb, const Rect *);
typedef void (*QDArcProcPtr)(GrafVerb, const Rect *, short, short);
typedef void (*QDPolyProcPtr)(GrafVerb, PolyHandle);
typedef void (*QDRgnProcPtr)(GrafVerb, RgnHandle);
typedef void (*QDBitsProcPtr)(const BitMap *, const Rect *, const Rect *, short, RgnHandle);
typedef void (*QDCommentProcPtr)(short, short, Handle);
typedef short (*QDTxMeasProcPtr)(short, const void *, Point *, Point *, FontInfo *);
typedef void (*QDGetPicProcPtr)(void *, short);
typedef void (*QDPutPicProcPtr)(const void *, short);
typedef void (*QDOpcodeProcPtr)(const Rect *, const Rect *, UInt16, SInt16);
typedef OSStatus (*QDStdGlyphsProcPtr)(void *, ByteCount);
typedef void (*QDJShieldCursorProcPtr)(short, short, short, short);
typedef OSStatus (*QDPrinterStatusProcPtr)(PrinterStatusOpcode, CGrafPtr, void *);
typedef QDTextProcPtr QDTextUPP;
typedef QDLineProcPtr QDLineUPP;
typedef QDRectProcPtr QDRectUPP;
typedef QDRRectProcPtr QDRRectUPP;
typedef QDOvalProcPtr QDOvalUPP;
typedef QDArcProcPtr QDArcUPP;
typedef QDPolyProcPtr QDPolyUPP;
typedef QDRgnProcPtr QDRgnUPP;
typedef QDBitsProcPtr QDBitsUPP;
typedef QDCommentProcPtr QDCommentUPP;
typedef QDTxMeasProcPtr QDTxMeasUPP;
typedef QDGetPicProcPtr QDGetPicUPP;
typedef QDPutPicProcPtr QDPutPicUPP;
typedef QDOpcodeProcPtr QDOpcodeUPP;
typedef QDStdGlyphsProcPtr QDStdGlyphsUPP;
typedef QDJShieldCursorProcPtr QDJShieldCursorUPP;
typedef QDPrinterStatusProcPtr QDPrinterStatusUPP;

#pragma pack(push, 2)
struct CQDProcs {
    QDTextUPP textProc;
    QDLineUPP lineProc;
    QDRectUPP rectProc;
    QDRRectUPP rRectProc;
    QDOvalUPP ovalProc;
    QDArcUPP arcProc;
    QDPolyUPP polyProc;
    QDRgnUPP rgnProc;
    QDBitsUPP bitsProc;
    QDCommentUPP commentProc;
    QDTxMeasUPP txMeasProc;
    QDGetPicUPP getPicProc;
    QDPutPicUPP putPicProc;
    QDOpcodeUPP opcodeProc;
    UniversalProcPtr newProc1;
    QDStdGlyphsUPP glyphsProc;
    QDPrinterStatusUPP printerStatusProc;
    UniversalProcPtr newProc4;
    UniversalProcPtr newProc5;
    UniversalProcPtr newProc6;
};
#pragma pack(pop)
typedef struct CQDProcs CQDProcs;
typedef CQDProcs *CQDProcsPtr;

struct GrafPort {
    short whatever[87];
};
typedef struct GrafPort GrafPort;
typedef GrafPort CGrafPort;

#ifdef __cplusplus
}
#endif
