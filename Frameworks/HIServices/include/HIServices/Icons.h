#pragma once
#include <os/availability.h>
#include <CoreGraphics/CGContext.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kAlignNone = 0,
    kAlignVerticalCenter = 1,
    kAlignTop = 2,
    kAlignBottom = 3,
    kAlignHorizontalCenter = 4,
    kAlignAbsoluteCenter = kAlignVerticalCenter | kAlignHorizontalCenter,
    kAlignCenterTop = kAlignTop | kAlignHorizontalCenter,
    kAlignCenterBottom = kAlignBottom | kAlignHorizontalCenter,
    kAlignLeft = 8,
    kAlignCenterLeft = kAlignVerticalCenter | kAlignLeft,
    kAlignTopLeft = kAlignTop | kAlignLeft,
    kAlignBottomLeft = kAlignBottom | kAlignLeft,
    kAlignRight = 12,
    kAlignCenterRight = kAlignVerticalCenter | kAlignRight,
    kAlignTopRight = kAlignTop | kAlignRight,
    kAlignBottomRight = kAlignBottom | kAlignRight
};

enum {
    atNone = kAlignNone,
    atVerticalCenter = kAlignVerticalCenter,
    atTop = kAlignTop,
    atBottom = kAlignBottom,
    atHorizontalCenter = kAlignHorizontalCenter,
    atAbsoluteCenter = kAlignAbsoluteCenter,
    atCenterTop = kAlignCenterTop,
    atCenterBottom = kAlignCenterBottom,
    atLeft = kAlignLeft,
    atCenterLeft = kAlignCenterLeft,
    atTopLeft = kAlignTopLeft,
    atBottomLeft = kAlignBottomLeft,
    atRight = kAlignRight,
    atCenterRight = kAlignCenterRight,
    atTopRight = kAlignTopRight,
    atBottomRight = kAlignBottomRight
};
typedef SInt16 IconAlignmentType;

enum {
    kTransformNone = 0,
    kTransformDisabled = 1,
    kTransformOffline = 2,
    kTransformOpen = 3,
    kTransformLabel1 = 256,
    kTransformLabel2 = 512,
    kTransformLabel3 = 768,
    kTransformLabel4 = 1024,
    kTransformLabel5 = 1280,
    kTransformLabel6 = 1536,
    kTransformLabel7 = 1792,
    kTransformSelected = 16384,
    kTransformSelectedDisabled = kTransformSelected | kTransformDisabled,
    kTransformSelectedOffline = kTransformSelected | kTransformOffline,
    kTransformSelectedOpen = kTransformSelected | kTransformOpen
};

enum {
    ttNone = kTransformNone,
    ttDisabled = kTransformDisabled,
    ttOffline = kTransformOffline,
    ttOpen = kTransformOpen,
    ttLabel1 = kTransformLabel1,
    ttLabel2 = kTransformLabel2,
    ttLabel3 = kTransformLabel3,
    ttLabel4 = kTransformLabel4,
    ttLabel5 = kTransformLabel5,
    ttLabel6 = kTransformLabel6,
    ttLabel7 = kTransformLabel7,
    ttSelected = kTransformSelected,
    ttSelectedDisabled = kTransformSelectedDisabled,
    ttSelectedOffline = kTransformSelectedOffline,
    ttSelectedOpen = kTransformSelectedOpen
};
typedef SInt16 IconTransformType;

enum {
    kSelectorLarge1Bit = 1,
    kSelectorLarge4Bit = 2,
    kSelectorLarge8Bit = 4,
    kSelectorLarge32Bit = 8,
    kSelectorLarge8BitMask = 16,
    kSelectorSmall1Bit = 256,
    kSelectorSmall4Bit = 512,
    kSelectorSmall8Bit = 1024,
    kSelectorSmall32Bit = 2048,
    kSelectorSmall8BitMask = 4096,
    kSelectorMini1Bit = 65536,
    kSelectorMini4Bit = 131072,
    kSelectorMini8Bit = 262144,
    kSelectorHuge1Bit = 16777216,
    kSelectorHuge4Bit = 33554432,
    kSelectorHuge8Bit = 67108864,
    kSelectorHuge32Bit = 134217728,
    kSelectorHuge8BitMask = 268435456,
    kSelectorAllLargeData = 255,
    kSelectorAllSmallData = 65280,
    kSelectorAllMiniData = 16711680,
    kSelectorAllHugeData = (UInt32)4278190080U,
    kSelectorAll1BitData = kSelectorLarge1Bit | kSelectorSmall1Bit | kSelectorMini1Bit | kSelectorHuge1Bit,
    kSelectorAll4BitData = kSelectorLarge4Bit | kSelectorSmall4Bit | kSelectorMini4Bit | kSelectorHuge4Bit,
    kSelectorAll8BitData = kSelectorLarge8Bit | kSelectorSmall8Bit | kSelectorMini8Bit | kSelectorHuge8Bit,
    kSelectorAll32BitData = kSelectorLarge32Bit | kSelectorSmall32Bit | kSelectorHuge32Bit,
    kSelectorAllAvailableData = (UInt32)4294967295U
};
typedef UInt32 IconSelectorValue;

enum {
    svLarge1Bit = kSelectorLarge1Bit,
    svLarge4Bit = kSelectorLarge4Bit,
    svLarge8Bit = kSelectorLarge8Bit,
    svSmall1Bit = kSelectorSmall1Bit,
    svSmall4Bit = kSelectorSmall4Bit,
    svSmall8Bit = kSelectorSmall8Bit,
    svMini1Bit = kSelectorMini1Bit,
    svMini4Bit = kSelectorMini4Bit,
    svMini8Bit = kSelectorMini8Bit,
    svAllLargeData = kSelectorAllLargeData,
    svAllSmallData = kSelectorAllSmallData,
    svAllMiniData = kSelectorAllMiniData,
    svAll1BitData = kSelectorAll1BitData,
    svAll4BitData = kSelectorAll4BitData,
    svAll8BitData = kSelectorAll8BitData,
    svAllAvailableData = kSelectorAllAvailableData
};
typedef OSErr (*IconActionProcPtr)(ResType, Handle *, void *);
typedef Handle (*IconGetterProcPtr)(ResType, void *);
typedef IconActionProcPtr IconActionUPP;
typedef IconGetterProcPtr IconGetterUPP;
extern IconActionUPP NewIconActionUPP(IconActionProcPtr userRoutine);
extern IconGetterUPP NewIconGetterUPP(IconGetterProcPtr userRoutine);
extern void DisposeIconActionUPP(IconActionUPP userUPP);
extern void DisposeIconGetterUPP(IconGetterUPP userUPP);
extern OSErr InvokeIconActionUPP(ResType theType, Handle *theIcon, void *yourDataPtr, IconActionUPP userUPP);
extern Handle InvokeIconGetterUPP(ResType theType, void *yourDataPtr, IconGetterUPP userUPP);
typedef UInt32 PlotIconRefFlags;

enum {
    kPlotIconRefNormalFlags = 0,
    kPlotIconRefNoImage = (1 << 1),
    kPlotIconRefNoMask = (1 << 2)
};
extern OSErr IconRefToIconFamily(IconRef theIconRef, IconSelectorValue whichIcons, IconFamilyHandle *iconFamily);
extern OSErr SetIconFamilyData(IconFamilyHandle iconFamily, OSType iconType, Handle h);
extern OSErr GetIconFamilyData(IconFamilyHandle iconFamily, OSType iconType, Handle h);
extern OSStatus PlotIconRefInContext(CGContextRef inContext, const CGRect *inRect, IconAlignmentType inAlign, IconTransformType inTransform, const RGBColor *inLabelColor, PlotIconRefFlags inFlags, IconRef inIconRef) API_AVAILABLE(macos(10.1));
extern Boolean IconRefContainsCGPoint(const CGPoint *testPt, const CGRect *iconRect, IconAlignmentType align, IconServicesUsageFlags iconServicesUsageFlags, IconRef theIconRef) API_AVAILABLE(macos(10.5));
extern Boolean IconRefIntersectsCGRect(const CGRect *testRect, const CGRect *iconRect, IconAlignmentType align, IconServicesUsageFlags iconServicesUsageFlags, IconRef theIconRef) API_AVAILABLE(macos(10.5));
extern HIShapeRef IconRefToHIShape(const CGRect *iconRect, IconAlignmentType align, IconServicesUsageFlags iconServicesUsageFlags, IconRef theIconRef) API_AVAILABLE(macos(10.5));
extern Boolean IsIconRefMaskEmpty(IconRef iconRef);
extern IconRef GetIconRefVariant(IconRef inIconRef, OSType inVariant, IconTransformType *outTransform);

#ifdef __cplusplus
}
#endif
