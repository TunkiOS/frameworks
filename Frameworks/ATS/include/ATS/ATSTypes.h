#pragma once
#include <os/availability.h>
#include <CoreGraphics/CGGeometry.h>
#include <AvailabilityMacros.h>

typedef CGPoint ATSPoint;
typedef UInt32 FMGeneration;
typedef SInt16 FMFontFamily;
typedef SInt16 FMFontStyle;
typedef SInt16 FMFontSize;
typedef UInt32 FMFont;

#ifdef __cplusplus
extern "C" {
#endif

struct FMFontFamilyInstance {
    FMFontFamily fontFamily;
    FMFontStyle fontStyle;
};
typedef struct FMFontFamilyInstance FMFontFamilyInstance;

#pragma pack(push, 2)
struct FMFontFamilyIterator {
    UInt32 reserved[16];
};
#pragma pack(pop)
typedef struct FMFontFamilyIterator FMFontFamilyIterator;

#pragma pack(push, 2)
struct FMFontIterator {
    UInt32 reserved[16];
};
#pragma pack(pop)
typedef struct FMFontIterator FMFontIterator;

#pragma pack(push, 2)
struct FMFontFamilyInstanceIterator {
    UInt32 reserved[16];
};
#pragma pack(pop)
typedef struct FMFontFamilyInstanceIterator FMFontFamilyInstanceIterator;

enum {
    kInvalidGeneration = 0,
    kInvalidFontFamily = -1,
    kInvalidFont = 0
};

enum {
    kFMCurrentFilterFormat = 0
};
typedef UInt32 FMFilterSelector;

enum {
    kFMFontTechnologyFilterSelector = 1,
    kFMFontContainerFilterSelector = 2,
    kFMGenerationFilterSelector = 3,
    kFMFontFamilyCallbackFilterSelector = 4,
    kFMFontCallbackFilterSelector = 5,
    kFMFontDirectoryFilterSelector = 6,
    kFMFontFileRefFilterSelector = 10
};

enum {
    kFMTrueTypeFontTechnology = 'true',
    kFMPostScriptFontTechnology = 'typ1'
};
typedef OptionBits ATSOptionFlags;
typedef UInt32 ATSGeneration;
typedef UInt32 ATSFontContainerRef;
typedef UInt32 ATSFontFamilyRef;
typedef UInt32 ATSFontRef;

#define ATSFONTREF_DEFINED 1

typedef UInt16 ATSGlyphRef;
typedef CGFloat ATSFontSize;
typedef UInt32 ATSFontFormat;

enum {
    kATSFontFormatUnspecified = 0
};

enum {
    kATSGenerationUnspecified = 0,
    kATSFontContainerRefUnspecified = 0,
    kATSFontFamilyRefUnspecified = 0,
    kATSFontRefUnspecified = 0
};

#pragma pack(push, 2)
struct ATSFontMetrics {
    UInt32 version;
    CGFloat ascent;
    CGFloat descent;
    CGFloat leading;
    CGFloat avgAdvanceWidth;
    CGFloat maxAdvanceWidth;
    CGFloat minLeftSideBearing;
    CGFloat minRightSideBearing;
    CGFloat stemWidth;
    CGFloat stemHeight;
    CGFloat capHeight;
    CGFloat xHeight;
    CGFloat italicAngle;
    CGFloat underlinePosition;
    CGFloat underlineThickness;
};
#pragma pack(pop)
typedef struct ATSFontMetrics ATSFontMetrics;

enum {
    kATSItalicQDSkew = (1 << 16) / 4,
    kATSBoldQDStretch = (1 << 16) * 3 / 2,
    kATSRadiansFactor = 1144
};
typedef UInt16 ATSCurveType;

enum {
    kATSCubicCurveType = 1,
    kATSQuadCurveType = 2,
    kATSOtherCurveType = 3
};

enum {
    kATSDeletedGlyphcode = 65535
};

#pragma pack(push, 2)
struct ATSUCurvePath {
    UInt32 vectors;
    UInt32 controlBits[1];
    ATSPoint vector[1];
};
#pragma pack(pop)
typedef struct ATSUCurvePath ATSUCurvePath;

#pragma pack(push, 2)
struct ATSUCurvePaths {
    UInt32 contours;
    ATSUCurvePath contour[1];
};
#pragma pack(pop)
typedef struct ATSUCurvePaths ATSUCurvePaths;

#pragma pack(push, 2)
struct ATSGlyphIdealMetrics {
    ATSPoint advance;
    ATSPoint sideBearing;
    ATSPoint otherSideBearing;
};
#pragma pack(pop)
typedef struct ATSGlyphIdealMetrics ATSGlyphIdealMetrics;

#pragma pack(push, 2)
struct ATSGlyphScreenMetrics {
    ATSPoint deviceAdvance;
    ATSPoint topLeft;
    UInt32 height;
    UInt32 width;
    ATSPoint sideBearing;
    ATSPoint otherSideBearing;
};
#pragma pack(pop)
typedef struct ATSGlyphScreenMetrics ATSGlyphScreenMetrics;
typedef ATSGlyphRef GlyphID;

#ifdef __cplusplus
}
#endif
