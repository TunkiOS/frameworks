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

#if !__LP64__

// The Control Manager of the 32-bit Toolbox.

/// Makes a control of a classic definition ID in a window, with its title, settings and reference value.
extern ControlRef NewControl(WindowRef owningWindow, const Rect *boundsRect, ConstStr255Param controlTitle, Boolean initiallyVisible, SInt16 initialValue, SInt16 minimumValue, SInt16 maximumValue, SInt16 procID, SRefCon controlReference);

/// Makes a push button with a Core Foundation title.
extern OSStatus CreatePushButtonControl(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlRef *outControl);

/// Makes a checkbox, its value 0, 1 or 2 (mixed), optionally toggling itself.
extern OSStatus CreateCheckBoxControl(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean autoToggle, ControlRef *outControl);

/// Makes a radio button, its value 0, 1 or 2 (mixed), optionally toggling itself.
extern OSStatus CreateRadioButtonControl(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean autoToggle, ControlRef *outControl);

/// Disposes of a control and of every control embedded in it.
extern void DisposeControl(ControlRef theControl);

/// Disposes of every control of a window, keeping the window.
extern void KillControls(WindowRef theWindow);

/// Whether a reference names a control that exists.
extern Boolean IsValidControlHandle(ControlRef theControl);

/// The window a control is in.
extern WindowRef GetControlOwner(ControlRef control);

/// The variation code of the definition ID a control was made with.
extern ControlVariant GetControlVariant(ControlRef theControl);

/// A control's setting, pinned to 16 bits.
extern SInt16 GetControlValue(ControlRef theControl);

/// Sets a control's setting, pinned to its range.
extern void SetControlValue(ControlRef theControl, SInt16 newValue);

/// A control's least setting, pinned to 16 bits.
extern SInt16 GetControlMinimum(ControlRef theControl);

/// Sets a control's least setting.
extern void SetControlMinimum(ControlRef theControl, SInt16 newMinimum);

/// A control's greatest setting, pinned to 16 bits.
extern SInt16 GetControlMaximum(ControlRef theControl);

/// Sets a control's greatest setting.
extern void SetControlMaximum(ControlRef theControl, SInt16 newMaximum);

/// A control's setting.
extern SInt32 GetControl32BitValue(ControlRef theControl);

/// Sets a control's setting, pinned to its range.
extern void SetControl32BitValue(ControlRef theControl, SInt32 newValue);

/// A control's least setting.
extern SInt32 GetControl32BitMinimum(ControlRef theControl);

/// Sets a control's least setting.
extern void SetControl32BitMinimum(ControlRef theControl, SInt32 newMinimum);

/// A control's greatest setting.
extern SInt32 GetControl32BitMaximum(ControlRef theControl);

/// Sets a control's greatest setting.
extern void SetControl32BitMaximum(ControlRef theControl, SInt32 newMaximum);

/// The value a program keeps with a control.
extern SRefCon GetControlReference(ControlRef theControl);

/// Sets the value a program keeps with a control.
extern void SetControlReference(ControlRef theControl, SRefCon data);

/// The procedure called while the user holds a control.
extern ControlActionUPP GetControlAction(ControlRef theControl);

/// Sets the procedure called while the user holds a control.
extern void SetControlAction(ControlRef theControl, ControlActionUPP actionProc);

/// Copies a control's title, as a Pascal string.
extern void GetControlTitle(ControlRef theControl, Str255 title);

/// Sets a control's title from a Pascal string.
extern void SetControlTitle(ControlRef theControl, ConstStr255Param title);

/// Sets a control's title from a Core Foundation string.
extern OSStatus SetControlTitleWithCFString(ControlRef inControl, CFStringRef inString);

/// A control's title, as a Core Foundation string the caller owns.
extern OSStatus CopyControlTitleAsCFString(ControlRef inControl, CFStringRef *outString);

/// Copies a control's rectangle in its window, and answers the copy.
extern Rect *GetControlBounds(ControlRef control, Rect *bounds);

/// Moves and sizes a control to a rectangle in its window.
extern void SetControlBounds(ControlRef control, const Rect *bounds);

/// Moves a control's top left to a point of its window.
extern void MoveControl(ControlRef theControl, SInt16 h, SInt16 v);

/// Gives a control a new width and height.
extern void SizeControl(ControlRef theControl, SInt16 w, SInt16 h);

/// Shows a control.
extern void ShowControl(ControlRef theControl);

/// Hides a control.
extern void HideControl(ControlRef theControl);

/// Shows or hides a control.
extern OSErr SetControlVisibility(ControlRef inControl, Boolean inIsVisible, Boolean inDoDraw);

/// Whether a control and every control it is in are shown.
extern Boolean IsControlVisible(ControlRef inControl);

/// Makes a control active, and the latent controls in it with it.
extern OSErr ActivateControl(ControlRef inControl);

/// Makes a control inactive, and the controls in it latent.
extern OSErr DeactivateControl(ControlRef inControl);

/// Whether a control and every control it is in are active.
extern Boolean IsControlActive(ControlRef inControl);

/// Enables a control.
extern OSStatus EnableControl(ControlRef inControl);

/// Disables a control.
extern OSStatus DisableControl(ControlRef inControl);

/// Whether a control is enabled.
extern Boolean IsControlEnabled(ControlRef inControl);

/// Draws a part of a control pressed; 254 disables it, 255 makes it inactive.
extern void HiliteControl(ControlRef theControl, ControlPartCode hiliteState);

/// The part of a control drawn pressed, or 254 when disabled, 255 when inactive.
extern UInt16 GetControlHilite(ControlRef control);

/// Whether a part of a control is drawn pressed.
extern Boolean IsControlHilited(ControlRef control);

/// Makes the root control of a window that has no controls yet.
extern OSErr CreateRootControl(WindowRef inWindow, ControlRef *outControl);

/// The root control of a window.
extern OSErr GetRootControl(WindowRef inWindow, ControlRef *outControl);

/// Embeds a control in another that takes embedded controls.
extern OSErr EmbedControl(ControlRef inControl, ControlRef inContainer);

/// Embeds a control in the smallest container around it, or the root.
extern OSErr AutoEmbedControl(ControlRef inControl, WindowRef inWindow);

/// The control a control is embedded in.
extern OSErr GetSuperControl(ControlRef inControl, ControlRef *outParent);

/// How many controls are embedded in a control.
extern OSErr CountSubControls(ControlRef inControl, UInt16 *outNumChildren);

/// A control embedded in another, by its place from 1.
extern OSErr GetIndexedSubControl(ControlRef inControl, UInt16 inIndex, ControlRef *outSubControl);

/// The control under a point of a window and the part the point is in.
extern ControlPartCode FindControl(Point testPoint, WindowRef theWindow, ControlRef *theControl);

/// The part of a control a point is in, or 0.
extern ControlPartCode TestControl(ControlRef theControl, Point testPoint);

/// Sets the signature and number a control is found by.
extern OSStatus SetControlID(ControlRef inControl, const ControlID *inID);

/// The signature and number a control is found by.
extern OSStatus GetControlID(ControlRef inControl, ControlID *outID);

/// Finds a window's control by its signature and number.
extern OSStatus GetControlByID(WindowRef inWindow, const ControlID *inID, ControlRef *outControl);

/// Sets the command a control sends.
extern OSStatus SetControlCommandID(ControlRef inControl, UInt32 inCommandID);

/// The command a control sends.
extern OSStatus GetControlCommandID(ControlRef inControl, UInt32 *outCommandID);

#endif /* !__LP64__ */

#if !__LP64__

// Drawing and tracking controls, of the 32-bit Toolbox.

/// Draws a window's controls, each container before what is in it.
extern void DrawControls(WindowRef theWindow);

/// Draws a control and the controls embedded in it.
extern void Draw1Control(ControlRef theControl);

/// Draws the controls of a window that touch a region, or all of them for none.
extern void UpdateControls(WindowRef inWindow, RgnHandle inUpdateRegion);

/// Draws a control in the current port when it is a window's, else in its own window.
extern void DrawControlInCurrentPort(ControlRef inControl);

/// Gives a window's controls time to animate; the standard controls have nothing to do.
extern void IdleControls(WindowRef inWindow);

/// Follows the mouse in a control from a click until the button comes up: the part it came up in, or 0.
extern ControlPartCode TrackControl(ControlRef theControl, Point startPoint, ControlActionUPP actionProc);

/// Follows a click in a control as TrackControl does.
extern ControlPartCode HandleControlClick(ControlRef inControl, Point inWhere, EventModifiers inModifiers, ControlActionUPP inAction);

#endif /* !__LP64__ */

#if !__LP64__

// Controls from resources, properties and focus, of the 32-bit Toolbox.

/// Makes a control in a window from the 'CNTL' resource of an ID.
extern ControlRef GetNewControl(SInt16 resourceID, WindowRef owningWindow);

/// Makes a scroll bar with its setting, range, view size and live-tracking procedure.
extern OSStatus CreateScrollBarControl(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, SInt32 viewSize, Boolean liveTracking, ControlActionUPP liveTrackingProc, ControlRef *outControl);

/// A scroll bar's view size.
extern SInt32 GetControlViewSize(ControlRef theControl);

/// Sets a scroll bar's view size.
extern void SetControlViewSize(ControlRef theControl, SInt32 newViewSize);

/// Apple's signature and the code of a control's kind.
extern OSStatus GetControlKind(ControlRef inControl, ControlKind *outControlKind);

/// Keeps a copy of a value with a control, by creator and tag.
extern OSStatus SetControlProperty(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount propertySize, const void *propertyData);

/// Copies a value kept with a control.
extern OSStatus GetControlProperty(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer);

/// The size of a value kept with a control.
extern OSStatus GetControlPropertySize(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount *size);

/// Removes a value kept with a control.
extern OSStatus RemoveControlProperty(ControlRef control, OSType propertyCreator, OSType propertyTag);

/// The attributes of a value kept with a control.
extern OSStatus GetControlPropertyAttributes(ControlRef control, OSType propertyCreator, OSType propertyTag, OptionBits *attributes);

/// Sets and clears attributes of a value kept with a control.
extern OSStatus ChangeControlPropertyAttributes(ControlRef control, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear);

/// Moves a window's keyboard focus to a control's part, or clears it for none.
extern OSErr SetKeyboardFocus(WindowRef inWindow, ControlRef inControl, ControlFocusPart inPart);

/// The control that has a window's keyboard focus, or NULL.
extern OSErr GetKeyboardFocus(WindowRef inWindow, ControlRef *outControl);

/// Clears a window's keyboard focus.
extern OSErr ClearKeyboardFocus(WindowRef inWindow);

/// Moves a window's keyboard focus to the next control that takes it.
extern OSErr AdvanceKeyboardFocus(WindowRef inWindow);

/// Moves a window's keyboard focus to the previous control that takes it.
extern OSErr ReverseKeyboardFocus(WindowRef inWindow);

/// Types a key into a control; the part that took it, or 0.
extern ControlPartCode HandleControlKey(ControlRef inControl, SInt16 inKeyCode, SInt16 inCharCode, EventModifiers inModifiers);

#endif /* !__LP64__ */

#if !__LP64__

// Panes, group boxes, static text and control data, of the 32-bit Toolbox.

/// Makes a user pane, a control that holds others and whose drawing and hit testing are the program's.
extern OSStatus CreateUserPaneControl(WindowRef window, const Rect *boundsRect, UInt32 features, ControlRef *outControl);

/// Makes a titled primary or secondary group box that holds other controls.
extern OSStatus CreateGroupBoxControl(WindowRef window, const Rect *boundsRect, CFStringRef title, Boolean primary, ControlRef *outControl);

/// Makes a control that shows text that cannot be edited.
extern OSStatus CreateStaticTextControl(WindowRef window, const Rect *boundsRect, CFStringRef text, const ControlFontStyleRec *style, ControlRef *outControl);

/// Sets one of a control's tagged values, such as static text's text or a user pane's procedures.
extern OSErr SetControlData(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size inSize, const void *inData);

/// Copies one of a control's tagged values.
extern OSErr GetControlData(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size inBufferSize, void *inBuffer, Size *outActualSize);

/// The size of one of a control's tagged values.
extern OSErr GetControlDataSize(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size *outMaxSize);

#endif /* !__LP64__ */

#if !__LP64__

// Controls that show something, for 32-bit programs.

/// Makes a separator line.
extern OSStatus CreateSeparatorControl(WindowRef window, const Rect *boundsRect, ControlRef *outControl);

/// Makes a placard.
extern OSStatus CreatePlacardControl(WindowRef window, const Rect *boundsRect, ControlRef *outControl);

/// Makes a window header, or a list view header.
extern OSStatus CreateWindowHeaderControl(WindowRef window, const Rect *boundsRect, Boolean isListHeader, ControlRef *outControl);

/// Makes chasing arrows.
extern OSStatus CreateChasingArrowsControl(WindowRef window, const Rect *boundsRect, ControlRef *outControl);

/// Makes a progress bar.
extern OSStatus CreateProgressBarControl(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, Boolean indeterminate, ControlRef *outControl);

/// Makes little arrows, with the increment their action procedure reads.
extern OSStatus CreateLittleArrowsControl(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, SInt32 increment, ControlRef *outControl);

/// Makes a radio group, which keeps one of the radio buttons in it on.
extern OSStatus CreateRadioGroupControl(WindowRef window, const Rect *boundsRect, ControlRef *outControl);

/// Makes a group box with a checkbox for its title.
extern OSStatus CreateCheckGroupBoxControl(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean primary, Boolean autoToggle, ControlRef *outControl);

/// Makes an image well showing some content.
extern OSStatus CreateImageWellControl(WindowRef window, const Rect *boundsRect, const ControlButtonContentInfo *info, ControlRef *outControl);

/// Reads an image well's content.
extern OSErr GetImageWellContentInfo(ControlRef inButton, ControlButtonContentInfoPtr outContent);

/// Gives an image well other content.
extern OSErr SetImageWellContentInfo(ControlRef inButton, ControlButtonContentInfoPtr inContent);

/// Sets the transform an image well draws an icon with.
extern OSErr SetImageWellTransform(ControlRef inButton, IconTransformType inTransform);

/// Makes a control that shows a picture.
extern OSStatus CreatePictureControl(WindowRef window, const Rect *boundsRect, const ControlButtonContentInfo *content, Boolean dontTrack, ControlRef *outControl);

/// Makes a relevance bar.
extern OSStatus CreateRelevanceBarControl(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, ControlRef *outControl);

/// Finds the frontmost visible control a point of a window is in, active or not.
extern ControlRef FindControlUnderMouse(Point inWhere, WindowRef inWindow, ControlPartCode *outPart);

/// Asks how a control wants a click in an inactive window treated.
extern OSStatus GetControlClickActivation(ControlRef inControl, Point inWhere, EventModifiers inModifiers, ClickActivationResult *outResult);

/// Reads the shape of one part of a control.
extern OSStatus GetControlRegion(ControlRef inControl, ControlPartCode inPart, RgnHandle outRegion);

/// Reads the size a control would best have, and its text baseline.
extern OSErr GetBestControlRect(ControlRef inControl, Rect *outRect, SInt16 *outBaseLineOffset);

/// Reads the features a control has.
extern OSErr GetControlFeatures(ControlRef inControl, UInt32 *outFeatures);

/// Names the embedder that is to hear of clicks in a control.
extern OSErr SetControlSupervisor(ControlRef inControl, ControlRef inBoss);

/// Sets the font, size, face, alignment and colors a control's text is drawn with; a style without flags is the default font.
extern OSErr SetControlFontStyle(ControlRef inControl, const ControlFontStyleRec *inStyle);

/// Sets whether a control tracks drags.
extern OSStatus SetControlDragTrackingEnabled(ControlRef inControl, Boolean inTracks);

/// Reads whether a control tracks drags.
extern OSStatus IsControlDragTrackingEnabled(ControlRef inControl, Boolean *outTracks);

/// Sets whether a window's controls are sent drags automatically.
extern OSStatus SetAutomaticControlDragTrackingEnabledForWindow(WindowRef inWindow, Boolean inTracks);

/// Reads whether a window's controls are sent drags automatically.
extern OSStatus IsAutomaticControlDragTrackingEnabledForWindow(WindowRef inWindow, Boolean *outTracks);

/// Reads the menu of a pop-up control.
extern MenuRef GetControlPopupMenuHandle(ControlRef control);

/// Reads the menu ID of a pop-up control.
extern short GetControlPopupMenuID(ControlRef control);

/// Sets the menu of a pop-up control.
extern void SetControlPopupMenuHandle(ControlRef control, MenuRef popupMenu);

/// Sets the menu ID of a pop-up control.
extern void SetControlPopupMenuID(ControlRef control, short menuID);

/// Makes a control that shows an icon.
extern OSStatus CreateIconControl(WindowRef inWindow, const Rect *inBoundsRect, const ControlButtonContentInfo *inIconContent, Boolean inDontTrack, ControlRef *outControl);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __CONTROLS__ */
