#pragma once
#include <os/availability.h>
#include <Carbon/Carbon.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kEventClassFont = 'font'
};

enum {
    kHICommandShowHideFontPanel = 'shfp'
};

enum {
    kEventFontPanelClosed = 1,
    kEventFontSelection = 2
};

enum {
    typeCTFontDescriptorRef = typeCFTypeRef,
    typeATSUFontID = typeUInt32,
    typeATSUSize = typeFixed,
    typeFMFontFamily = typeSInt16,
    typeFMFontStyle = typeSInt16,
    typeFMFontSize = typeSInt16,
    typeFontColor = typeRGBColor,
    kEventParamCTFontDescriptor = 'ctfd',
    kEventParamATSUFontID = 'auid',
    kEventParamATSUFontSize = 'ausz',
    kEventParamFMFontFamily = 'fmfm',
    kEventParamFMFontStyle = 'fmst',
    kEventParamFMFontSize = 'fmsz',
    kEventParamFontColor = 'fclr',
    kEventParamDictionary = 'dict',
    kEventParamViewAttributesDictionary = 'dadc'
};
extern const CFStringRef kFontPanelATSUFontIDKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelVariationAxesKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelVariationValuesKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelFeatureTypesKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelFeatureSelectorsKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelAttributesKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelAttributeTagsKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelAttributeSizesKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelAttributeValuesKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kFontPanelMouseTrackingState API_AVAILABLE(macos(10.5));
extern const CFStringRef kFontPanelBackgroundColorAttributeName API_AVAILABLE(macos(10.5));

enum {
    fontPanelShowErr = -8880,
    fontPanelSelectionStyleErr = -8881,
    fontPanelFontSelectionQDStyleVersionErr = -8882
};

enum {
    kFontSelectionATSUIType = 'astl',
    kFontSelectionQDType = 'qstl',
    kFontSelectionCoreTextType = 'ctfd'
};

enum {
    kFontSelectionQDStyleVersionZero = 0
};

#pragma pack(push, 2)
struct FontSelectionQDStyle {
    UInt32 version;
    FMFontFamilyInstance instance;
    FMFontSize size;
    Boolean hasColor;
    UInt8 reserved;
    RGBColor color;
};
#pragma pack(pop)
typedef struct FontSelectionQDStyle FontSelectionQDStyle;
typedef FontSelectionQDStyle *FontSelectionQDStylePtr;
extern Boolean FPIsFontPanelVisible(void) API_AVAILABLE(macos(10.2));
extern OSStatus FPShowHideFontPanel(void) API_AVAILABLE(macos(10.2));
extern OSStatus SetFontInfoForSelection(OSType iStyleType, UInt32 iNumStyles, void *iStyles, EventTargetRef iFPEventTarget) API_AVAILABLE(macos(10.2));
struct OpaqueFCFontDescriptorRef;
typedef struct OpaqueFCFontDescriptorRef *FCFontDescriptorRef;
extern CFArrayRef FCCopyCollectionNames(void) API_AVAILABLE(macos(10.3));
extern CFArrayRef FCCopyFontDescriptorsInCollection(CFStringRef iCollection) API_AVAILABLE(macos(10.3));
extern OSStatus FCAddCollection(CFStringRef iCollection, OptionBits iCollectionOptions) API_AVAILABLE(macos(10.3));
extern OSStatus FCRemoveCollection(CFStringRef iCollection) API_AVAILABLE(macos(10.3));
extern OSStatus FCAddFontDescriptorToCollection(FCFontDescriptorRef iDescriptor, CFStringRef iCollection) API_AVAILABLE(macos(10.3));
extern OSStatus FCRemoveFontDescriptorFromCollection(FCFontDescriptorRef iDescriptor, CFStringRef iCollection) API_AVAILABLE(macos(10.3));
extern const CFStringRef kFCFontFamilyAttribute API_AVAILABLE(macos(10.3));
extern const CFStringRef kFCFontNameAttribute API_AVAILABLE(macos(10.3));
extern const CFStringRef kFCFontFaceAttribute API_AVAILABLE(macos(10.3));
extern const CFStringRef kFCFontSizeAttribute API_AVAILABLE(macos(10.3));
extern const CFStringRef kFCFontVisibleNameAttribute API_AVAILABLE(macos(10.3));
extern const CFStringRef kFCFontCGColorAttribute API_AVAILABLE(macos(10.3));
extern FCFontDescriptorRef FCFontDescriptorCreateWithFontAttributes(CFDictionaryRef iAttributes) API_AVAILABLE(macos(10.3));
extern FCFontDescriptorRef FCFontDescriptorCreateWithName(CFStringRef iFontName, CGFloat iSize) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
