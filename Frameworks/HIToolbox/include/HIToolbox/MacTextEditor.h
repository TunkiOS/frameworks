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

#if !__LP64__

// The Multilingual Text Engine.

/// TXNInitTextension option bits.
enum {
    /// Wants movies.
    kTXNWantMoviesBit = 0,
    /// Wants sounds.
    kTXNWantSoundBit = 1,
    /// Wants graphics.
    kTXNWantGraphicsBit = 2,
    /// Always uses QuickDraw text.
    kTXNAlwaysUseQuickDrawTextBit = 3,
    /// Uses temporary memory.
    kTXNUseTemporaryMemoryBit = 4
};

/// Options for TXNInitTextension.
typedef OptionBits TXNInitOptions;

/// TXNInitTextension option masks.
enum {
    /// Wants movies.
    kTXNWantMoviesMask = 1 << kTXNWantMoviesBit,
    /// Wants sounds.
    kTXNWantSoundMask = 1 << kTXNWantSoundBit,
    /// Wants graphics.
    kTXNWantGraphicsMask = 1 << kTXNWantGraphicsBit,
    /// Always uses QuickDraw text.
    kTXNAlwaysUseQuickDrawTextMask = 1 << kTXNAlwaysUseQuickDrawTextBit,
    /// Uses temporary memory.
    kTXNUseTemporaryMemoryMask = 1 << kTXNUseTemporaryMemoryBit
};

/// The default font size, 12 points as Fixed.
enum {
    /// The default font size.
    kTXNDefaultFontSize = 0x000C0000
};

/// The default font style.
enum {
    /// Plain.
    kTXNDefaultFontStyle = 0
};

/// A default font for an encoding.
struct TXNMacOSPreferredFontDescription {
    /// The font family.
    UInt32 fontID;
    /// The size, as Fixed.
    Fixed pointSize;
    /// The encoding the font is for.
    TextEncoding encoding;
    /// The style.
    Style fontStyle;
};

/// A default font for an encoding.
typedef struct TXNMacOSPreferredFontDescription TXNMacOSPreferredFontDescription;

/// The first default font, if any, is the one new objects text starts in.
extern OSStatus TXNInitTextension(const TXNMacOSPreferredFontDescription iDefaultFonts[], ItemCount iCountDefaultFonts, TXNInitOptions iUsageFlags);

/// Nothing to put away.
extern void TXNTerminateTextension(void);

/// An empty document with a frame, or one sized to the window its attached to later.
extern OSStatus TXNCreateObject(const HIRect *iFrameRect, TXNFrameOptions iFrameOptions, TXNObject *oTXNObject);

/// A document in a window, in a frame or the window's port, empty or with a text file's text and styles.
extern OSStatus TXNNewObject(const FSSpec *iFileSpec, WindowRef iWindow, const Rect *iFrame, TXNFrameOptions iFrameOptions, TXNFrameType iFrameType, TXNFileType iFileType, TXNPermanentTextEncodingType iPermanentEncoding, TXNObject *oTXNObject, TXNFrameID *oTXNFrameID, TXNObjectRefcon iRefCon);

/// The object, which mustnt be used again.
extern void TXNDeleteObject(TXNObject iTXNObject);

/// The object shows in a window; one made without a frame takes the windows port.
extern OSStatus TXNAttachObjectToWindowRef(TXNObject iTXNObject, WindowRef iWindowRef);

/// A window, or any port, the object draws in.
extern OSStatus TXNAttachObjectToWindow(TXNObject iTXNObject, GWorldPtr iWindow, Boolean iIsActualWindow);

/// The window an object is attached to.
extern WindowRef TXNGetWindowRef(TXNObject iTXNObject);

/// Whether an object is attached to a window.
extern Boolean TXNIsObjectAttachedToWindow(TXNObject iTXNObject);

/// Whether an object is attached to a given window.
extern OSStatus TXNIsObjectAttachedToSpecificWindow(TXNObject iTXNObject, WindowRef iWindow, Boolean *oAttached);

/// The key typed, unless Command is down.
extern void TXNKeyDown(TXNObject iTXNObject, const EventRecord *iEvent);

/// Selects as the mouse moves while the button is down, by words after a double click; Shift extends the selection.
extern void TXNClick(TXNObject iTXNObject, const EventRecord *iEvent);

/// The cursor is the programs to set.
extern void TXNAdjustCursor(TXNObject iTXNObject, RgnHandle ioCursorRgn);

/// The whole text.
extern void TXNSelectAll(TXNObject iTXNObject);

/// The selection or caret is shown only while focused.
extern void TXNFocus(TXNObject iTXNObject, Boolean iBecomingFocused);

/// There are no scroll bars to show active.
extern OSStatus TXNActivate(TXNObject iTXNObject, TXNFrameID iTXNFrameID, TXNScrollBarState iActiveState);

/// There are no scroll bars to show active.
extern OSStatus TXNSetScrollbarState(TXNObject iTXNObject, TXNScrollBarState iActiveState);

/// The windows update, with the object drawn in it.
extern void TXNUpdate(TXNObject iTXNObject);

/// The object drawn in a port, or its own.
extern void TXNDraw(TXNObject iTXNObject, GWorldPtr iDrawPort);

/// The text, with the selection if asked, in the part of the view a rectangle covers.
extern OSStatus TXNDrawObject(TXNObject iTXNObject, const HIRect *iClipRect, TXNDrawItems iDrawItems);

/// The object drawn now.
extern void TXNForceUpdate(TXNObject iTXNObject);

/// The caret time while a caret blinks, else forever.
extern UInt32 TXNGetSleepTicks(TXNObject iTXNObject);

/// A focused insertion point blinks, no faster than the caret time.
extern void TXNIdle(TXNObject iTXNObject);

/// Whether the last step can be undone, and what it was.
extern Boolean TXNCanUndo(TXNObject iTXNObject, TXNActionKey *oTXNActionKey);

/// Whether the last undone step can be done again.
extern Boolean TXNCanRedo(TXNObject iTXNObject, TXNActionKey *oTXNActionKey);

/// Undoes the last step.
extern void TXNUndo(TXNObject iTXNObject);

/// Does the last undone step again.
extern void TXNRedo(TXNObject iTXNObject);

/// Forgets the undo history.
extern OSStatus TXNClearUndo(TXNObject iTXNObject);

/// The steps until TXNEndActionGroup undo as one; groups dont nest.
extern OSStatus TXNBeginActionGroup(TXNObject iTXNObject, CFStringRef iActionGroupName);

/// Ends the open action group.
extern OSStatus TXNEndActionGroup(TXNObject iTXNObject);

/// Edits since the document was made.
extern ItemCount TXNGetChangeCount(TXNObject iTXNObject);

/// Text changes, style changes, or both.
extern OSStatus TXNGetActionChangeCount(TXNObject iTXNObject, TXNCountOptions iOptions, ItemCount *oCount);

/// Clears text or style change counts.
extern OSStatus TXNClearActionChangeCount(TXNObject iTXNObject, TXNCountOptions iOptions);

/// Copies the selection to the clipboard.
extern OSStatus TXNCopy(TXNObject iTXNObject);

/// Cuts the selection to the clipboard.
extern OSStatus TXNCut(TXNObject iTXNObject);

/// The clipboards utxt, or else its TEXT, in place of the selection.
extern OSStatus TXNPaste(TXNObject iTXNObject);

/// Removes the selection.
extern OSStatus TXNClear(TXNObject iTXNObject);

/// Whether the clipboard has text.
extern Boolean TXNIsScrapPastable(void);

/// Cutting and copying use the clipboard itself.
extern OSStatus TXNConvertToPublicScrap(void);

/// Pasting uses the clipboard itself.
extern OSStatus TXNConvertFromPublicScrap(void);

/// The selection by offsets.
extern void TXNGetSelection(TXNObject iTXNObject, TXNOffset *oStartOffset, TXNOffset *oEndOffset);

/// A new selection, drawn.
extern OSStatus TXNSetSelection(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset);

/// Whether the selection is an insertion point.
extern Boolean TXNIsSelectionEmpty(TXNObject iTXNObject);

/// The selections start, or end, scrolled into view.
extern void TXNShowSelection(TXNObject iTXNObject, Boolean iShowEnd);

/// An offset scrolled into view.
extern void TXNShowOffset(TXNObject iTXNObject, TXNOffset inOffset);

/// The texts size in UTF-16.
extern ByteCount TXNDataSize(TXNObject iTXNObject);

/// A range of the text in a new handle, in UTF-16.
extern OSStatus TXNGetData(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, Handle *oDataHandle);

/// A range of the text in a new handle, as utxt or TEXT.
extern OSStatus TXNGetDataEncoded(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, Handle *oDataHandle, TXNDataType iEncoding);

/// TEXT or utxt in place of a range; not a step to undo.
extern OSStatus TXNSetData(TXNObject iTXNObject, TXNDataType iDataType, const void *iDataPtr, ByteCount iDataSize, TXNOffset iStartOffset, TXNOffset iEndOffset);

/// A character drawn in place of each of the texts.
extern OSStatus TXNEchoMode(TXNObject iTXNObject, UniChar iEchoCharacter, TextEncoding iEncoding, Boolean iOn);

/// The first match in a range, by the objects own matching; a find procedure isnt called.
extern OSStatus TXNFind(TXNObject iTXNObject, const TXNMatchTextRecord *iMatchTextDataPtr, TXNDataType iDataType, TXNMatchOptions iMatchOptions, TXNOffset iStartSearchOffset, TXNOffset iEndSearchOffset, TXNFindUPP iFindProc, SRefCon iRefCon, TXNOffset *oStartMatchOffset, TXNOffset *oEndMatchOffset);

/// Font, size, face and color for a range or the selection; for an insertion point, whats typed next.
extern OSStatus TXNSetTypeAttributes(TXNObject iTXNObject, ItemCount iAttrCount, const TXNTypeAttributes iAttributes[], TXNOffset iStartOffset, TXNOffset iEndOffset);

/// Which of the attributes asked about are the same all through the selection, with their values.
extern OSStatus TXNGetContinuousTypeAttributes(TXNObject iTXNObject, TXNContinuousFlags *oContinuousFlags, ItemCount iCount, TXNTypeAttributes ioTypeAttributes[]);

/// How many style runs a range covers.
extern OSStatus TXNCountRunsInRange(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, ItemCount *oRunCount);

/// One of a ranges runs: where it starts and ends in the text, that its text, and its attributes.
extern OSStatus TXNGetIndexedRunInfoFromRange(TXNObject iTXNObject, ItemCount iIndex, TXNOffset iStartOffset, TXNOffset iEndOffset, TXNOffset *oRunStartOffset, TXNOffset *oRunEndOffset, TXNDataType *oRunDataType, ItemCount iTypeAttributeCount, TXNTypeAttributes *ioTypeAttributes);

/// The color the view is erased with.
extern OSStatus TXNSetBackground(TXNObject iTXNObject, const TXNBackground *iBackgroundInfo);

/// Settings by tag, after putting all back to their defaults if asked; tabs and margins arent kept yet.
extern OSStatus TXNSetTXNObjectControls(TXNObject iTXNObject, Boolean iClearAll, ItemCount iControlCount, const TXNControlTag iControlTags[], const TXNControlData iControlData[]);

/// Settings by tag.
extern OSStatus TXNGetTXNObjectControls(TXNObject iTXNObject, ItemCount iControlCount, const TXNControlTag iControlTags[], TXNControlData oControlData[]);

/// How many lines the text has.
extern OSStatus TXNGetLineCount(TXNObject iTXNObject, ItemCount *oLineTotal);

/// A lines width and height, as Fixed.
extern OSStatus TXNGetLineMetrics(TXNObject iTXNObject, unsigned long iLineNumber, Fixed *oLineWidth, Fixed *oLineHeight);

/// The objects view rectangle.
extern void TXNGetViewRect(TXNObject iTXNObject, Rect *oViewRect);

/// Sets the objects view rectangle.
extern void TXNSetViewRect(TXNObject iTXNObject, const Rect *iViewRect);

/// A new view, destination, or both.
extern void TXNSetRectBounds(TXNObject iTXNObject, const Rect *iViewRect, const TXNLongRect *iDestinationRect, Boolean iUpdate);

/// Sets the view, the destination, or both.
extern void TXNSetHIRectBounds(TXNObject iTXNObject, const HIRect *iViewRect, const HIRect *iDestinationRect, Boolean iUpdate);

/// The view, the destination, and the rectangle the text fills.
extern OSStatus TXNGetRectBounds(TXNObject iTXNObject, Rect *oViewRect, TXNLongRect *oDestinationRect, TXNLongRect *oTextRect);

/// The view, destination or text rectangle; there are no scroll bars.
extern OSStatus TXNGetHIRect(TXNObject iTXNObject, TXNRectKey iTXNRectKey, HIRect *oRectangle);

/// The view a new size from its top left; a wrapping destination takes the new width.
extern void TXNResizeFrame(TXNObject iTXNObject, UInt32 iWidth, UInt32 iHeight, TXNFrameID iTXNFrameID);

/// The view and destination both a new rectangle.
extern void TXNSetFrameBounds(TXNObject iTXNObject, SInt32 iTop, SInt32 iLeft, SInt32 iBottom, SInt32 iRight, TXNFrameID iTXNFrameID);

/// The lines broken again.
extern void TXNRecalcTextLayout(TXNObject iTXNObject);

/// The text moved by pixels, lines or views (down and right for positive values), no further than its ends; the distance moved, in the same units.
extern OSStatus TXNScroll(TXNObject iTXNObject, TXNScrollUnit iVerticalScrollUnit, TXNScrollUnit iHorizontalScrollUnit, long *ioVerticalDelta, long *ioHorizontalDelta);

/// A procedure told where the text is after it scrolls.
extern void TXNRegisterScrollInfoProc(TXNObject iTXNObject, TXNScrollInfoUPP iTXNScrollInfoUPP, SRefCon iRefCon);

/// The offset nearest a point in the port.
extern OSStatus TXNPointToOffset(TXNObject iTXNObject, Point iPoint, TXNOffset *oOffset);

/// Where an offset is drawn, at the top of its line.
extern OSStatus TXNOffsetToPoint(TXNObject iTXNObject, TXNOffset iOffset, Point *oPoint);

/// The offset nearest a point.
extern OSStatus TXNHIPointToOffset(TXNObject iTXNObject, const HIPoint *iHIPoint, TXNOffset *oOffset);

/// Where an offset is drawn.
extern OSStatus TXNOffsetToHIPoint(TXNObject iTXNObject, TXNOffset iOffset, HIPoint *oHIPoint);

/// Keeps the command events the object handles.
extern OSStatus TXNSetCommandEventSupport(TXNObject iTXNObject, TXNCommandEventSupportOptions iOptions);

/// The command events the object handles.
extern OSStatus TXNGetCommandEventSupport(TXNObject iTXNObject, TXNCommandEventSupportOptions *oOptions);

/// Kept; theres no spelling checker.
extern OSStatus TXNSetSpellCheckAsYouType(TXNObject iTXNObject, Boolean iActivate);

/// Whether spelling is checked as the user types.
extern Boolean TXNGetSpellCheckAsYouType(TXNObject iTXNObject);

/// Keeps the objects event target.
extern OSStatus TXNSetEventTarget(TXNObject iTXNObject, HIObjectRef iEventTarget);

/// The objects event target.
extern OSStatus TXNGetEventTarget(TXNObject iTXNObject, HIObjectRef *oEventTarget);

/// The objects default fonts by encoding, kept.
extern OSStatus TXNSetFontDefaults(TXNObject iTXNObject, ItemCount iCount, const TXNMacOSPreferredFontDescription iFontDefaults[]);

/// How many default fonts there are, or as many of them as theres room for.
extern OSStatus TXNGetFontDefaults(TXNObject iTXNObject, ItemCount *ioCount, TXNMacOSPreferredFontDescription oFontDefaults[]);

/// Whether the last step can be undone, and its action group's name, which the caller releases; NULL for a step in no group.
extern Boolean TXNCanUndoAction(TXNObject iTXNObject, CFStringRef *oActionName);

/// Whether the last undone step can be done again, and its action group's name, which the caller releases; NULL for a step in no group.
extern Boolean TXNCanRedoAction(TXNObject iTXNObject, CFStringRef *oActionName);

/// How many times an action group of this name was done.
extern OSStatus TXNGetCountForActionType(TXNObject iTXNObject, CFStringRef iActionTypeName, ItemCount *oCount);

/// Starts counting an action group's name from none again.
extern OSStatus TXNClearCountForActionType(TXNObject iTXNObject, CFStringRef iActionTypeName);

/// Sets who names actions for the Undo and Redo menu items.
extern OSStatus TXNSetActionNameMapper(TXNObject iTXNObject, TXNActionNameMapperUPP iStringForKeyProc, const void *iUserData);

/// Sets who adds the program's items to the object's contextual menu.
extern OSStatus TXNSetContextualMenuSetup(TXNObject iTXNObject, TXNContextualMenuSetupUPP iMenuSetupProc, const void *iUserData);

/// The whole text in a data type, which the caller releases.
extern OSStatus TXNFlattenObjectToCFDataRef(TXNObject iTXNObject, TXNDataType iTXNDataType, CFDataRef *oDataRef);

/// Puts a file's text in place of a range.
extern OSStatus TXNSetDataFromCFURLRef(TXNObject iTXNObject, CFURLRef iURL, TXNOffset iStartOffset, TXNOffset iEndOffset);

/// Puts a file's text in place of a range, and gives the document attributes the file has, or NULL.
extern OSStatus TXNReadFromCFURL(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFDictionaryRef iDataOptions, CFURLRef iFileURL, CFDictionaryRef *oDocumentAttributes);

/// Puts plain text from an open file's mark on in place of a range; kTXNEndOffset as the length is all of it.
extern OSStatus TXNSetDataFromFile(TXNObject iTXNObject, SInt16 iFileRefNum, OSType iFileType, ByteCount iFileLength, TXNOffset iStartOffset, TXNOffset iEndOffset);

/// Writes the whole text at an open file's mark, with a plain text file's styles in its resources unless iResourceReference is -1. The file is the one TXNRevert reads from then on.
extern OSStatus TXNSave(TXNObject iTXNObject, TXNFileType iType, OSType iResType, TXNPermanentTextEncodingType iPermanentEncoding, const FSSpec *iFileSpecification, SInt16 iDataReference, SInt16 iResourceReference);

/// Reads the text again from the file it came from or was saved in, or removes it if there is none.
extern OSStatus TXNRevert(TXNObject iTXNObject);

/// Follows a drag of the window's grow box and gives the window and the object the new size.
extern void TXNGrowWindow(TXNObject iTXNObject, const EventRecord *iEvent);

/// Zooms the window, and the object with it, by the part FindWindow gave.
extern void TXNZoomWindow(TXNObject iTXNObject, SInt16 iPart);

/// Handles a drag over the object; an error means its data can't be dropped here.
extern OSErr TXNDragTracker(TXNObject iTXNObject, TXNFrameID iTXNFrameID, DragTrackingMessage iMessage, WindowRef iWindow, DragReference iDragReference, Boolean iDifferentObjectSameWindow);

/// Puts dropped text where the mouse is.
extern OSErr TXNDragReceiver(TXNObject iTXNObject, TXNFrameID iTXNFrameID, WindowRef iWindow, DragReference iDragReference, Boolean iDifferentObjectSameWindow);

/// How TXNDrawUnicodeTextBox and TXNDrawCFStringTextBox draw: each option by its bit.
enum {
    /// Lines are placed by the flushness fraction.
    kTXNSetFlushnessBit = 0,
    /// Lines are stretched by the justification fraction.
    kTXNSetJustificationBit = 1,
    /// Characters the font lacks come from other fonts.
    kTXNUseFontFallBackBit = 2,
    /// The text is turned by the rotation, in degrees.
    kTXNRotateTextBit = 3,
    /// Lines run from top to bottom.
    kTXNUseVerticalTextBit = 4,
    /// The rectangle is left as it was given.
    kTXNDontUpdateBoxRectBit = 5,
    /// The text is only measured.
    kTXNDontDrawTextBit = 6,
    /// The options field is the CGContext to draw in.
    kTXNUseCGContextRefBit = 7,
    /// Lines aren't broken to fit.
    kTXNDontWrapTextBit = 9
};

/// The text box options, as a mask.
typedef OptionBits TXNTextBoxOptions;

/// The text box options' masks.
enum {
    /// The mask of kTXNSetFlushnessBit.
    kTXNSetFlushnessMask = 1 << kTXNSetFlushnessBit,
    /// The mask of kTXNSetJustificationBit.
    kTXNSetJustificationMask = 1 << kTXNSetJustificationBit,
    /// The mask of kTXNUseFontFallBackBit.
    kTXNUseFontFallBackMask = 1 << kTXNUseFontFallBackBit,
    /// The mask of kTXNRotateTextBit.
    kTXNRotateTextMask = 1 << kTXNRotateTextBit,
    /// The mask of kTXNUseVerticalTextBit.
    kTXNUseVerticalTextMask = 1 << kTXNUseVerticalTextBit,
    /// The mask of kTXNDontUpdateBoxRectBit.
    kTXNDontUpdateBoxRectMask = 1 << kTXNDontUpdateBoxRectBit,
    /// The mask of kTXNDontDrawTextBit.
    kTXNDontDrawTextMask = 1 << kTXNDontDrawTextBit,
    /// The mask of kTXNUseCGContextRefBit.
    kTXNUseCGContextRefMask = 1 << kTXNUseCGContextRefBit,
    /// The mask of kTXNDontWrapTextBit.
    kTXNDontWrapTextMask = 1 << kTXNDontWrapTextBit
};

/// How a text box is drawn; a field counts only if its option is set.
struct TXNTextBoxOptionsData {
    /// Which options are set.
    TXNTextBoxOptions optionTags;
    /// Where lines go: 0 for their start, fract1 for their end.
    Fract flushness;
    /// How much lines are stretched, up to fract1.
    Fract justification;
    /// How far the text is turned, in degrees.
    Fixed rotation;
    /// The CGContext to draw in.
    void *options;
};
typedef struct TXNTextBoxOptionsData TXNTextBoxOptionsData;

/// Draws UTF-16 text once in a rectangle, which becomes the smallest around the text. The style and options may be NULL.
extern OSStatus TXNDrawUnicodeTextBox(const UniChar iText[], UniCharCount iLen, Rect *ioBox, ATSUStyle iStyle, const TXNTextBoxOptionsData *iOptions);

/// Draws a string once in a rectangle, which becomes the smallest around the text. The style and options may be NULL.
extern OSStatus TXNDrawCFStringTextBox(CFStringRef iText, Rect *ioBox, ATSUStyle iStyle, const TXNTextBoxOptionsData *iOptions);

/// A font menu that text objects work with.
typedef struct OpaqueTXNFontMenuObject *TXNFontMenuObject;

/// Puts the fonts in an empty menu and makes an object for it. Submenus' IDs start at the one given.
extern OSStatus TXNNewFontMenuObject(MenuRef iFontMenuHandle, SInt16 iMenuID, SInt16 iStartHierMenuID, TXNFontMenuObject *oTXNFontMenuObject);

/// Gets a font menu object's menu.
extern OSStatus TXNGetFontMenuHandle(TXNFontMenuObject iTXNFontMenuObject, MenuRef *oFontMenuHandle);

/// Frees a font menu object and its menu.
extern OSStatus TXNDisposeFontMenuObject(TXNFontMenuObject iTXNFontMenuObject);

/// Gives a focused text object's selection the font chosen in a font menu.
extern OSStatus TXNDoFontMenuSelection(TXNObject iTXNObject, TXNFontMenuObject iTXNFontMenuObject, SInt16 iMenuID, SInt16 iMenuItem);

/// Checks the font of the selection in a font menu about to open. With no text object, the menu is dimmed.
extern OSStatus TXNPrepareFontMenu(TXNObject iTXNObject, TXNFontMenuObject iTXNFontMenuObject);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __MACTEXTEDITOR__ */
