/// The Control Manager: creating, finding, drawing and tracking controls.
#ifndef __CONTROLS__
#define __CONTROLS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/HIObject.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/TextEdit.h>
#include <HIToolbox/Drag.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Control values.
enum {
    /// Control: def proc type.
    kControlDefProcType = 'CDEF',
    /// Control: template resource type.
    kControlTemplateResourceType = 'CNTL',
    /// Control: color table resource type.
    kControlColorTableResourceType = 'cctb',
    /// Control: def proc resource type.
    kControlDefProcResourceType = 'CDEF'
};

/// The layout of a control template.
struct ControlTemplate {
    /// Control rect.
    Rect controlRect;
    /// Control value.
    SInt16 controlValue;
    /// Control visible.
    Boolean controlVisible;
    /// Fill.
    UInt8 fill;
    /// Control maximum.
    SInt16 controlMaximum;
    /// Control minimum.
    SInt16 controlMinimum;
    /// Control def proc ID.
    SInt16 controlDefProcID;
    /// Control reference.
    SInt32 controlReference;
    /// Control title.
    Str255 controlTitle;
};

/// The control template record.
typedef struct ControlTemplate ControlTemplate;

/// A pointer to a control template.
typedef ControlTemplate *ControlTemplatePtr;

/// The control template handle type.
typedef ControlTemplatePtr *ControlTemplateHandle;

/// The control part code type.
typedef SInt16 ControlPartCode;

/// The callback signature for control action.
typedef void (*ControlActionProcPtr)(ControlRef theControl, ControlPartCode partCode);

/// A universal procedure pointer to a control action callback.
typedef ControlActionProcPtr ControlActionUPP;

/// Wraps a procedure as a control action UPP.
extern ControlActionUPP NewControlActionUPP(ControlActionProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control action UPP.
extern void DisposeControlActionUPP(ControlActionUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control action UPP wraps.
extern void InvokeControlActionUPP(ControlRef theControl, ControlPartCode partCode, ControlActionUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the control action UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlActionUPP NewControlActionUPP(ControlActionProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlActionUPP(ControlActionUPP) { }
    inline void InvokeControlActionUPP(ControlRef theControl, ControlPartCode partCode, ControlActionUPP userUPP) { (*userUPP)(theControl, partCode); }
#else
    #define NewControlActionUPP(userRoutine) ((ControlActionUPP)userRoutine)
    #define DisposeControlActionUPP(userUPP)
    #define InvokeControlActionUPP(theControl, partCode, userUPP) (*userUPP)(theControl, partCode)
#endif

/// Constants.
enum {
    /// C frame color.
    cFrameColor = 0,
    /// C body color.
    cBodyColor = 1,
    /// C text color.
    cTextColor = 2,
    /// C thumb color.
    cThumbColor = 3,
    /// Number ctl c tab entries.
    kNumberCtlCTabEntries = 4
};

/// The layout of a ctl c tab.
struct CtlCTab {
    /// Cc seed.
    SInt32 ccSeed;
    /// Cc rider.
    SInt16 ccRider;
    /// Ct size.
    SInt16 ctSize;
    /// Ct table.
    ColorSpec ctTable[4];
};

/// The ctl c tab record.
typedef struct CtlCTab CtlCTab;

/// A pointer to a CC tab.
typedef CtlCTab *CCTabPtr;

/// The CC tab handle type.
typedef CCTabPtr *CCTabHandle;

/// The control variant type.
typedef SInt16 ControlVariant;

/// Control values.
enum {
    /// Control: no variant.
    kControlNoVariant = 0,
    /// Control: uses owning windows font variant.
    kControlUsesOwningWindowsFontVariant = 1 << 3
};

/// Control values.
enum {
    /// Control: no part.
    kControlNoPart = kAppearancePartMetaNone,
    /// Control: indicator part.
    kControlIndicatorPart = kAppearancePartIndicator,
    /// Control: disabled part.
    kControlDisabledPart = kAppearancePartMetaDisabled,
    /// Control: inactive part.
    kControlInactivePart = kAppearancePartMetaInactive
};

/// Constants.
enum {
    /// Control entire control.
    kControlEntireControl = kControlNoPart
};

/// Control values.
enum {
    /// Control: structure meta part.
    kControlStructureMetaPart = -1,
    /// Control: content meta part.
    kControlContentMetaPart = -2,
    /// Control: opaque meta part.
    kControlOpaqueMetaPart = -3,
    /// Control: clickable meta part.
    kControlClickableMetaPart = -4
};

/// Control focus values.
enum {
    /// Control focus: no part.
    kControlFocusNoPart = kControlNoPart,
    /// Control focus: next part.
    kControlFocusNextPart = -1,
    /// Control focus: prev part.
    kControlFocusPrevPart = -2
};

/// The control focus part type.
typedef ControlPartCode ControlFocusPart;

/// Control collection tag values.
enum {
    /// Control collection tag: bounds.
    kControlCollectionTagBounds = 'boun',
    /// Control collection tag: value.
    kControlCollectionTagValue = 'valu',
    /// Control collection tag: minimum.
    kControlCollectionTagMinimum = 'min ',
    /// Control collection tag: maximum.
    kControlCollectionTagMaximum = 'max ',
    /// Control collection tag: view size.
    kControlCollectionTagViewSize = 'view',
    /// Control collection tag: visibility.
    kControlCollectionTagVisibility = 'visi',
    /// Control collection tag: ref con.
    kControlCollectionTagRefCon = 'refc',
    /// Control collection tag: title.
    kControlCollectionTagTitle = 'titl',
    /// Control collection tag: unicode title.
    kControlCollectionTagUnicodeTitle = 'uttl',
    /// Control collection tag: ID signature.
    kControlCollectionTagIDSignature = 'idsi',
    /// Control collection tag: IDID.
    kControlCollectionTagIDID = 'idid',
    /// Control collection tag: command.
    kControlCollectionTagCommand = 'cmd ',
    /// Control collection tag: var code.
    kControlCollectionTagVarCode = 'varc'
};

/// Control values.
enum {
    /// Control: content text only.
    kControlContentTextOnly = 0,
    /// Control: no content.
    kControlNoContent = 0,
    /// Control: content icon suite res.
    kControlContentIconSuiteRes = 1,
    /// Control: content c icon res.
    kControlContentCIconRes = 2,
    /// Control: content pict res.
    kControlContentPictRes = 3,
    /// Control: content ICON res.
    kControlContentICONRes = 4,
    /// Control: content alert icon res.
    kControlContentAlertIconRes = 5,
    /// Control: content icon suite handle.
    kControlContentIconSuiteHandle = 129,
    /// Control: content c icon handle.
    kControlContentCIconHandle = 130,
    /// Control: content pict handle.
    kControlContentPictHandle = 131,
    /// Control: content icon ref.
    kControlContentIconRef = 132,
    /// Control: content ICON.
    kControlContentICON = 133,
    /// Control: content CG image ref.
    kControlContentCGImageRef = 134
};

/// The control content type type.
typedef SInt16 ControlContentType;

/// The layout of a control image content info.
struct ControlImageContentInfo {
    /// Content type.
    ControlContentType contentType;
    union {
        /// Res ID.
        SInt16 resID;
        /// Icon ref.
        IconRef iconRef;
        /// Image ref.
        CGImageRef imageRef;
    /// U.
    } u;
};

/// The control image content info record.
typedef struct ControlImageContentInfo ControlImageContentInfo;

/// A pointer to a control image content info.
typedef ControlImageContentInfo *ControlImageContentInfoPtr;

/// The control button content info type.
typedef ControlImageContentInfo ControlButtonContentInfo;

/// A pointer to a control button content info.
typedef ControlButtonContentInfo *ControlButtonContentInfoPtr;

/// Control key script behavior values.
enum {
    /// Control key script behavior: allow any script.
    kControlKeyScriptBehaviorAllowAnyScript = 'any ',
    /// Control key script behavior: prefers roman.
    kControlKeyScriptBehaviorPrefersRoman = 'prmn',
    /// Control key script behavior: requires roman.
    kControlKeyScriptBehaviorRequiresRoman = 'rrmn'
};

/// The control key script behavior type.
typedef UInt32 ControlKeyScriptBehavior;

/// Control font values.
enum {
    /// Control font: big system font.
    kControlFontBigSystemFont = -1,
    /// Control font: small system font.
    kControlFontSmallSystemFont = -2,
    /// Control font: small bold system font.
    kControlFontSmallBoldSystemFont = -3,
    /// Control font: view system font.
    kControlFontViewSystemFont = -4,
    /// Control font: mini system font.
    kControlFontMiniSystemFont = -5
};

/// Control values.
enum {
    /// Control: use font mask.
    kControlUseFontMask = 0x0001,
    /// Control: use face mask.
    kControlUseFaceMask = 0x0002,
    /// Control: use size mask.
    kControlUseSizeMask = 0x0004,
    /// Control: use fore color mask.
    kControlUseForeColorMask = 0x0008,
    /// Control: use back color mask.
    kControlUseBackColorMask = 0x0010,
    /// Control: use mode mask.
    kControlUseModeMask = 0x0020,
    /// Control: use just mask.
    kControlUseJustMask = 0x0040,
    /// Control: use all mask.
    kControlUseAllMask = 0x00FF,
    /// Control: add font size mask.
    kControlAddFontSizeMask = 0x0100
};

/// Constants.
enum {
    /// Control add to meta font mask.
    kControlAddToMetaFontMask = 0x0200
};

/// Constants.
enum {
    /// Control use theme font ID mask.
    kControlUseThemeFontIDMask = 0x0080
};

/// The layout of a control font style rec.
struct ControlFontStyleRec {
    /// Flags.
    SInt16 flags;
    /// Font.
    SInt16 font;
    /// Size.
    SInt16 size;
    /// Style.
    SInt16 style;
    /// Mode.
    SInt16 mode;
    /// Just.
    SInt16 just;
    /// Fore color.
    RGBColor foreColor;
    /// Back color.
    RGBColor backColor;
};

/// The control font style rec record.
typedef struct ControlFontStyleRec ControlFontStyleRec;

/// A pointer to a control font style.
typedef ControlFontStyleRec *ControlFontStylePtr;

/// Constants.
enum {
    /// Do not activate and ignore click.
    kDoNotActivateAndIgnoreClick = 0,
    /// Do not activate and handle click.
    kDoNotActivateAndHandleClick = 1,
    /// Activate and ignore click.
    kActivateAndIgnoreClick = 2,
    /// Activate and handle click.
    kActivateAndHandleClick = 3
};

/// The click activation result type.
typedef UInt32 ClickActivationResult;

/// Control values.
enum {
    /// Control: font style tag.
    kControlFontStyleTag = 'font',
    /// Control: key filter tag.
    kControlKeyFilterTag = 'fltr',
    /// Control: kind tag.
    kControlKindTag = 'kind',
    /// Control: size tag.
    kControlSizeTag = 'size',
    /// Control: content tag.
    kControlContentTag = 'cont',
    /// Control: theme text font tag.
    kControlThemeTextFontTag = 'thft',
    /// Control: theme text horizontal flush tag.
    kControlThemeTextHorizontalFlushTag = 'thhf',
    /// Control: theme text vertical flush tag.
    kControlThemeTextVerticalFlushTag = 'thvf',
    /// Control: theme text truncation tag.
    kControlThemeTextTruncationTag = 'thtt',
    /// Control: theme text info tag.
    kControlThemeTextInfoTag = 'thti'
};

/// Control values.
enum {
    /// Control: supports ghosting.
    kControlSupportsGhosting = 1 << 0,
    /// Control: supports embedding.
    kControlSupportsEmbedding = 1 << 1,
    /// Control: supports focus.
    kControlSupportsFocus = 1 << 2,
    /// Control: wants idle.
    kControlWantsIdle = 1 << 3,
    /// Control: wants activate.
    kControlWantsActivate = 1 << 4,
    /// Control: handles tracking.
    kControlHandlesTracking = 1 << 5,
    /// Control: supports data access.
    kControlSupportsDataAccess = 1 << 6,
    /// Control: has special background.
    kControlHasSpecialBackground = 1 << 7,
    /// Control: gets focus on click.
    kControlGetsFocusOnClick = 1 << 8,
    /// Control: supports calc best rect.
    kControlSupportsCalcBestRect = 1 << 9,
    /// Control: supports live feedback.
    kControlSupportsLiveFeedback = 1 << 10,
    /// Control: has radio behavior.
    kControlHasRadioBehavior = 1 << 11,
    /// Control: supports drag and drop.
    kControlSupportsDragAndDrop = 1 << 12,
    /// Control: auto toggles.
    kControlAutoToggles = 1 << 14,
    /// Control: supports get region.
    kControlSupportsGetRegion = 1 << 17,
    /// Control: supports flattening.
    kControlSupportsFlattening = 1 << 19,
    /// Control: supports set cursor.
    kControlSupportsSetCursor = 1 << 20,
    /// Control: supports contextual menus.
    kControlSupportsContextualMenus = 1 << 21,
    /// Control: supports click activation.
    kControlSupportsClickActivation = 1 << 22,
    /// Control: idles with timer.
    kControlIdlesWithTimer = 1 << 23,
    /// Control: inverts up down value meaning.
    kControlInvertsUpDownValueMeaning = 1 << 24
};

/// Control size values.
enum {
    /// Control size: normal.
    kControlSizeNormal = 0,
    /// Control size: small.
    kControlSizeSmall = 1,
    /// Control size: large.
    kControlSizeLarge = 2,
    /// Control size: mini.
    kControlSizeMini = 3,
    /// Control size: auto.
    kControlSizeAuto = 0xFFFF
};

/// The control size type.
typedef UInt16 ControlSize;

/// Draw control values.
enum {
    /// Draw control: entire control.
    kDrawControlEntireControl = 0,
    /// Draw control: indicator only.
    kDrawControlIndicatorOnly = 129
};

/// The layout of an indicator drag constraint.
struct IndicatorDragConstraint {
    /// Limit rect.
    Rect limitRect;
    /// Slop rect.
    Rect slopRect;
    /// Axis.
    DragConstraint axis;
};

/// The indicator drag constraint record.
typedef struct IndicatorDragConstraint IndicatorDragConstraint;

/// A pointer to a indicator drag constraint.
typedef IndicatorDragConstraint *IndicatorDragConstraintPtr;

/// Control key filter values.
enum {
    /// Control key filter: block key.
    kControlKeyFilterBlockKey = 0,
    /// Control key filter: pass key.
    kControlKeyFilterPassKey = 1
};

/// The control key filter result type.
typedef SInt16 ControlKeyFilterResult;

/// The callback signature for control key filter.
typedef ControlKeyFilterResult (*ControlKeyFilterProcPtr)(ControlRef theControl, SInt16 *keyCode, SInt16 *charCode, EventModifiers *modifiers);

/// A universal procedure pointer to a control key filter callback.
typedef ControlKeyFilterProcPtr ControlKeyFilterUPP;

/// Wraps a procedure as a control key filter UPP.
extern ControlKeyFilterUPP NewControlKeyFilterUPP(ControlKeyFilterProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control key filter UPP.
extern void DisposeControlKeyFilterUPP(ControlKeyFilterUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control key filter UPP wraps.
extern ControlKeyFilterResult InvokeControlKeyFilterUPP(ControlRef theControl, SInt16 *keyCode, SInt16 *charCode, EventModifiers *modifiers, ControlKeyFilterUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the control key filter UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlKeyFilterUPP NewControlKeyFilterUPP(ControlKeyFilterProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlKeyFilterUPP(ControlKeyFilterUPP) { }
    inline ControlKeyFilterResult InvokeControlKeyFilterUPP(ControlRef theControl, SInt16 *keyCode, SInt16 *charCode, EventModifiers *modifiers, ControlKeyFilterUPP userUPP) { return (*userUPP)(theControl, keyCode, charCode, modifiers); }
#else
    #define NewControlKeyFilterUPP(userRoutine) ((ControlKeyFilterUPP)userRoutine)
    #define DisposeControlKeyFilterUPP(userUPP)
    #define InvokeControlKeyFilterUPP(theControl, keyCode, charCode, modifiers, userUPP) (*userUPP)(theControl, keyCode, charCode, modifiers)
#endif

/// Constants.
enum {
    /// No constraint.
    noConstraint = 0,
    /// H axis only.
    hAxisOnly = 1,
    /// V axis only.
    vAxisOnly = 2
};

/// The layout of a control ID.
struct ControlID {
    /// Signature.
    OSType signature;
    /// Id.
    SInt32 id;
};

/// The control ID record.
typedef struct ControlID ControlID;

/// The layout of a control kind.
struct ControlKind {
    /// Signature.
    OSType signature;
    /// Kind.
    OSType kind;
};

/// The control kind record.
typedef struct ControlKind ControlKind;

/// Constants.
enum {
    /// Control kind signature apple.
    kControlKindSignatureApple = 'appl'
};

/// Constants.
enum {
    /// Control property persistent.
    kControlPropertyPersistent = 0x00000001
};

/// Drag tracking values.
enum {
    /// Drag tracking: enter control.
    kDragTrackingEnterControl = 2,
    /// Drag tracking: in control.
    kDragTrackingInControl = 3,
    /// Drag tracking: leave control.
    kDragTrackingLeaveControl = 4
};

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __CONTROLS__ */
