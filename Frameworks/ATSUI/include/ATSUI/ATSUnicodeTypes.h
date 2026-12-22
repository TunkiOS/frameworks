#pragma once
#include <os/availability.h>
#include <ATS/ATSLayoutTypes.h>
#include <QD/Quickdraw.h>
#include <ATS/SFNTTypes.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueATSUTextLayout;
typedef struct OpaqueATSUTextLayout *ATSUTextLayout;
struct OpaqueATSUStyle;
typedef struct OpaqueATSUStyle *ATSUStyle;
struct OpaqueATSUFontFallbacks;
typedef struct OpaqueATSUFontFallbacks *ATSUFontFallbacks;
typedef Fixed ATSUTextMeasurement;
typedef FMFont ATSUFontID;
typedef UInt16 ATSUFontFeatureType;
typedef UInt16 ATSUFontFeatureSelector;
typedef FourCharCode ATSUFontVariationAxis;
typedef Fixed ATSUFontVariationValue;
typedef UInt32 ATSUAttributeTag;

enum {
    kATSULineWidthTag = 1,
    kATSULineRotationTag = 2,
    kATSULineDirectionTag = 3,
    kATSULineJustificationFactorTag = 4,
    kATSULineFlushFactorTag = 5,
    kATSULineBaselineValuesTag = 6,
    kATSULineLayoutOptionsTag = 7,
    kATSULineAscentTag = 8,
    kATSULineDescentTag = 9,
    kATSULineLangRegionTag = 10,
    kATSULineTextLocatorTag = 11,
    kATSULineTruncationTag = 12,
    kATSULineFontFallbacksTag = 13,
    kATSULineDecimalTabCharacterTag = 14,
    kATSULayoutOperationOverrideTag = 15,
    kATSULineHighlightCGColorTag = 17,
    kATSUMaxLineTag = 18,
    kATSULineLanguageTag = 10,
    kATSUCGContextTag = 32767,
    kATSUQDBoldfaceTag = 256,
    kATSUQDItalicTag = 257,
    kATSUQDUnderlineTag = 258,
    kATSUQDCondensedTag = 259,
    kATSUQDExtendedTag = 260,
    kATSUFontTag = 261,
    kATSUSizeTag = 262,
    kATSUColorTag = 263,
    kATSULangRegionTag = 264,
    kATSUVerticalCharacterTag = 265,
    kATSUImposeWidthTag = 266,
    kATSUBeforeWithStreamShiftTag = 267,
    kATSUAfterWithStreamShiftTag = 268,
    kATSUCrossStreamShiftTag = 269,
    kATSUTrackingTag = 270,
    kATSUHangingInhibitFactorTag = 271,
    kATSUKerningInhibitFactorTag = 272,
    kATSUDecompositionFactorTag = 273,
    kATSUBaselineClassTag = 274,
    kATSUPriorityJustOverrideTag = 275,
    kATSUNoLigatureSplitTag = 276,
    kATSUNoCaretAngleTag = 277,
    kATSUSuppressCrossKerningTag = 278,
    kATSUNoOpticalAlignmentTag = 279,
    kATSUForceHangingTag = 280,
    kATSUNoSpecialJustificationTag = 281,
    kATSUStyleTextLocatorTag = 282,
    kATSUStyleRenderingOptionsTag = 283,
    kATSUAscentTag = 284,
    kATSUDescentTag = 285,
    kATSULeadingTag = 286,
    kATSUGlyphSelectorTag = 287,
    kATSURGBAlphaColorTag = 288,
    kATSUFontMatrixTag = 289,
    kATSUStyleUnderlineCountOptionTag = 290,
    kATSUStyleUnderlineColorOptionTag = 291,
    kATSUStyleStrikeThroughTag = 292,
    kATSUStyleStrikeThroughCountOptionTag = 293,
    kATSUStyleStrikeThroughColorOptionTag = 294,
    kATSUStyleDropShadowTag = 295,
    kATSUStyleDropShadowBlurOptionTag = 296,
    kATSUStyleDropShadowOffsetOptionTag = 297,
    kATSUStyleDropShadowColorOptionTag = 298,
    kATSUMaxStyleTag = 299,
    kATSULanguageTag = 264,
    kATSUMaxATSUITagValue = 65535
};
typedef void *ATSUAttributeValuePtr;
typedef const void *ConstATSUAttributeValuePtr;

#pragma pack(push, 2)
struct ATSUAttributeInfo {
    ATSUAttributeTag fTag;
    ByteCount fValueSize;
};
#pragma pack(pop)
typedef struct ATSUAttributeInfo ATSUAttributeInfo;

#pragma pack(push, 2)
struct ATSUCaret {
    Fixed fX;
    Fixed fY;
    Fixed fDeltaX;
    Fixed fDeltaY;
};
#pragma pack(pop)
typedef struct ATSUCaret ATSUCaret;
typedef UInt16 ATSUCursorMovementType;

enum {
    kATSUByCharacter = 0,
    kATSUByTypographicCluster = 1,
    kATSUByWord = 2,
    kATSUByCharacterCluster = 3,
    kATSUByCluster = 1
};
typedef UInt32 ATSULineTruncation;

enum {
    kATSUTruncateNone = 0,
    kATSUTruncateStart = 1,
    kATSUTruncateEnd = 2,
    kATSUTruncateMiddle = 3,
    kATSUTruncateSpecificationMask = 7,
    kATSUTruncFeatNoSquishing = 8
};
typedef UInt16 ATSUStyleLineCountType;

enum {
    kATSUStyleSingleLineCount = 1,
    kATSUStyleDoubleLineCount = 2
};
typedef UInt16 ATSUVerticalCharacterType;

enum {
    kATSUStronglyHorizontal = 0,
    kATSUStronglyVertical = 1
};
typedef UInt16 ATSUStyleComparison;

enum {
    kATSUStyleUnequal = 0,
    kATSUStyleContains = 1,
    kATSUStyleEquals = 2,
    kATSUStyleContainedBy = 3
};
typedef UInt16 ATSUFontFallbackMethod;

enum {
    kATSUDefaultFontFallbacks = 0,
    kATSULastResortOnlyFallback = 1,
    kATSUSequentialFallbacksPreferred = 2,
    kATSUSequentialFallbacksExclusive = 3
};
typedef UInt16 ATSUTabType;

enum {
    kATSULeftTab = 0,
    kATSUCenterTab = 1,
    kATSURightTab = 2,
    kATSUDecimalTab = 3,
    kATSUNumberTabTypes = 4
};

#pragma pack(push, 2)
struct ATSUTab {
    ATSUTextMeasurement tabPosition;
    ATSUTabType tabType;
};
#pragma pack(pop)
typedef struct ATSUTab ATSUTab;

#pragma pack(push, 2)
struct ATSURGBAlphaColor {
    float red;
    float green;
    float blue;
    float alpha;
};
#pragma pack(pop)
typedef struct ATSURGBAlphaColor ATSURGBAlphaColor;
typedef UInt16 GlyphCollection;

enum {
    kGlyphCollectionGID = 0,
    kGlyphCollectionAdobeCNS1 = 1,
    kGlyphCollectionAdobeGB1 = 2,
    kGlyphCollectionAdobeJapan1 = 3,
    kGlyphCollectionAdobeJapan2 = 4,
    kGlyphCollectionAdobeKorea1 = 5,
    kGlyphCollectionUnspecified = 255
};

struct ATSUGlyphSelector {
    GlyphCollection collection;
    GlyphID glyphID;
};
typedef struct ATSUGlyphSelector ATSUGlyphSelector;

#pragma pack(push, 2)
struct ATSUGlyphInfo {
    GlyphID glyphID;
    UInt16 reserved;
    UInt32 layoutFlags;
    UniCharArrayOffset charIndex;
    ATSUStyle style;
    Float32 deltaY;
    Float32 idealX;
    SInt16 screenX;
    SInt16 caretX;
};
#pragma pack(pop)
typedef struct ATSUGlyphInfo ATSUGlyphInfo;

#pragma pack(push, 2)
struct ATSUGlyphInfoArray {
    ATSUTextLayout layout;
    ItemCount numGlyphs;
    ATSUGlyphInfo glyphs[1];
};
#pragma pack(pop)
typedef struct ATSUGlyphInfoArray ATSUGlyphInfoArray;
typedef UInt32 ATSUHighlightMethod;

enum {
    kInvertHighlighting = 0,
    kRedrawHighlighting = 1
};
typedef UInt32 ATSUBackgroundDataType;

enum {
    kATSUBackgroundColor = 0,
    kATSUBackgroundCallback = 1
};
typedef ATSURGBAlphaColor ATSUBackgroundColor;
typedef Boolean (*RedrawBackgroundProcPtr)(ATSUTextLayout, UniCharArrayOffset, UniCharCount, ATSTrapezoid *, ItemCount);
typedef RedrawBackgroundProcPtr RedrawBackgroundUPP;

#pragma pack(push, 2)
union ATSUBackgroundData {
    ATSUBackgroundColor backgroundColor;
    RedrawBackgroundUPP backgroundUPP;
};
#pragma pack(pop)
typedef union ATSUBackgroundData ATSUBackgroundData;

#pragma pack(push, 2)
struct ATSUUnhighlightData {
    ATSUBackgroundDataType dataType;
    ATSUBackgroundData unhighlightData;
};
#pragma pack(pop)
typedef struct ATSUUnhighlightData ATSUUnhighlightData;

enum {
    kATSULeftToRightBaseDirection = 0,
    kATSURightToLeftBaseDirection = 1
};

enum {
    kATSUInvalidFontID = 0
};

enum {
    kATSUUseLineControlWidth = 2147483647
};

enum {
    kATSUNoSelector = 65535
};

enum {
    kATSUFromTextBeginning = (UInt32)4294967295U,
    kATSUToTextEnd = (UInt32)4294967295U,
    kATSUFromPreviousLayout = (UInt32)4294967294U,
    kATSUFromFollowingLayout = (UInt32)4294967293U
};

enum {
    kATSUUseGrafPortPenLoc = (UInt32)4294967295U,
    kATSUClearAll = (UInt32)4294967295U
};

#ifdef __cplusplus
}
#endif
