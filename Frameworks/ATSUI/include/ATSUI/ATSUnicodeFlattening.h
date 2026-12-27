#pragma once
#include <os/availability.h>
#include <ATSUI/ATSUnicodeTypes.h>
#include <AvailabilityMacros.h>

typedef UInt32 ATSUFlattenedDataStreamFormat;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kATSUDataStreamUnicodeStyledText = 'ustl'
};
typedef UInt32 ATSUFlattenStyleRunOptions;

enum {
    kATSUFlattenOptionNoOptionsMask = 0
};
typedef UInt32 ATSUUnFlattenStyleRunOptions;

enum {
    kATSUUnFlattenOptionNoOptionsMask = 0
};

#pragma pack(push, 2)
struct ATSUStyleRunInfo {
    UInt32 runLength;
    UInt32 styleObjectIndex;
};
#pragma pack(pop)
typedef struct ATSUStyleRunInfo ATSUStyleRunInfo;

enum {
    kATSFlatDataUstlVersion0 = 0,
    kATSFlatDataUstlVersion1 = 1,
    kATSFlatDataUstlVersion2 = 2,
    kATSFlatDataUstlCurrentVersion = kATSFlatDataUstlVersion2
};

#pragma pack(push, 2)
struct ATSFlatDataMainHeaderBlock {
    UInt32 version;
    UInt32 sizeOfDataBlock;
    UInt32 offsetToTextLayouts;
    UInt32 offsetToStyleRuns;
    UInt32 offsetToStyleList;
};
#pragma pack(pop)
typedef struct ATSFlatDataMainHeaderBlock ATSFlatDataMainHeaderBlock;

#pragma pack(push, 2)
struct ATSFlatDataTextLayoutDataHeader {
    UInt32 sizeOfLayoutData;
    UInt32 textLayoutLength;
    UInt32 offsetToLayoutControls;
    UInt32 offsetToLineInfo;
};
#pragma pack(pop)
typedef struct ATSFlatDataTextLayoutDataHeader ATSFlatDataTextLayoutDataHeader;

#pragma pack(push, 2)
struct ATSFlatDataTextLayoutHeader {
    UInt32 numFlattenedTextLayouts;
    ATSFlatDataTextLayoutDataHeader flattenedTextLayouts[1];
};
#pragma pack(pop)
typedef struct ATSFlatDataTextLayoutHeader ATSFlatDataTextLayoutHeader;

#pragma pack(push, 2)
struct ATSFlatDataLayoutControlsDataHeader {
    UInt32 numberOfLayoutControls;
    ATSUAttributeInfo controlArray[1];
};
#pragma pack(pop)
typedef struct ATSFlatDataLayoutControlsDataHeader ATSFlatDataLayoutControlsDataHeader;

#pragma pack(push, 2)
struct ATSFlatDataLineInfoData {
    UInt32 lineLength;
    UInt32 numberOfLineControls;
};
#pragma pack(pop)
typedef struct ATSFlatDataLineInfoData ATSFlatDataLineInfoData;

#pragma pack(push, 2)
struct ATSFlatDataLineInfoHeader {
    UInt32 numberOfLines;
    ATSFlatDataLineInfoData lineInfoArray[1];
};
#pragma pack(pop)
typedef struct ATSFlatDataLineInfoHeader ATSFlatDataLineInfoHeader;

#pragma pack(push, 2)
struct ATSFlatDataStyleRunDataHeader {
    UInt32 numberOfStyleRuns;
    ATSUStyleRunInfo styleRunArray[1];
};
#pragma pack(pop)
typedef struct ATSFlatDataStyleRunDataHeader ATSFlatDataStyleRunDataHeader;

#pragma pack(push, 2)
struct ATSFlatDataStyleListStyleDataHeader {
    UInt32 sizeOfStyleInfo;
    UInt32 numberOfSetAttributes;
    UInt32 numberOfSetFeatures;
    UInt32 numberOfSetVariations;
};
#pragma pack(pop)
typedef struct ATSFlatDataStyleListStyleDataHeader ATSFlatDataStyleListStyleDataHeader;

#pragma pack(push, 2)
struct ATSFlatDataStyleListHeader {
    UInt32 numberOfStyles;
    ATSFlatDataStyleListStyleDataHeader styleDataArray[1];
};
#pragma pack(pop)
typedef struct ATSFlatDataStyleListHeader ATSFlatDataStyleListHeader;

struct ATSFlatDataStyleListFeatureData {
    ATSUFontFeatureType theFeatureType;
    ATSUFontFeatureSelector theFeatureSelector;
};
typedef struct ATSFlatDataStyleListFeatureData ATSFlatDataStyleListFeatureData;

#pragma pack(push, 2)
struct ATSFlatDataStyleListVariationData {
    ATSUFontVariationAxis theVariationAxis;
    ATSUFontVariationValue theVariationValue;
};
#pragma pack(pop)
typedef struct ATSFlatDataStyleListVariationData ATSFlatDataStyleListVariationData;
typedef UInt32 ATSFlatDataFontSpeciferType;

enum {
    kATSFlattenedFontSpecifierRawNameData = 'namd'
};

#pragma pack(push, 2)
struct ATSFlatDataFontNameDataHeader {
    ATSFlatDataFontSpeciferType nameSpecifierType;
    UInt32 nameSpecifierSize;
};
#pragma pack(pop)
typedef struct ATSFlatDataFontNameDataHeader ATSFlatDataFontNameDataHeader;

#pragma pack(push, 2)
struct ATSFlatDataFontSpecRawNameData {
    FontNameCode fontNameType;
    FontPlatformCode fontNamePlatform;
    FontScriptCode fontNameScript;
    FontLanguageCode fontNameLanguage;
    UInt32 fontNameLength;
};
#pragma pack(pop)
typedef struct ATSFlatDataFontSpecRawNameData ATSFlatDataFontSpecRawNameData;

#pragma pack(push, 2)
struct ATSFlatDataFontSpecRawNameDataHeader {
    UInt32 numberOfFlattenedNames;
    ATSFlatDataFontSpecRawNameData nameDataArray[1];
};
#pragma pack(pop)
typedef struct ATSFlatDataFontSpecRawNameDataHeader ATSFlatDataFontSpecRawNameDataHeader;

#ifdef __cplusplus
}
#endif
