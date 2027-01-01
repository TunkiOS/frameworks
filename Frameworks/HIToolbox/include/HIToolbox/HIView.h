/// HIView: the view hierarchy, layout, drawing and hit testing.
#ifndef __HIVIEW__
#define __HIVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/HITheme.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

#ifdef __OBJC__
@class NSImage;
#endif

/// The HI view ID type.
typedef ControlID HIViewID;

/// HI view z order values.
enum {
    /// HI view z order: above.
    kHIViewZOrderAbove = 1,
    /// HI view z order: below.
    kHIViewZOrderBelow = 2
};

/// The HI view z order op type.
typedef UInt32 HIViewZOrderOp;

/// The layout of an HI view frame metrics.
struct HIViewFrameMetrics {
    /// Top.
    CGFloat top;
    /// Left.
    CGFloat left;
    /// Bottom.
    CGFloat bottom;
    /// Right.
    CGFloat right;
};

/// The HI view frame metrics record.
typedef struct HIViewFrameMetrics HIViewFrameMetrics;

/// HI view values.
enum {
    /// HI view: attribute send command to user focus.
    kHIViewAttributeSendCommandToUserFocus = 1 << 0,
    /// HI view: attribute is field editor.
    kHIViewAttributeIsFieldEditor = 1 << 1,
    /// HI view: send command to user focus.
    kHIViewSendCommandToUserFocus = kHIViewAttributeSendCommandToUserFocus
};

/// HI view feature values.
enum {
    /// HI view feature: supports ghosting.
    kHIViewFeatureSupportsGhosting = 1 << 0,
    /// HI view feature: allows subviews.
    kHIViewFeatureAllowsSubviews = 1 << 1,
    /// HI view feature: gets focus on click.
    kHIViewFeatureGetsFocusOnClick = 1 << 8,
    /// HI view feature: supports live feedback.
    kHIViewFeatureSupportsLiveFeedback = 1 << 10,
    /// HI view feature: supports radio behavior.
    kHIViewFeatureSupportsRadioBehavior = 1 << 11,
    /// HI view feature: auto toggles.
    kHIViewFeatureAutoToggles = 1 << 14,
    /// HI view feature: idles with timer.
    kHIViewFeatureIdlesWithTimer = 1 << 23,
    /// HI view feature: inverts up down value meaning.
    kHIViewFeatureInvertsUpDownValueMeaning = 1 << 24,
    /// HI view feature: is opaque.
    kHIViewFeatureIsOpaque = 1 << 25,
    /// HI view feature: does not draw.
    kHIViewFeatureDoesNotDraw = 1 << 27,
    /// HI view feature: does not use special parts.
    kHIViewFeatureDoesNotUseSpecialParts = 1 << 28,
    /// HI view feature: ignores clicks.
    kHIViewFeatureIgnoresClicks = 1 << 29
};

/// Constants.
enum {
    /// HI view valid features for panther.
    kHIViewValidFeaturesForPanther = 0x3B804D03
};

/// HI view values.
enum {
    /// HI view: supports ghosting.
    kHIViewSupportsGhosting = kHIViewFeatureSupportsGhosting,
    /// HI view: allows subviews.
    kHIViewAllowsSubviews = kHIViewFeatureAllowsSubviews,
    /// HI view: gets focus on click.
    kHIViewGetsFocusOnClick = kHIViewFeatureGetsFocusOnClick,
    /// HI view: supports live feedback.
    kHIViewSupportsLiveFeedback = kHIViewFeatureSupportsLiveFeedback,
    /// HI view: supports radio behavior.
    kHIViewSupportsRadioBehavior = kHIViewFeatureSupportsRadioBehavior,
    /// HI view: auto toggles.
    kHIViewAutoToggles = kHIViewFeatureAutoToggles,
    /// HI view: idles with timer.
    kHIViewIdlesWithTimer = kHIViewFeatureIdlesWithTimer,
    /// HI view: inverts up down value meaning.
    kHIViewInvertsUpDownValueMeaning = kHIViewFeatureInvertsUpDownValueMeaning,
    /// HI view: is opaque.
    kHIViewIsOpaque = kHIViewFeatureIsOpaque,
    /// HI view: does not draw.
    kHIViewDoesNotDraw = kHIViewFeatureDoesNotDraw,
    /// HI view: does not use special parts.
    kHIViewDoesNotUseSpecialParts = kHIViewFeatureDoesNotUseSpecialParts,
    /// HI view: ignores clicks.
    kHIViewIgnoresClicks = kHIViewFeatureIgnoresClicks
};

/// The HI view features type.
typedef UInt64 HIViewFeatures;

/// The HI view part code type.
typedef ControlPartCode HIViewPartCode;

/// HI view values.
enum {
    /// HI view: no part.
    kHIViewNoPart = 0,
    /// HI view: indicator part.
    kHIViewIndicatorPart = 129,
    /// HI view: disabled part.
    kHIViewDisabledPart = 254,
    /// HI view: inactive part.
    kHIViewInactivePart = 255,
    /// HI view: entire view.
    kHIViewEntireView = kHIViewNoPart
};

/// HI view values.
enum {
    /// HI view: structure meta part.
    kHIViewStructureMetaPart = -1,
    /// HI view: content meta part.
    kHIViewContentMetaPart = -2,
    /// HI view: opaque meta part.
    kHIViewOpaqueMetaPart = -3,
    /// HI view: clickable meta part.
    kHIViewClickableMetaPart = -4
};

/// HI view focus values.
enum {
    /// HI view focus: no part.
    kHIViewFocusNoPart = kHIViewNoPart,
    /// HI view focus: next part.
    kHIViewFocusNextPart = -1,
    /// HI view focus: prev part.
    kHIViewFocusPrevPart = -2
};

/// The HI view image content type type.
typedef ControlContentType HIViewImageContentType;

/// The HI view image content info type.
typedef ControlImageContentInfo HIViewImageContentInfo;

/// The HI view content type type.
typedef SInt16 HIViewContentType;

/// HI view content values.
enum {
    /// HI view content: text only.
    kHIViewContentTextOnly = 0,
    /// HI view content: none.
    kHIViewContentNone = 0,
    /// HI view content: icon suite ref.
    kHIViewContentIconSuiteRef = 129,
    /// HI view content: icon ref.
    kHIViewContentIconRef = 132,
    /// HI view content: CG image ref.
    kHIViewContentCGImageRef = 134,
    /// HI view content: image resource.
    kHIViewContentImageResource = 135,
    /// HI view content: image file.
    kHIViewContentImageFile = 136,
    /// HI view content: icon type and creator.
    kHIViewContentIconTypeAndCreator = 137,
    /// HI view content: alert icon type.
    kHIViewContentAlertIconType = 138,
    /// HI view content: NS image.
    kHIViewContentNSImage = 139
};

/// The layout of an HI type and creator.
struct HITypeAndCreator {
    /// Type.
    OSType type;
    /// Creator.
    OSType creator;
};

/// The HI type and creator record.
typedef struct HITypeAndCreator HITypeAndCreator;

/// The layout of an HI view content info.
struct HIViewContentInfo {
    /// Content type.
    HIViewContentType contentType;
    union {
        /// Icon ref.
        IconRef iconRef;
        /// Icon type and creator.
        HITypeAndCreator iconTypeAndCreator;
        /// Image ref.
        CGImageRef imageRef;
        /// Image resource.
        CFStringRef imageResource;
        /// Image file.
        CFURLRef imageFile;
        /// Ns image.
#if defined(__OBJC__) && !__has_feature(objc_arc)
        NSImage *nsImage;
#endif
    /// U.
    } u;
};

/// The HI view content info record.
typedef struct HIViewContentInfo HIViewContentInfo;

/// A pointer to a HI view content info.
typedef HIViewContentInfo *HIViewContentInfoPtr;

/// Constants.
enum {
    /// Err needs composited window.
    errNeedsCompositedWindow = -30598
};

/// The HIObject class identifier of the HI view.
#define kHIViewClassID CFSTR ("com.apple.hiview")

/// The layout of an HI view kind.
struct HIViewKind {
    /// Signature.
    OSType signature;
    /// Kind.
    OSType kind;
};

/// The HI view kind record.
typedef struct HIViewKind HIViewKind;

/// Constants.
enum {
    /// HI view kind signature apple.
    kHIViewKindSignatureApple = 'appl'
};

/// The opaque struct behind an HI view tracking area ref reference.
struct OpaqueHIViewTrackingAreaRef;

/// An opaque reference to an HI view tracking area.
typedef struct OpaqueHIViewTrackingAreaRef *HIViewTrackingAreaRef;

/// Constants.
enum {
    /// Event param HI view tracking area.
    kEventParamHIViewTrackingArea = 'ctra',
    /// Type HI view tracking area ref.
    typeHIViewTrackingAreaRef = 'ctra'
};

/// Constants.
enum {
    /// Event control tracking area entered.
    kEventControlTrackingAreaEntered = 23
};

/// Constants.
enum {
    /// Event control tracking area exited.
    kEventControlTrackingAreaExited = 24
};

/// The HI view tracking area ID type.
typedef UInt64 HIViewTrackingAreaID;

/// HI view focus values.
enum {
    /// HI view focus: on any control.
    kHIViewFocusOnAnyControl = 1 << 0,
    /// HI view focus: traditionally.
    kHIViewFocusTraditionally = 1 << 1,
    /// HI view focus: without wrapping.
    kHIViewFocusWithoutWrapping = 1 << 2
};

/// HI layout bind values.
enum {
    /// HI layout bind: none.
    kHILayoutBindNone = 0,
    /// HI layout bind: min.
    kHILayoutBindMin = 1,
    /// HI layout bind: max.
    kHILayoutBindMax = 2,
    /// HI layout bind: left.
    kHILayoutBindLeft = kHILayoutBindMin,
    /// HI layout bind: right.
    kHILayoutBindRight = kHILayoutBindMax,
    /// HI layout bind: top.
    kHILayoutBindTop = kHILayoutBindMin,
    /// HI layout bind: bottom.
    kHILayoutBindBottom = kHILayoutBindMax
};

/// The HI binding kind type.
typedef UInt16 HIBindingKind;

/// The layout of an HI side binding.
struct HISideBinding {
    /// To view.
    HIViewRef toView;
    /// Kind.
    HIBindingKind kind;
    /// Offset.
    CGFloat offset;
};

/// The HI side binding record.
typedef struct HISideBinding HISideBinding;

/// The layout of an HI binding.
struct HIBinding {
    /// Top.
    HISideBinding top;
    /// Left.
    HISideBinding left;
    /// Bottom.
    HISideBinding bottom;
    /// Right.
    HISideBinding right;
};

/// The HI binding record.
typedef struct HIBinding HIBinding;

/// Constants.
enum {
    /// HI layout scale absolute.
    kHILayoutScaleAbsolute = 0
};

/// The HI scale kind type.
typedef UInt16 HIScaleKind;

/// The layout of an HI axis scale.
struct HIAxisScale {
    /// To view.
    HIViewRef toView;
    /// Kind.
    HIScaleKind kind;
    /// Ratio.
    CGFloat ratio;
};

/// The HI axis scale record.
typedef struct HIAxisScale HIAxisScale;

/// The layout of an HI scaling.
struct HIScaling {
    /// X.
    HIAxisScale x;
    /// Y.
    HIAxisScale y;
};

/// The HI scaling record.
typedef struct HIScaling HIScaling;

/// HI layout position values.
enum {
    /// HI layout position: none.
    kHILayoutPositionNone = 0,
    /// HI layout position: center.
    kHILayoutPositionCenter = 1,
    /// HI layout position: min.
    kHILayoutPositionMin = 2,
    /// HI layout position: max.
    kHILayoutPositionMax = 3,
    /// HI layout position: left.
    kHILayoutPositionLeft = kHILayoutPositionMin,
    /// HI layout position: right.
    kHILayoutPositionRight = kHILayoutPositionMax,
    /// HI layout position: top.
    kHILayoutPositionTop = kHILayoutPositionMin,
    /// HI layout position: bottom.
    kHILayoutPositionBottom = kHILayoutPositionMax
};

/// The HI position kind type.
typedef UInt16 HIPositionKind;

/// The layout of an HI axis position.
struct HIAxisPosition {
    /// To view.
    HIViewRef toView;
    /// Kind.
    HIPositionKind kind;
    /// Offset.
    CGFloat offset;
};

/// The HI axis position record.
typedef struct HIAxisPosition HIAxisPosition;

/// The layout of an HI positioning.
struct HIPositioning {
    /// X.
    HIAxisPosition x;
    /// Y.
    HIAxisPosition y;
};

/// The HI positioning record.
typedef struct HIPositioning HIPositioning;

/// The layout of an HI layout info.
struct HILayoutInfo {
    /// Version.
    UInt32 version;
    /// Binding.
    HIBinding binding;
    /// Scale.
    HIScaling scale;
    /// Position.
    HIPositioning position;
};

/// The HI layout info record.
typedef struct HILayoutInfo HILayoutInfo;

/// Constants.
enum {
    /// HI layout info version zero.
    kHILayoutInfoVersionZero = 0
};

/// Constants.
enum {
    /// HI view offscreen image use window backing resolution.
    kHIViewOffscreenImageUseWindowBackingResolution = 1 << 0
};

/// HI transform values.
enum {
    /// HI transform: none.
    kHITransformNone = 0x00,
    /// HI transform: disabled.
    kHITransformDisabled = 0x01,
    /// HI transform: selected.
    kHITransformSelected = 0x4000
};

#if !__LP64__

/// Answers the view a view is in, or NULL.
extern HIViewRef HIViewGetSuperview(HIViewRef inView);

/// Answers the front view in a view, or NULL.
extern HIViewRef HIViewGetFirstSubview(HIViewRef inView);

/// Answers the back view in a view, or NULL.
extern HIViewRef HIViewGetLastSubview(HIViewRef inView);

/// Answers the view just behind a view in the same superview, or NULL.
extern HIViewRef HIViewGetNextView(HIViewRef inView);

/// Answers the view just in front of a view in the same superview, or NULL.
extern HIViewRef HIViewGetPreviousView(HIViewRef inView);

/// Answers how many views are directly in a view.
extern CFIndex HIViewCountSubviews(HIViewRef inView);

/// Gives a view in a view by its index, from 1 at the back.
extern OSStatus HIViewGetIndexedSubview(HIViewRef inView, CFIndex inSubviewIndex, HIViewRef *outSubview);

/// Gives the view with an ID, looking in a view and all in it.
extern OSStatus HIViewFindByID(HIViewRef inStartView, HIViewID inID, HIViewRef *outView);

/// Answers the window a view is in.
extern WindowRef HIViewGetWindow(HIViewRef inView);

/// Answers whether an address is a view's.
extern Boolean HIViewIsValid(HIViewRef inView);

/// Sets a view's ID.
extern OSStatus HIViewSetID(HIViewRef inView, HIViewID inID);

/// Gives a view's ID.
extern OSStatus HIViewGetID(HIViewRef inView, HIViewID *outID);

/// Sets the command a view sends.
extern OSStatus HIViewSetCommandID(HIViewRef inView, UInt32 inCommandID);

/// Gives the command a view sends.
extern OSStatus HIViewGetCommandID(HIViewRef inView, UInt32 *outCommandID);

/// Gives the signature and kind of a view.
extern OSStatus HIViewGetKind(HIViewRef inView, HIViewKind *outViewKind);

/// Answers the target of a view's events.
extern EventTargetRef HIViewGetEventTarget(HIViewRef inView);

/// Gives a view's attributes.
extern OSStatus HIViewGetAttributes(HIViewRef inView, OptionBits *outAttrs);

/// Sets some of a view's attributes and clears others.
extern OSStatus HIViewChangeAttributes(HIViewRef inView, OptionBits inAttrsToSet, OptionBits inAttrsToClear);

/// Shows or hides a view.
extern OSStatus HIViewSetVisible(HIViewRef inView, Boolean inVisible);

/// Answers whether a view and all it is in are shown.
extern Boolean HIViewIsVisible(HIViewRef inView);

/// Answers whether a view itself is shown, whatever it is in.
extern Boolean HIViewIsLatentlyVisible(HIViewRef inView);

/// Enables or disables a view.
extern OSStatus HIViewSetEnabled(HIViewRef inView, Boolean inSetEnabled);

/// Answers whether a view and all it is in are enabled, and whether only what it is in is not.
extern Boolean HIViewIsEnabled(HIViewRef inView, Boolean *outIsLatentEnabled);

/// Activates or deactivates a view.
extern OSStatus HIViewSetActivated(HIViewRef inView, Boolean inSetActivated);

/// Answers whether a view and all it is in are active, and whether only what it is in is not.
extern Boolean HIViewIsActive(HIViewRef inView, Boolean *outIsLatentActive);

/// Sets the part of a view that is drawn pressed.
extern OSStatus HIViewSetHilite(HIViewRef inView, HIViewPartCode inHilitePart);

/// Gives the part of a view with the keyboard focus.
extern OSStatus HIViewGetFocusPart(HIViewRef inView, HIViewPartCode *outFocusPart);

/// Answers whether a view or one in it has the keyboard focus.
extern Boolean HIViewSubtreeContainsFocus(HIViewRef inSubtreeStart);

/// Answers a view's value.
extern SInt32 HIViewGetValue(HIViewRef inView);

/// Sets a view's value.
extern OSStatus HIViewSetValue(HIViewRef inView, SInt32 inValue);

/// Answers a view's least value.
extern SInt32 HIViewGetMinimum(HIViewRef inView);

/// Sets a view's least value.
extern OSStatus HIViewSetMinimum(HIViewRef inView, SInt32 inMinimum);

/// Answers a view's greatest value.
extern SInt32 HIViewGetMaximum(HIViewRef inView);

/// Sets a view's greatest value.
extern OSStatus HIViewSetMaximum(HIViewRef inView, SInt32 inMaximum);

/// Answers how much of its content a view shows.
extern SInt32 HIViewGetViewSize(HIViewRef inView);

/// Sets how much of its content a view shows.
extern OSStatus HIViewSetViewSize(HIViewRef inView, SInt32 inViewSize);

/// Sets a view's text, or its title if it has none.
extern OSStatus HIViewSetText(HIViewRef inView, CFStringRef inText);

/// Copies a view's text, or its title; the caller releases it.
extern CFStringRef HIViewCopyText(HIViewRef inView);

/// Answers the view all of a window's others are in, or NULL.
extern HIViewRef HIViewGetRoot(WindowRef inWindow);

/// Answers whether a view is in a compositing window.
extern Boolean HIViewIsCompositingEnabled(HIViewRef inView);

/// Puts a view in another, in front of those there, with the frame it has.
extern OSStatus HIViewAddSubview(HIViewRef inParent, HIViewRef inNewChild);

/// Takes a view, with all in it, out of the view it is in.
extern OSStatus HIViewRemoveFromSuperview(HIViewRef inView);

/// Puts a view just above or below another in the same view, or all of them.
extern OSStatus HIViewSetZOrder(HIViewRef inView, HIViewZOrderOp inOp, HIViewRef inOther);

/// Gives a view's rectangle in the view it is in.
extern OSStatus HIViewGetFrame(HIViewRef inView, HIRect *outRect);

/// Moves and sizes a view in the view it is in.
extern OSStatus HIViewSetFrame(HIViewRef inView, const HIRect *inRect);

/// Gives a view's rectangle in its own coordinates.
extern OSStatus HIViewGetBounds(HIViewRef inView, HIRect *outRect);

/// Moves a view by a distance.
extern OSStatus HIViewMoveBy(HIViewRef inView, CGFloat inDX, CGFloat inDY);

/// Moves a view to a point of the view it is in.
extern OSStatus HIViewPlaceInSuperviewAt(HIViewRef inView, CGFloat inX, CGFloat inY);

/// Sets a view's own coordinates at its top left, moving what is in it.
extern OSStatus HIViewSetBoundsOrigin(HIViewRef inView, CGFloat inX, CGFloat inY);

/// Converts a point from one view's coordinates to another's; NULL is the window.
extern OSStatus HIViewConvertPoint(HIPoint *ioPoint, HIViewRef inSourceView, HIViewRef inDestView);

/// Converts a rectangle from one view's coordinates to another's; NULL is the window.
extern OSStatus HIViewConvertRect(HIRect *ioRect, HIViewRef inSourceView, HIViewRef inDestView);

/// Converts a region from one view's coordinates to another's; NULL is the window.
extern OSStatus HIViewConvertRegion(RgnHandle ioRgn, HIViewRef inSourceView, HIViewRef inDestView);

/// Gives the part of a view at a point of its coordinates.
extern OSStatus HIViewGetPartHit(HIViewRef inView, const HIPoint *inPoint, HIViewPartCode *outPart);

/// Gives the view in a view at a point, directly in it or the innermost, or NULL.
extern OSStatus HIViewGetSubviewHit(HIViewRef inView, const HIPoint *inPoint, Boolean inDeep, HIViewRef *outView);

/// Sets how a view is laid out as its superview or others beside it change.
extern OSStatus HIViewSetLayoutInfo(HIViewRef inView, const HILayoutInfo *inLayoutInfo);

/// Copies how a view is laid out into a version 0 record.
extern OSStatus HIViewGetLayoutInfo(HIViewRef inView, HILayoutInfo *outLayoutInfo);

/// Stops laying out a view and those in it.
extern OSStatus HIViewSuspendLayout(HIViewRef inView);

/// Lays out a view and those in it again, from the next change on.
extern OSStatus HIViewResumeLayout(HIViewRef inView);

/// Answers whether a view would be laid out, given all it is in.
extern Boolean HIViewIsLayoutActive(HIViewRef inView);

/// Answers whether only a view it is in keeps a view from being laid out.
extern Boolean HIViewIsLayoutLatentlyActive(HIViewRef inView);

/// Accepts a request to lay a view out now; it is already where its layout has it.
extern OSStatus HIViewApplyLayout(HIViewRef inView);

/// Gives a view's features.
extern OSStatus HIViewGetFeatures(HIViewRef inView, HIViewFeatures *outFeatures);

/// Sets and clears features of a view.
extern OSStatus HIViewChangeFeatures(HIViewRef inView, HIViewFeatures inFeaturesToSet, HIViewFeatures inFeaturesToClear);

/// Turns drawing of a view and those in it off, or on once for each time off.
extern OSStatus HIViewSetDrawingEnabled(HIViewRef inView, Boolean inEnabled);

/// Answers whether a view is drawn, given all it is in.
extern Boolean HIViewIsDrawingEnabled(HIViewRef inView);

/// Gives a part of a view the focus of its window; no part takes it away.
extern OSStatus HIViewSetFocus(HIViewRef inView, HIViewPartCode inPart, OptionBits inOptions);

/// Gives the view that has a window's focus, or NULL, and its part.
extern OSStatus HIViewGetFocus(WindowRef inWindow, HIViewRef *outView, HIViewPartCode *outPart);

/// Answers whether a view is to show that a part of it, or any for 0, has the focus.
extern Boolean HIViewShowsFocus(HIViewRef inView, HIViewPartCode inPart);

/// Moves the focus to the next view within a view, or back with the Shift key.
extern OSStatus HIViewAdvanceFocus(HIViewRef inRootForFocus, EventModifiers inModifiers);

/// Moves the focus as HIViewAdvanceFocus does, by kHIViewFocus options.
extern OSStatus HIViewAdvanceFocusWithOptions(HIViewRef inRootForFocus, UInt32 inModifiers, OptionBits inOptions);

/// Chooses the view beside one that the focus goes to after it; NULL chooses none.
extern OSStatus HIViewSetNextFocus(HIViewRef inView, HIViewRef inNextFocus);

/// Names the first view in one to have the focus, which changes nothing here.
extern OSStatus HIViewSetFirstSubViewFocus(HIViewRef inParent, HIViewRef inSubView);

/// Says that a view's structure has another shape, which is drawn again.
extern OSStatus HIViewReshapeStructure(HIViewRef inView);

/// Says that a region of a view is another one.
extern OSStatus HIViewRegionChanged(HIViewRef inView, HIViewPartCode inRegionCode);

/// Answers whether part of a view, or of one in it, is to be drawn again.
extern Boolean HIViewGetNeedsDisplay(HIViewRef inView);

/// Marks a view of a compositing window as needing to be drawn again, or not.
extern OSStatus HIViewSetNeedsDisplay(HIViewRef inView, Boolean inNeedsDisplay);

/// Marks a rectangle of a view, in its own coordinates.
extern OSStatus HIViewSetNeedsDisplayInRect(HIViewRef inView, const HIRect *inRect, Boolean inNeedsDisplay);

/// Marks a region of a view, in its own coordinates.
extern OSStatus HIViewSetNeedsDisplayInRegion(HIViewRef inView, RgnHandle inRgn, Boolean inNeedsDisplay);

/// Draws at once what is marked where a view is; without compositing, the view and all in it.
extern OSStatus HIViewRender(HIViewRef inView);

/// Moves the pixels of part of a view, or of all of it for NULL, and marks what that uncovers.
extern OSStatus HIViewScrollRect(HIViewRef inView, const HIRect *inRect, CGFloat inDX, CGFloat inDY);

/// Gives the innermost view in one that a mouse event is for. A view may keep it from those in it.
extern OSStatus HIViewGetViewForMouseEvent(HIViewRef inView, EventRef inEvent, HIViewRef *outView);

/// Tracks the mouse from a mouse down in a view, and sends the view's hit.
extern OSStatus HIViewClick(HIViewRef inView, EventRef inEvent);

/// Shows a part of a view of a compositing window pressed, and sends its hit as a click does.
extern OSStatus HIViewSimulateClick(HIViewRef inView, HIViewPartCode inPartToClick, UInt32 inModifiers, HIViewPartCode *outPartClicked);

/// Makes an area of a view that the view is told of the mouse entering and leaving. NULL is all of the view.
extern OSStatus HIViewNewTrackingArea(HIViewRef inView, HIShapeRef inShape, HIViewTrackingAreaID inID, HIViewTrackingAreaRef *outRef);

/// Gives a tracking area another shape. NULL is all of the view.
extern OSStatus HIViewChangeTrackingArea(HIViewTrackingAreaRef inArea, HIShapeRef inShape);

/// Gives the number a tracking area was made with.
extern OSStatus HIViewGetTrackingAreaID(HIViewTrackingAreaRef inArea, HIViewTrackingAreaID *outID);

/// Removes a tracking area, which otherwise goes with its view.
extern OSStatus HIViewDisposeTrackingArea(HIViewTrackingAreaRef inArea);

/// Asks a view, through its event handlers, for the smallest and largest sizes it can be.
extern OSStatus HIViewGetSizeConstraints(HIViewRef inView, HISize *outMinSize, HISize *outMaxSize);

/// Gives a view's best size where it is, and how far its text's baseline is from the bottom.
extern OSStatus HIViewGetOptimalBounds(HIViewRef inView, HIRect *outBounds, CGFloat *outBaseLineOffset);

/// Sets the font of a view's text. NULL is the view's own.
extern OSStatus HIViewSetTextFont(HIViewRef inView, HIViewPartCode inPart, CTFontRef inFont);

/// Sets the side a view's text is against.
extern OSStatus HIViewSetTextHorizontalFlush(HIViewRef inView, HIViewPartCode inPart, HIThemeTextHorizontalFlush inHFlush);

/// Sets whether a view's text is at the top, center or bottom.
extern OSStatus HIViewSetTextVerticalFlush(HIViewRef inView, HIViewPartCode inPart, HIThemeTextVerticalFlush inVFlush);

/// Sets where a view's text is cut when it doesn't fit.
extern OSStatus HIViewSetTextTruncation(HIViewRef inView, HIViewPartCode inPart, HIThemeTextTruncation inTrunc);

/// Sets the image a view shows. NULL is none.
extern OSStatus HIViewSetImageContent(HIViewRef inView, HIViewPartCode inPart, const HIViewContentInfo *inContent);

/// Gives the image a view shows. The caller releases it with HIViewReleaseImageContent.
extern OSStatus HIViewCopyImageContentWithSize(HIViewRef inView, HIViewPartCode inPart, ByteCount inContentSize, HIViewContentInfo *outContent);

/// Retains the object an image content names, if it is one that can be.
extern void HIViewRetainImageContent(const HIViewContentInfo *inContent);

/// Releases the object an image content names, and makes it no content.
extern void HIViewReleaseImageContent(HIViewContentInfo *ioContent);

/// Waits, up to a time, for the mouse, a modifier key or one of the program's own events, and gives what happened and where in the view. The caller releases the event.
extern OSStatus HIViewTrackMouseLocation(HIViewRef inView, OptionBits inOptions, EventTimeout inTimeout, ItemCount inClientEventCount, EventTypeSpec *inClientEventList, HIPoint *outWhere, UInt32 *outModifiers, EventRef *outEvent, MouseTrackingResult *outResult);

/// Gives the shape of a part of a view in its coordinates, which the caller releases.
extern OSStatus HIViewCopyShape(HIViewRef inView, HIViewPartCode inPart, HIShapeRef *outShape);

/// Waits, up to a time, for the mouse to go into or out of a shape of a view, or for a button, a modifier key or one of the program's own events. The caller releases the event.
extern OSStatus HIViewTrackMouseShape(HIViewRef inView, HIShapeRef inShape, Boolean *ioWasInShape, OptionBits inOptions, EventTimeout inTimeout, ItemCount inClientEventCount, EventTypeSpec *inClientEventList, UInt32 *outModifiers, EventRef *outEvent, MouseTrackingResult *outResult);

/// Marks a shape of a view as needing to be drawn, or as not needing it.
extern OSStatus HIViewSetNeedsDisplayInShape(HIViewRef inView, HIShapeRef inArea, Boolean inNeedsDisplay);

/// Marks a shape of a view and of all the views in it, as HIViewSetNeedsDisplayInShape does.
extern OSStatus HIViewSetSubviewsNeedDisplayInShape(HIViewRef inView, HIShapeRef inArea, Boolean inNeedsDisplay);

/// Makes an image of a view and the views in it, which the caller releases, and gives where the view is in the image, from its top left.
extern OSStatus HIViewCreateOffscreenImage(HIViewRef inView, OptionBits inOptions, HIRect *outFrame, CGImageRef *outImage);

/// Draws an image the right way up in a context whose y grows downwards, as a view's does.
extern OSStatus HIViewDrawCGImage(CGContextRef inContext, const HIRect *inBounds, CGImageRef inImage);

/// Makes an image with the disabled or the selected look of another, which the caller releases.
extern OSStatus HICreateTransformedCGImage(CGImageRef inImage, OptionBits inTransform, CGImageRef *outImage);

/// Sets a context's fill color to that of a view's text as the view is: active and enabled, or not.
extern OSStatus HIViewSetUpTextColor(HIViewRef inView, CGContextRef inContext);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __HIVIEW__ */
