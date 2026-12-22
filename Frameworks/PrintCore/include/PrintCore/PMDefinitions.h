#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>

typedef const void *PMObject;

#ifdef __cplusplus
extern "C" {
#endif

struct OpaquePMPrintSettings;
typedef struct OpaquePMPrintSettings *PMPrintSettings;
struct OpaquePMPageFormat;
typedef struct OpaquePMPageFormat *PMPageFormat;
struct OpaquePMPrintSession;
typedef struct OpaquePMPrintSession *PMPrintSession;
struct OpaquePMPrinter;
typedef struct OpaquePMPrinter *PMPrinter;
struct OpaquePMServer;
typedef struct OpaquePMServer *PMServer;
struct OpaquePMPreset;
typedef struct OpaquePMPreset *PMPreset;
struct OpaquePMPaper;
typedef struct OpaquePMPaper *PMPaper;

enum {
    kPMCancel = 128
};

#define kPMNoData NULL
#define kPMDontWantSize NULL
#define kPMDontWantData NULL
#define kPMDontWantBoolean NULL
#define kPMNoReference NULL
#ifndef __OBJC__
#define kPMDuplexDefault kPMDuplexNone
#endif
#define kPMNoPrintSettings ((PMPrintSettings)NULL)
#define kPMNoPageFormat ((PMPageFormat)NULL)
#define kPMServerLocal ((PMServer)NULL)

typedef UInt16 PMDestinationType;

enum {
    kPMDestinationInvalid = 0,
    kPMDestinationPrinter = 1,
    kPMDestinationFile = 2,
    kPMDestinationFax = 3,
    kPMDestinationPreview = 4,
    kPMDestinationProcessPDF = 5
};

#define kPMDestinationTypeDefault kPMDestinationPrinter

typedef UInt16 PMOrientation;

enum {
    kPMPortrait = 1,
    kPMLandscape = 2,
    kPMReversePortrait = 3,
    kPMReverseLandscape = 4
};
typedef UInt16 PMPrinterState;

enum {
    kPMPrinterIdle = 3,
    kPMPrinterProcessing = 4,
    kPMPrinterStopped = 5
};
typedef UInt32 PMColorSpaceModel;

enum {
    kPMUnknownColorSpaceModel = 0,
    kPMGrayColorSpaceModel = 1,
    kPMRGBColorSpaceModel = 2,
    kPMCMYKColorSpaceModel = 3,
    kPMDevNColorSpaceModel = 4
};

#define kPMColorSpaceModelCount 4

typedef UInt32 PMQualityMode;

enum {
    kPMQualityLowest = 0,
    kPMQualityInkSaver = 1,
    kPMQualityDraft = 4,
    kPMQualityNormal = 8,
    kPMQualityPhoto = 11,
    kPMQualityBest = 13,
    kPMQualityHighest = 15
};
typedef UInt32 PMPaperType;

enum {
    kPMPaperTypeUnknown = 0,
    kPMPaperTypePlain = 1,
    kPMPaperTypeCoated = 2,
    kPMPaperTypePremium = 3,
    kPMPaperTypeGlossy = 4,
    kPMPaperTypeTransparency = 5,
    kPMPaperTypeTShirt = 6
};
typedef UInt16 PMScalingAlignment;

enum {
    kPMScalingPinTopLeft = 1,
    kPMScalingPinTopRight = 2,
    kPMScalingPinBottomLeft = 3,
    kPMScalingPinBottomRight = 4,
    kPMScalingCenterOnPaper = 5,
    kPMScalingCenterOnImgArea = 6
};
typedef UInt32 PMDuplexMode;

enum {
    kPMDuplexNone = 1,
    kPMDuplexNoTumble = 2,
    kPMDuplexTumble = 3,
    kPMSimplexTumble = 4
};
typedef UInt16 PMLayoutDirection;

enum {
    kPMLayoutLeftRightTopBottom = 1,
    kPMLayoutLeftRightBottomTop = 2,
    kPMLayoutRightLeftTopBottom = 3,
    kPMLayoutRightLeftBottomTop = 4,
    kPMLayoutTopBottomLeftRight = 5,
    kPMLayoutTopBottomRightLeft = 6,
    kPMLayoutBottomTopLeftRight = 7,
    kPMLayoutBottomTopRightLeft = 8
};
typedef UInt16 PMBorderType;

enum {
    kPMBorderSingleHairline = 1,
    kPMBorderDoubleHairline = 2,
    kPMBorderSingleThickline = 3,
    kPMBorderDoubleThickline = 4
};
typedef OptionBits PMPrintDialogOptionFlags;

enum {
    kPMHideInlineItems = (0L << 0),
    kPMShowDefaultInlineItems = (1L << 15),
    kPMShowInlineCopies = (1L << 0),
    kPMShowInlinePageRange = (1L << 1),
    kPMShowInlinePageRangeWithSelection = (1L << 6),
    kPMShowInlinePaperSize = (1L << 2),
    kPMShowInlineOrientation = (1L << 3),
    kPMShowInlineScale = (1L << 7),
    kPMShowPageAttributesPDE = (1L << 8)
};
typedef UInt16 PMPPDDomain;

enum {
    kAllPPDDomains = 1,
    kSystemPPDDomain = 2,
    kLocalPPDDomain = 3,
    kNetworkPPDDomain = 4,
    kUserPPDDomain = 5,
    kCUPSPPDDomain = 6
};

#define kPMPPDDescriptionType CFSTR("PMPPDDescriptionType")
#define kPMDocumentFormatDefault CFSTR("com.apple.documentformat.default")
#define kPMDocumentFormatPDF CFSTR("application/pdf")
#define kPMDocumentFormatPostScript CFSTR("application/postscript")
#define kPMGraphicsContextDefault CFSTR("com.apple.graphicscontext.default")
#define kPMGraphicsContextCoreGraphics CFSTR("com.apple.graphicscontext.coregraphics")
#define kPDFWorkflowItemURLKey CFSTR("itemURL")
#define kPDFWorkflowDisplayNameKey CFSTR("displayName")
#define kPDFWorkflowItemsKey CFSTR("items")
#define kPDFWorkflowModifiedKey CFSTR("wasModifiedInline")
#define kPMPrintSelectionTitleKey CFSTR("com.apple.printSelection.title")

enum {
    kPMNoError = noErr,
    kPMGeneralError = -30870,
    kPMOutOfScope = -30871,
    kPMInvalidParameter = paramErr,
    kPMNoDefaultPrinter = -30872,
    kPMNotImplemented = -30873,
    kPMNoSuchEntry = -30874,
    kPMInvalidPrintSettings = -30875,
    kPMInvalidPageFormat = -30876,
    kPMValueOutOfRange = -30877
};

enum {
    kPMInvalidPrintSession = -30879,
    kPMInvalidPrinter = -30880,
    kPMObjectInUse = -30881,
    kPMInvalidPreset = -30899
};

enum {
    kPMPrintAllPages = -1
};

enum {
    kPMUnlocked = 0
};

struct PMRect {
    double top;
    double left;
    double bottom;
    double right;
};
typedef struct PMRect PMRect;

struct PMResolution {
    double hRes;
    double vRes;
};
typedef struct PMResolution PMResolution;

struct PMLanguageInfo {
    Str32 level;
    Str32 version;
    Str32 release;
};
typedef struct PMLanguageInfo PMLanguageInfo;
typedef PMRect PMPaperMargins;

enum PMDataFormat {
    kPMDataFormatXMLDefault = 0,
    kPMDataFormatXMLMinimal = 1,
    kPMDataFormatXMLCompressed = 2
};
typedef enum PMDataFormat PMDataFormat;

#define kPMPresetGraphicsTypeKey CFSTR("com.apple.print.preset.graphicsType")
#define kPMPresetGraphicsTypePhoto CFSTR("Photo")
#define kPMPresetGraphicsTypeAll CFSTR("All")
#define kPMPresetGraphicsTypeGeneral CFSTR("General")
#define kPMPresetGraphicsTypeNone CFSTR("None")

#ifdef __cplusplus
}
#endif
