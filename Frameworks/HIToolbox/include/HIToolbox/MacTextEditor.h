/// The Multilingual Text Engine: text objects with styles, actions and data.
#ifndef __MACTEXTEDITOR__
#define __MACTEXTEDITOR__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Drag.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/HIView.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/TextServices.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The opaque struct behind a TXN object reference.
struct OpaqueTXNObject;

/// An opaque reference to a TXN object.
typedef struct OpaqueTXNObject *TXNObject;

/// The TXN version value type.
typedef UInt32 TXNVersionValue;

/// The TXN frame ID type.
typedef UInt32 TXNFrameID;

/// TXN values.
enum {
    /// Error: TXN disabled functionality.
    kTXNDisabledFunctionalityErr = -22019,
    /// Error: TXN operation not allowed.
    kTXNOperationNotAllowedErr = -22020
};

/// TXN will default to values.
enum {
    /// TXN will default to: ATSUI bit.
    kTXNWillDefaultToATSUIBit = 0,
    /// TXN will default to: carbon event bit.
    kTXNWillDefaultToCarbonEventBit = 1
};

/// The TXN feature bits type.
typedef OptionBits TXNFeatureBits;

/// TXN will default to values.
enum {
    /// TXN will default to: ATSUI mask.
    kTXNWillDefaultToATSUIMask = 1 << kTXNWillDefaultToATSUIBit,
    /// TXN will default to: carbon event mask.
    kTXNWillDefaultToCarbonEventMask = 1 << kTXNWillDefaultToCarbonEventBit
};

/// Constants.
enum {
    /// TXN draw grow icon bit.
    kTXNDrawGrowIconBit = 0,
    /// TXN show window bit.
    kTXNShowWindowBit = 1,
    /// TXN want h scroll bar bit.
    kTXNWantHScrollBarBit = 2,
    /// TXN want v scroll bar bit.
    kTXNWantVScrollBarBit = 3,
    /// TXN read only bit.
    kTXNReadOnlyBit = 5,
    /// TXN no selection bit.
    kTXNNoSelectionBit = 7,
    /// TXN save styles as STYL resource bit.
    kTXNSaveStylesAsSTYLResourceBit = 8,
    /// Output text in unicode encoding bit.
    kOutputTextInUnicodeEncodingBit = 9,
    /// TXN do not install drag procs bit.
    kTXNDoNotInstallDragProcsBit = 10,
    /// TXN always wrap at view edge bit.
    kTXNAlwaysWrapAtViewEdgeBit = 11,
    /// TXN dont draw selection when inactive bit.
    kTXNDontDrawSelectionWhenInactiveBit = 13,
    /// TXN single line only bit.
    kTXNSingleLineOnlyBit = 14,
    /// TXN disable drag and drop bit.
    kTXNDisableDragAndDropBit = 15,
    /// TXN monostyled text bit.
    kTXNMonostyledTextBit = 17,
    /// TXN do font substitution bit.
    kTXNDoFontSubstitutionBit = 22
};

/// The TXN frame options type.
typedef OptionBits TXNFrameOptions;

/// Constants.
enum {
    /// TXN draw grow icon mask.
    kTXNDrawGrowIconMask = 1 << kTXNDrawGrowIconBit,
    /// TXN show window mask.
    kTXNShowWindowMask = 1 << kTXNShowWindowBit,
    /// TXN want h scroll bar mask.
    kTXNWantHScrollBarMask = 1 << kTXNWantHScrollBarBit,
    /// TXN want v scroll bar mask.
    kTXNWantVScrollBarMask = 1 << kTXNWantVScrollBarBit,
    /// TXN read only mask.
    kTXNReadOnlyMask = 1 << kTXNReadOnlyBit,
    /// TXN no selection mask.
    kTXNNoSelectionMask = 1 << kTXNNoSelectionBit,
    /// TXN save styles as STYL resource mask.
    kTXNSaveStylesAsSTYLResourceMask = 1 << kTXNSaveStylesAsSTYLResourceBit,
    /// Output text in unicode encoding mask.
    kOutputTextInUnicodeEncodingMask = 1 << kOutputTextInUnicodeEncodingBit,
    /// TXN do not install drag procs mask.
    kTXNDoNotInstallDragProcsMask = 1 << kTXNDoNotInstallDragProcsBit,
    /// TXN always wrap at view edge mask.
    kTXNAlwaysWrapAtViewEdgeMask = 1 << kTXNAlwaysWrapAtViewEdgeBit,
    /// TXN dont draw selection when inactive mask.
    kTXNDontDrawSelectionWhenInactiveMask = 1 << kTXNDontDrawSelectionWhenInactiveBit,
    /// TXN single line only mask.
    kTXNSingleLineOnlyMask = 1 << kTXNSingleLineOnlyBit,
    /// TXN disable drag and drop mask.
    kTXNDisableDragAndDropMask = 1 << kTXNDisableDragAndDropBit,
    /// TXN monostyled text mask.
    kTXNMonostyledTextMask = 1 << kTXNMonostyledTextBit,
    /// TXN do font substitution mask.
    kTXNDoFontSubstitutionMask = 1 << kTXNDoFontSubstitutionBit
};

/// The TXN file type type.
typedef OSType TXNFileType;

/// Constants.
enum {
    /// TXN text file.
    kTXNTextFile = 'TEXT',
    /// TXNAIFF file.
    kTXNAIFFFile = 'AIFF',
    /// TXN unicode text file.
    kTXNUnicodeTextFile = 'utxt',
    /// TXN textension file.
    kTXNTextensionFile = 'txtn'
};

/// The TXN permanent text encoding type type.
typedef UInt32 TXNPermanentTextEncodingType;

/// TXN values.
enum {
    /// TXN: system default encoding.
    kTXNSystemDefaultEncoding = 0,
    /// TXN: mac OS encoding.
    kTXNMacOSEncoding = 1,
    /// TXN: unicode encoding.
    kTXNUnicodeEncoding = 2
};

/// The TXN data type type.
typedef OSType TXNDataType;

/// TXN values.
enum {
    /// TXN: text data.
    kTXNTextData = 'TEXT',
    /// TXN: unicode text data.
    kTXNUnicodeTextData = 'utxt',
    /// TXN: rich text format data.
    kTXNRichTextFormatData = 'RTF '
};

/// TXN action typing.
extern const CFStringRef kTXNActionTyping AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action cut.
extern const CFStringRef kTXNActionCut AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action paste.
extern const CFStringRef kTXNActionPaste AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action clear.
extern const CFStringRef kTXNActionClear AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change font.
extern const CFStringRef kTXNActionChangeFont AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change color.
extern const CFStringRef kTXNActionChangeColor AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change size.
extern const CFStringRef kTXNActionChangeSize AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change style.
extern const CFStringRef kTXNActionChangeStyle AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action align left.
extern const CFStringRef kTXNActionAlignLeft AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action align center.
extern const CFStringRef kTXNActionAlignCenter AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action align right.
extern const CFStringRef kTXNActionAlignRight AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action drop.
extern const CFStringRef kTXNActionDrop AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action move.
extern const CFStringRef kTXNActionMove AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change font feature.
extern const CFStringRef kTXNActionChangeFontFeature AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change font variation.
extern const CFStringRef kTXNActionChangeFontVariation AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change glyph variation.
extern const CFStringRef kTXNActionChangeGlyphVariation AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action change text position.
extern const CFStringRef kTXNActionChangeTextPosition AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action undo last.
extern const CFStringRef kTXNActionUndoLast AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// The TXN tab type type.
typedef SInt8 TXNTabType;

/// TXN values.
enum {
    /// TXN: right tab.
    kTXNRightTab = -1,
    /// TXN: left tab.
    kTXNLeftTab = 0,
    /// TXN: center tab.
    kTXNCenterTab = 1
};

/// The layout of a TXN tab.
struct TXNTab {
    /// Value.
    SInt16 value;
    /// Tab type.
    TXNTabType tabType;
    /// Filler.
    UInt8 filler;
};

/// The TXN tab record.
typedef struct TXNTab TXNTab;

/// TXN values.
enum {
    /// TXN: left to right.
    kTXNLeftToRight = 0,
    /// TXN: right to left.
    kTXNRightToLeft = 1
};

/// TXN values.
enum {
    /// TXN: flush default.
    kTXNFlushDefault = 0,
    /// TXN: flush left.
    kTXNFlushLeft = 1,
    /// TXN: flush right.
    kTXNFlushRight = 2,
    /// TXN: center.
    kTXNCenter = 4,
    /// TXN: full just.
    kTXNFullJust = 8,
    /// TXN: force full just.
    kTXNForceFullJust = 16
};

/// The layout of a TXN margins.
struct TXNMargins {
    /// Top margin.
    SInt16 topMargin;
    /// Left margin.
    SInt16 leftMargin;
    /// Bottom margin.
    SInt16 bottomMargin;
    /// Right margin.
    SInt16 rightMargin;
};

/// The TXN margins record.
typedef struct TXNMargins TXNMargins;

/// The TXN control tag type.
typedef FourCharCode TXNControlTag;

/// Constants.
enum {
    /// TXN line direction tag.
    kTXNLineDirectionTag = 'lndr',
    /// TXN justification tag.
    kTXNJustificationTag = 'just',
    /// TXNIO privileges tag.
    kTXNIOPrivilegesTag = 'iopv',
    /// TXN selection state tag.
    kTXNSelectionStateTag = 'slst',
    /// TXN inline state tag.
    kTXNInlineStateTag = 'inst',
    /// TXN word wrap state tag.
    kTXNWordWrapStateTag = 'wwrs',
    /// TXN auto indent state tag.
    kTXNAutoIndentStateTag = 'auin',
    /// TXN tab settings tag.
    kTXNTabSettingsTag = 'tabs',
    /// TXN ref con tag.
    kTXNRefConTag = 'rfcn',
    /// TXN margins tag.
    kTXNMarginsTag = 'marg',
    /// TXN flatten movies tag.
    kTXNFlattenMoviesTag = 'flat',
    /// TXN do font substitution.
    kTXNDoFontSubstitution = 'fSub',
    /// TXN no user IO tag.
    kTXNNoUserIOTag = 'nuio',
    /// TXN use carbon events.
    kTXNUseCarbonEvents = 'cbcb',
    /// TXN draw selection when inactive tag.
    kTXNDrawSelectionWhenInactiveTag = 'dsln',
    /// TXN disable drag and drop tag.
    kTXNDisableDragAndDropTag = 'drag',
    /// TXN single level undo tag.
    kTXNSingleLevelUndoTag = 'undo',
    /// TXN visibility tag.
    kTXNVisibilityTag = 'visb',
    /// TXN disable layout and draw tag.
    kTXNDisableLayoutAndDrawTag = kTXNVisibilityTag,
    /// TXN auto scroll behavior tag.
    kTXNAutoScrollBehaviorTag = 'sbev'
};

/// TXN clear values.
enum {
    /// TXN clear: this control.
    kTXNClearThisControl = -1,
    /// TXN clear: these font features.
    kTXNClearTheseFontFeatures = -2147483648
};

/// TXN read values.
enum {
    /// TXN read: write.
    kTXNReadWrite = 0,
    /// TXN read: only.
    kTXNReadOnly = 1
};

/// TXN selection values.
enum {
    /// TXN selection: on.
    kTXNSelectionOn = 1,
    /// TXN selection: off.
    kTXNSelectionOff = 0
};

/// TXN use values.
enum {
    /// TXN use: inline.
    kTXNUseInline = 0,
    /// TXN use: bottomline.
    kTXNUseBottomline = 1
};

/// TXN values.
enum {
    /// TXN: auto wrap.
    kTXNAutoWrap = 0,
    /// TXN: no auto wrap.
    kTXNNoAutoWrap = 1
};

/// TXN auto indent values.
enum {
    /// TXN auto indent: off.
    kTXNAutoIndentOff = 0,
    /// TXN auto indent: on.
    kTXNAutoIndentOn = 1
};

/// TXN values.
enum {
    /// TXN: dont draw selection when inactive.
    kTXNDontDrawSelectionWhenInactive = 0,
    /// TXN: draw selection when inactive.
    kTXNDrawSelectionWhenInactive = 1
};

/// TXN values.
enum {
    /// TXN: enable drag and drop.
    kTXNEnableDragAndDrop = 0,
    /// TXN: disable drag and drop.
    kTXNDisableDragAndDrop = 1
};

/// TXN values.
enum {
    /// TXN: disable layout and draw.
    kTXNDisableLayoutAndDraw = 1,
    /// TXN: enable layout and draw.
    kTXNEnableLayoutAndDraw = 0
};

/// The layout of a TXN control data.
union TXNControlData {
    /// U value.
    unsigned long uValue;
    /// S value.
    long sValue;
    /// Tab value.
    TXNTab tabValue;
    /// Margins ptr.
    TXNMargins *marginsPtr;
};

/// The TXN control data type.
typedef union TXNControlData TXNControlData;

/// The TXN auto scroll behavior type.
typedef UInt32 TXNAutoScrollBehavior;

/// TXN auto scroll values.
enum {
    /// TXN auto scroll: insertion into view.
    kTXNAutoScrollInsertionIntoView = 0,
    /// TXN auto scroll: never.
    kTXNAutoScrollNever = 1,
    /// TXN auto scroll: when insertion visible.
    kTXNAutoScrollWhenInsertionVisible = 2
};

/// The TXN offset type.
typedef UInt32 TXNOffset;

/// TXN values.
enum {
    /// TXN: use current selection.
    kTXNUseCurrentSelection = -1,
    /// TXN: start offset.
    kTXNStartOffset = 0,
    /// TXN: end offset.
    kTXNEndOffset = 0x7FFFFFFF
};

/// TXN show values.
enum {
    /// TXN show: start.
    kTXNShowStart = 0,
    /// TXN show: end.
    kTXNShowEnd = 1
};

/// TXN values.
enum {
    /// TXN: single style per text document res type.
    kTXNSingleStylePerTextDocumentResType = 'MPSR',
    /// TXN: multiple styles per text document res type.
    kTXNMultipleStylesPerTextDocumentResType = 'styl'
};

/// The TXN hyper link state type.
typedef UInt32 TXNHyperLinkState;

/// TXN link values.
enum {
    /// TXN link: not pressed.
    kTXNLinkNotPressed = 0,
    /// TXN link: was pressed.
    kTXNLinkWasPressed = 1,
    /// TXN link: tracking.
    kTXNLinkTracking = 3
};

/// The TXN type run attributes type.
typedef FourCharCode TXNTypeRunAttributes;

/// Constants.
enum {
    /// TXN text encoding attribute.
    kTXNTextEncodingAttribute = 'encd',
    /// TXNATSUI font features attribute.
    kTXNATSUIFontFeaturesAttribute = 'atfe',
    /// TXNATSUI font variations attribute.
    kTXNATSUIFontVariationsAttribute = 'atva',
    /// TXNURL attribute.
    kTXNURLAttribute = 'urla',
    /// TXNATSUI style.
    kTXNATSUIStyle = 'astl'
};

/// The TXN type run attribute sizes type.
typedef ByteCount TXNTypeRunAttributeSizes;

/// Constants.
enum {
    /// TXN text encoding attribute size.
    kTXNTextEncodingAttributeSize = 4,
    /// TXNATSUI style size.
    kTXNATSUIStyleSize = 8
};

/// The layout of a TXNATSUI features.
struct TXNATSUIFeatures {
    /// Feature count.
    ItemCount featureCount;
    /// Feature types.
    ATSUFontFeatureType *featureTypes;
    /// Feature selectors.
    ATSUFontFeatureSelector *featureSelectors;
};

/// The TXNATSUI features record.
typedef struct TXNATSUIFeatures TXNATSUIFeatures;

/// The layout of a TXNATSUI variations.
struct TXNATSUIVariations {
    /// Variation count.
    ItemCount variationCount;
    /// Variation axis.
    ATSUFontVariationAxis *variationAxis;
    /// Variation values.
    ATSUFontVariationValue *variationValues;
};

/// The TXNATSUI variations record.
typedef struct TXNATSUIVariations TXNATSUIVariations;

/// The layout of a TXN attribute data.
union TXNAttributeData {
    /// Data ptr.
    void *dataPtr;
    /// Data value.
    UInt32 dataValue;
    /// Atsu features.
    TXNATSUIFeatures *atsuFeatures;
    /// Atsu variations.
    TXNATSUIVariations *atsuVariations;
    /// Url reference.
    CFURLRef urlReference;
};

/// The TXN attribute data type.
typedef union TXNAttributeData TXNAttributeData;

/// The layout of a TXN type attributes.
struct TXNTypeAttributes {
    /// Tag.
    TXNTypeRunAttributes tag;
    /// Size.
    ByteCount size;
    /// Data.
    TXNAttributeData data;
};

/// The TXN type attributes record.
typedef struct TXNTypeAttributes TXNTypeAttributes;

/// TXN values.
enum {
    /// TXN: dont care type size.
    kTXNDontCareTypeSize = -1,
    /// TXN: dont care type style.
    kTXNDontCareTypeStyle = 0xFF,
    /// TXN: increment type size.
    kTXNIncrementTypeSize = 0x00000001,
    /// TXN: decrement type size.
    kTXNDecrementTypeSize = -2147483648,
    /// TXN: use script default value.
    kTXNUseScriptDefaultValue = -1,
    /// TXN: no font variations.
    kTXNNoFontVariations = 0x7FFF
};

/// Constants.
enum {
    /// TXN font continuous bit.
    kTXNFontContinuousBit = 0,
    /// TXN size continuous bit.
    kTXNSizeContinuousBit = 1,
    /// TXN style continuous bit.
    kTXNStyleContinuousBit = 2,
    /// TXN color continuous bit.
    kTXNColorContinuousBit = 3,
    /// TXNATSUI style continuous bit.
    kTXNATSUIStyleContinuousBit = 4
};

/// The TXN continuous flags type.
typedef OptionBits TXNContinuousFlags;

/// Constants.
enum {
    /// TXN font continuous mask.
    kTXNFontContinuousMask = 1 << kTXNFontContinuousBit,
    /// TXN size continuous mask.
    kTXNSizeContinuousMask = 1 << kTXNSizeContinuousBit,
    /// TXN style continuous mask.
    kTXNStyleContinuousMask = 1 << kTXNStyleContinuousBit,
    /// TXN color continuous mask.
    kTXNColorContinuousMask = 1 << kTXNColorContinuousBit,
    /// TXNATSUI style continuous mask.
    kTXNATSUIStyleContinuousMask = 1 << kTXNATSUIStyleContinuousBit
};

/// TXN values.
enum {
    /// TXN: ignore case bit.
    kTXNIgnoreCaseBit = 0,
    /// TXN: entire word bit.
    kTXNEntireWordBit = 1,
    /// TXN: use encoding word rules bit.
    kTXNUseEncodingWordRulesBit = 31
};

/// The TXN match options type.
typedef OptionBits TXNMatchOptions;

/// TXN values.
enum {
    /// TXN: ignore case mask.
    kTXNIgnoreCaseMask = 1 << kTXNIgnoreCaseBit,
    /// TXN: entire word mask.
    kTXNEntireWordMask = 1 << kTXNEntireWordBit,
    /// TXN: use encoding word rules mask.
    kTXNUseEncodingWordRulesMask = -2147483648
};

/// The layout of a TXN match text record.
struct TXNMatchTextRecord {
    /// I text ptr.
    const void *iTextPtr;
    /// I text to match length.
    long iTextToMatchLength;
    /// I text encoding.
    TextEncoding iTextEncoding;
};

/// The TXN match text record record.
typedef struct TXNMatchTextRecord TXNMatchTextRecord;

/// The TXN background type type.
typedef UInt32 TXNBackgroundType;

/// Constants.
enum {
    /// TXN background type RGB.
    kTXNBackgroundTypeRGB = 1
};

/// The layout of a TXN background data.
struct TXNBackgroundData {
    /// Color.
    RGBColor color;
};

/// The TXN background data record.
typedef struct TXNBackgroundData TXNBackgroundData;

/// The layout of a TXN background.
struct TXNBackground {
    /// Bg type.
    TXNBackgroundType bgType;
    /// Bg.
    TXNBackgroundData bg;
};

/// The TXN background record.
typedef struct TXNBackground TXNBackground;

/// TXN action count of text changes.
extern const CFStringRef kTXNActionCountOfTextChanges AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action count of style changes.
extern const CFStringRef kTXNActionCountOfStyleChanges AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN action count of all changes.
extern const CFStringRef kTXNActionCountOfAllChanges AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// The TXN scroll unit type.
typedef UInt32 TXNScrollUnit;

/// TXN scroll units in values.
enum {
    /// TXN scroll units in: pixels.
    kTXNScrollUnitsInPixels = 0,
    /// TXN scroll units in: lines.
    kTXNScrollUnitsInLines = 1,
    /// TXN scroll units in: view rects.
    kTXNScrollUnitsInViewRects = 2
};

/// The TXN scroll bar orientation type.
typedef UInt32 TXNScrollBarOrientation;

/// TXN values.
enum {
    /// TXN: horizontal.
    kTXNHorizontal = 0,
    /// TXN: vertical.
    kTXNVertical = 1
};

/// The TXN scroll bar state type.
typedef Boolean TXNScrollBarState;

/// Scroll bars values.
enum {
    /// Scroll bars: always active.
    kScrollBarsAlwaysActive = 1,
    /// Scroll bars: sync with focus.
    kScrollBarsSyncWithFocus = 0
};

/// TXN draw item values.
enum {
    /// TXN draw item: scrollbars bit.
    kTXNDrawItemScrollbarsBit = 0,
    /// TXN draw item: text bit.
    kTXNDrawItemTextBit = 1,
    /// TXN draw item: text and selection bit.
    kTXNDrawItemTextAndSelectionBit = 2
};

/// The TXN draw items type.
typedef OptionBits TXNDrawItems;

/// TXN draw item values.
enum {
    /// TXN draw item: scrollbars mask.
    kTXNDrawItemScrollbarsMask = 1 << kTXNDrawItemScrollbarsBit,
    /// TXN draw item: text mask.
    kTXNDrawItemTextMask = 1 << kTXNDrawItemTextBit,
    /// TXN draw item: text and selection mask.
    kTXNDrawItemTextAndSelectionMask = 1 << kTXNDrawItemTextAndSelectionBit,
    /// TXN draw item: all mask.
    kTXNDrawItemAllMask = -1
};

/// The TXN rect key type.
typedef UInt32 TXNRectKey;

/// TXN values.
enum {
    /// TXN: view rect key.
    kTXNViewRectKey = 0,
    /// TXN: destination rect key.
    kTXNDestinationRectKey = 1,
    /// TXN: text rect key.
    kTXNTextRectKey = 2,
    /// TXN: vertical scroll bar rect key.
    kTXNVerticalScrollBarRectKey = 3,
    /// TXN: horizontal scroll bar rect key.
    kTXNHorizontalScrollBarRectKey = 4
};

/// TXN text handler key.
#define kTXNTextHandlerKey CFSTR ("TextInput")

/// TXN window event handler key.
#define kTXNWindowEventHandlerKey CFSTR ("WindowEvent")

/// TXN window resize event handler key.
#define kTXNWindowResizeEventHandlerKey CFSTR ("WindowResize")

/// TXN command target key.
#define kTXNCommandTargetKey CFSTR ("CommandTarget")

/// TXN command update key.
#define kTXNCommandUpdateKey CFSTR ("CommandUpdate")

/// TXN action name mapper key.
#define kTXNActionNameMapperKey CFSTR ("ActionNameMapper")

/// TXN wheel mouse event handler key.
#define kTXNWheelMouseEventHandlerKey CFSTR ("WheelMouseEvent")

/// TXNTSM document access handler key.
#define kTXNTSMDocumentAccessHandlerKey CFSTR ("TSMDocumentAccess")

/// TXN font panel event handler key.
#define kTXNFontPanelEventHandlerKey CFSTR ("FontPanel")

/// The layout of a TXN carbon event info.
struct TXNCarbonEventInfo {
    /// Use carbon events.
    Boolean useCarbonEvents;
    /// Filler.
    UInt8 filler;
    /// Flags.
    UInt16 flags;
    /// F dictionary.
    CFDictionaryRef fDictionary;
};

/// The TXN carbon event info record.
typedef struct TXNCarbonEventInfo TXNCarbonEventInfo;

/// TXN document attribute title key.
extern const CFStringRef kTXNDocumentAttributeTitleKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute company name key.
extern const CFStringRef kTXNDocumentAttributeCompanyNameKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute subject key.
extern const CFStringRef kTXNDocumentAttributeSubjectKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute author key.
extern const CFStringRef kTXNDocumentAttributeAuthorKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute keywords key.
extern const CFStringRef kTXNDocumentAttributeKeywordsKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute comment key.
extern const CFStringRef kTXNDocumentAttributeCommentKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute editor key.
extern const CFStringRef kTXNDocumentAttributeEditorKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute creation time key.
extern const CFStringRef kTXNDocumentAttributeCreationTimeKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute modification time key.
extern const CFStringRef kTXNDocumentAttributeModificationTimeKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN document attribute copyright key.
extern const CFStringRef kTXNDocumentAttributeCopyrightKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN data option document type key.
extern const CFStringRef kTXNDataOptionDocumentTypeKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN data option character encoding key.
extern const CFStringRef kTXNDataOptionCharacterEncodingKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN plain text document type.
extern const CFStringRef kTXNPlainTextDocumentType AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXNMLTE document type.
extern const CFStringRef kTXNMLTEDocumentType AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXNRTF document type.
extern const CFStringRef kTXNRTFDocumentType AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// TXN quick time document type.
extern const CFStringRef kTXNQuickTimeDocumentType AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// The callback signature for TXN find.
typedef OSStatus (*TXNFindProcPtr)(const TXNMatchTextRecord *matchData, TXNDataType iDataType, TXNMatchOptions iMatchOptions, const void *iSearchTextPtr, TextEncoding encoding, TXNOffset absStartOffset, ByteCount searchTextLength, TXNOffset *oStartMatch, TXNOffset *oEndMatch, Boolean *ofound, URefCon refCon);

/// The callback signature for TXN action name mapper.
typedef CFStringRef (*TXNActionNameMapperProcPtr)(CFStringRef actionName, UInt32 commandID, void *inUserData);

/// The callback signature for TXN contextual menu setup.
typedef void (*TXNContextualMenuSetupProcPtr)(MenuRef iContextualMenu, TXNObject object, void *inUserData);

/// The callback signature for TXN scroll info.
typedef void (*TXNScrollInfoProcPtr)(SInt32 iValue, SInt32 iMaximumValue, TXNScrollBarOrientation iScrollBarOrientation, SRefCon iRefCon);

/// A universal procedure pointer to a TXN find callback.
typedef TXNFindProcPtr TXNFindUPP;

/// A universal procedure pointer to a TXN action name mapper callback.
typedef TXNActionNameMapperProcPtr TXNActionNameMapperUPP;

/// A universal procedure pointer to a TXN contextual menu setup callback.
typedef TXNContextualMenuSetupProcPtr TXNContextualMenuSetupUPP;

/// A universal procedure pointer to a TXN scroll info callback.
typedef TXNScrollInfoProcPtr TXNScrollInfoUPP;

/// Wraps a procedure as a TXN find UPP.
extern TXNFindUPP NewTXNFindUPP(TXNFindProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a TXN action name mapper UPP.
extern TXNActionNameMapperUPP NewTXNActionNameMapperUPP(TXNActionNameMapperProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Wraps a procedure as a TXN contextual menu setup UPP.
extern TXNContextualMenuSetupUPP NewTXNContextualMenuSetupUPP(TXNContextualMenuSetupProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Wraps a procedure as a TXN scroll info UPP.
extern TXNScrollInfoUPP NewTXNScrollInfoUPP(TXNScrollInfoProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a TXN find UPP.
extern void DisposeTXNFindUPP(TXNFindUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a TXN action name mapper UPP.
extern void DisposeTXNActionNameMapperUPP(TXNActionNameMapperUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Releases a TXN contextual menu setup UPP.
extern void DisposeTXNContextualMenuSetupUPP(TXNContextualMenuSetupUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Releases a TXN scroll info UPP.
extern void DisposeTXNScrollInfoUPP(TXNScrollInfoUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a TXN find UPP wraps.
extern OSStatus InvokeTXNFindUPP(const TXNMatchTextRecord *matchData, TXNDataType iDataType, TXNMatchOptions iMatchOptions, const void *iSearchTextPtr, TextEncoding encoding, TXNOffset absStartOffset, ByteCount searchTextLength, TXNOffset *oStartMatch, TXNOffset *oEndMatch, Boolean *ofound, URefCon refCon, TXNFindUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a TXN action name mapper UPP wraps.
extern CFStringRef InvokeTXNActionNameMapperUPP(CFStringRef actionName, UInt32 commandID, void *inUserData, TXNActionNameMapperUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Calls the procedure that a TXN contextual menu setup UPP wraps.
extern void InvokeTXNContextualMenuSetupUPP(MenuRef iContextualMenu, TXNObject object, void *inUserData, TXNContextualMenuSetupUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Calls the procedure that a TXN scroll info UPP wraps.
extern void InvokeTXNScrollInfoUPP(SInt32 iValue, SInt32 iMaximumValue, TXNScrollBarOrientation iScrollBarOrientation, SRefCon iRefCon, TXNScrollInfoUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Inline and macro forms of the TXN find UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TXNFindUPP NewTXNFindUPP(TXNFindProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTXNFindUPP(TXNFindUPP) { }
    inline OSStatus InvokeTXNFindUPP(const TXNMatchTextRecord *matchData, TXNDataType iDataType, TXNMatchOptions iMatchOptions, const void *iSearchTextPtr, TextEncoding encoding, TXNOffset absStartOffset, ByteCount searchTextLength, TXNOffset *oStartMatch, TXNOffset *oEndMatch, Boolean *ofound, URefCon refCon, TXNFindUPP userUPP) { return (*userUPP)(matchData, iDataType, iMatchOptions, iSearchTextPtr, encoding, absStartOffset, searchTextLength, oStartMatch, oEndMatch, ofound, refCon); }
#else
    #define NewTXNFindUPP(userRoutine) ((TXNFindUPP)userRoutine)
    #define DisposeTXNFindUPP(userUPP)
    #define InvokeTXNFindUPP(matchData, iDataType, iMatchOptions, iSearchTextPtr, encoding, absStartOffset, searchTextLength, oStartMatch, oEndMatch, ofound, refCon, userUPP) (*userUPP)(matchData, iDataType, iMatchOptions, iSearchTextPtr, encoding, absStartOffset, searchTextLength, oStartMatch, oEndMatch, ofound, refCon)
#endif

/// Inline and macro forms of the TXN action name mapper UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TXNActionNameMapperUPP NewTXNActionNameMapperUPP(TXNActionNameMapperProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTXNActionNameMapperUPP(TXNActionNameMapperUPP) { }
    inline CFStringRef InvokeTXNActionNameMapperUPP(CFStringRef actionName, UInt32 commandID, void *inUserData, TXNActionNameMapperUPP userUPP) { return (*userUPP)(actionName, commandID, inUserData); }
#else
    #define NewTXNActionNameMapperUPP(userRoutine) ((TXNActionNameMapperUPP)userRoutine)
    #define DisposeTXNActionNameMapperUPP(userUPP)
    #define InvokeTXNActionNameMapperUPP(actionName, commandID, inUserData, userUPP) (*userUPP)(actionName, commandID, inUserData)
#endif

/// Inline and macro forms of the TXN contextual menu setup UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TXNContextualMenuSetupUPP NewTXNContextualMenuSetupUPP(TXNContextualMenuSetupProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTXNContextualMenuSetupUPP(TXNContextualMenuSetupUPP) { }
    inline void InvokeTXNContextualMenuSetupUPP(MenuRef iContextualMenu, TXNObject object, void *inUserData, TXNContextualMenuSetupUPP userUPP) { (*userUPP)(iContextualMenu, object, inUserData); }
#else
    #define NewTXNContextualMenuSetupUPP(userRoutine) ((TXNContextualMenuSetupUPP)userRoutine)
    #define DisposeTXNContextualMenuSetupUPP(userUPP)
    #define InvokeTXNContextualMenuSetupUPP(iContextualMenu, object, inUserData, userUPP) (*userUPP)(iContextualMenu, object, inUserData)
#endif

/// Inline and macro forms of the TXN scroll info UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TXNScrollInfoUPP NewTXNScrollInfoUPP(TXNScrollInfoProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTXNScrollInfoUPP(TXNScrollInfoUPP) { }
    inline void InvokeTXNScrollInfoUPP(SInt32 iValue, SInt32 iMaximumValue, TXNScrollBarOrientation iScrollBarOrientation, SRefCon iRefCon, TXNScrollInfoUPP userUPP) { (*userUPP)(iValue, iMaximumValue, iScrollBarOrientation, iRefCon); }
#else
    #define NewTXNScrollInfoUPP(userRoutine) ((TXNScrollInfoUPP)userRoutine)
    #define DisposeTXNScrollInfoUPP(userUPP)
    #define InvokeTXNScrollInfoUPP(iValue, iMaximumValue, iScrollBarOrientation, iRefCon, userUPP) (*userUPP)(iValue, iMaximumValue, iScrollBarOrientation, iRefCon)
#endif

/// The TXN command event support options type.
typedef OptionBits TXNCommandEventSupportOptions;

/// TXN support values.
enum {
    /// TXN support: edit command processing.
    kTXNSupportEditCommandProcessing = 1 << 0,
    /// TXN support: edit command updating.
    kTXNSupportEditCommandUpdating = 1 << 1,
    /// TXN support: spell check command processing.
    kTXNSupportSpellCheckCommandProcessing = 1 << 2,
    /// TXN support: spell check command updating.
    kTXNSupportSpellCheckCommandUpdating = 1 << 3,
    /// TXN support: font command processing.
    kTXNSupportFontCommandProcessing = 1 << 4,
    /// TXN support: font command updating.
    kTXNSupportFontCommandUpdating = 1 << 5
};

/// The TXTN tag type.
typedef FourCharCode TXTNTag;

/// The TXN errors type.
typedef OSStatus TXNErrors;

/// The TXN object refcon type.
typedef void *TXNObjectRefcon;

/// The layout of a TXN long rect.
struct TXNLongRect {
    /// Top.
    SInt32 top;
    /// Left.
    SInt32 left;
    /// Bottom.
    SInt32 bottom;
    /// Right.
    SInt32 right;
};

/// The TXN long rect record.
typedef struct TXNLongRect TXNLongRect;

/// The TXN frame type type.
typedef UInt32 TXNFrameType;

/// TXN values.
enum {
    /// TXN: text edit style frame type.
    kTXNTextEditStyleFrameType = 1,
    /// TXN: page frame type.
    kTXNPageFrameType = 2,
    /// TXN: multiple frame type.
    kTXNMultipleFrameType = 3
};

/// TXNQD font values.
enum {
    /// TXNQD font: name attribute.
    kTXNQDFontNameAttribute = 'fntn',
    /// TXNQD font: family ID attribute.
    kTXNQDFontFamilyIDAttribute = 'font',
    /// TXNQD font: size attribute.
    kTXNQDFontSizeAttribute = 'size',
    /// TXNQD font: style attribute.
    kTXNQDFontStyleAttribute = 'face',
    /// TXNQD font: color attribute.
    kTXNQDFontColorAttribute = 'klor'
};

/// Constants.
enum {
    /// TXNQD font name attribute size.
    kTXNQDFontNameAttributeSize = 256,
    /// TXNQD font family ID attribute size.
    kTXNQDFontFamilyIDAttributeSize = 2,
    /// TXN font size attribute size.
    kTXNFontSizeAttributeSize = 4,
    /// TXNQD font size attribute size.
    kTXNQDFontSizeAttributeSize = 2,
    /// TXNQD font style attribute size.
    kTXNQDFontStyleAttributeSize = 1,
    /// TXNQD font color attribute size.
    kTXNQDFontColorAttributeSize = 6
};

/// Constants.
enum {
    /// TXN use q dfor imaging bit.
    kTXNUseQDforImagingBit = 16
};

/// Constants.
enum {
    /// TXN use q dfor imaging mask.
    kTXNUseQDforImagingMask = 1 << kTXNUseQDforImagingBit
};

/// Constants.
enum {
    /// TXN image with QD bit.
    kTXNImageWithQDBit = 8
};

/// Constants.
enum {
    /// TXN image with QD mask.
    kTXNImageWithQDMask = 1 << kTXNImageWithQDBit
};

/// Constants.
enum {
    /// TXN draw caret when inactive tag.
    kTXNDrawCaretWhenInactiveTag = 'dcrt'
};

/// TXN values.
enum {
    /// TXN: dont draw caret when inactive.
    kTXNDontDrawCaretWhenInactive = 0,
    /// TXN: draw caret when inactive.
    kTXNDrawCaretWhenInactive = 1
};

/// Constants.
enum {
    /// TXN dont draw caret when inactive bit.
    kTXNDontDrawCaretWhenInactiveBit = 12
};

/// Constants.
enum {
    /// TXN dont draw caret when inactive mask.
    kTXNDontDrawCaretWhenInactiveMask = 1 << kTXNDontDrawCaretWhenInactiveBit
};

/// Constants.
enum {
    /// TXN no TSM ever bit.
    kTXNNoTSMEverBit = 4
};

/// Constants.
enum {
    /// TXN no TSM ever mask.
    kTXNNoTSMEverMask = 1 << kTXNNoTSMEverBit
};

/// TXN values.
enum {
    /// TXN: no apple event handlers bit.
    kTXNNoAppleEventHandlersBit = 0,
    /// TXN: restart apple event handlers bit.
    kTXNRestartAppleEventHandlersBit = 1
};

/// TXN values.
enum {
    /// TXN: no apple event handlers mask.
    kTXNNoAppleEventHandlersMask = 1 << kTXNNoAppleEventHandlersBit,
    /// TXN: restart apple event handlers mask.
    kTXNRestartAppleEventHandlersMask = 1 << kTXNRestartAppleEventHandlersBit
};

/// The TXN action key type.
typedef UInt32 TXNActionKey;

/// TXN values.
enum {
    /// TXN: typing action.
    kTXNTypingAction = 0,
    /// TXN: cut action.
    kTXNCutAction = 1,
    /// TXN: paste action.
    kTXNPasteAction = 2,
    /// TXN: clear action.
    kTXNClearAction = 3,
    /// TXN: change font action.
    kTXNChangeFontAction = 4,
    /// TXN: change font color action.
    kTXNChangeFontColorAction = 5,
    /// TXN: change font size action.
    kTXNChangeFontSizeAction = 6,
    /// TXN: change style action.
    kTXNChangeStyleAction = 7,
    /// TXN: align left action.
    kTXNAlignLeftAction = 8,
    /// TXN: align center action.
    kTXNAlignCenterAction = 9,
    /// TXN: align right action.
    kTXNAlignRightAction = 10,
    /// TXN: drop action.
    kTXNDropAction = 11,
    /// TXN: move action.
    kTXNMoveAction = 12,
    /// TXN: font feature action.
    kTXNFontFeatureAction = 13,
    /// TXN: font variation action.
    kTXNFontVariationAction = 14,
    /// TXN: undo last action.
    kTXNUndoLastAction = 1024
};

/// TXN action key mapper key.
#define kTXNActionKeyMapperKey CFSTR ("ActionKeyMapper")

/// The callback signature for TXN action key mapper.
typedef CFStringRef (*TXNActionKeyMapperProcPtr)(TXNActionKey actionKey, UInt32 commandID);

/// A universal procedure pointer to a TXN action key mapper callback.
typedef TXNActionKeyMapperProcPtr TXNActionKeyMapperUPP;

/// Wraps a procedure as a TXN action key mapper UPP.
extern TXNActionKeyMapperUPP NewTXNActionKeyMapperUPP(TXNActionKeyMapperProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TXN action key mapper UPP.
extern void DisposeTXNActionKeyMapperUPP(TXNActionKeyMapperUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TXN action key mapper UPP wraps.
extern CFStringRef InvokeTXNActionKeyMapperUPP(TXNActionKey actionKey, UInt32 commandID, TXNActionKeyMapperUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Inline and macro forms of the TXN action key mapper UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TXNActionKeyMapperUPP NewTXNActionKeyMapperUPP(TXNActionKeyMapperProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTXNActionKeyMapperUPP(TXNActionKeyMapperUPP) { }
    inline CFStringRef InvokeTXNActionKeyMapperUPP(TXNActionKey actionKey, UInt32 commandID, TXNActionKeyMapperUPP userUPP) { return (*userUPP)(actionKey, commandID); }
#else
    #define NewTXNActionKeyMapperUPP(userRoutine) ((TXNActionKeyMapperUPP)userRoutine)
    #define DisposeTXNActionKeyMapperUPP(userUPP)
    #define InvokeTXNActionKeyMapperUPP(actionKey, commandID, userUPP) (*userUPP)(actionKey, commandID)
#endif

/// TXN values.
enum {
    /// TXN: text input count bit.
    kTXNTextInputCountBit = 0,
    /// TXN: run count bit.
    kTXNRunCountBit = 1
};

/// The TXN count options type.
typedef OptionBits TXNCountOptions;

/// TXN values.
enum {
    /// TXN: text input count mask.
    kTXNTextInputCountMask = 1 << kTXNTextInputCountBit,
    /// TXN: run count mask.
    kTXNRunCountMask = 1 << kTXNRunCountBit,
    /// TXN: all count mask.
    kTXNAllCountMask = kTXNTextInputCountMask | kTXNRunCountMask
};

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __MACTEXTEDITOR__ */
