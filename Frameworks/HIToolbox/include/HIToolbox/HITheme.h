/// HITheme: drawing the standard interface elements into a CoreGraphics context.
#ifndef __HITHEME__
#define __HITHEME__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// HI theme orientation values.
enum {
    /// HI theme orientation: normal.
    kHIThemeOrientationNormal = 0,
    /// HI theme orientation: inverted.
    kHIThemeOrientationInverted = 1
};

/// The HI theme orientation type.
typedef UInt32 HIThemeOrientation;

/// HI theme splitter adornment values.
enum {
    /// HI theme splitter adornment: none.
    kHIThemeSplitterAdornmentNone = 0,
    /// HI theme splitter adornment: metal.
    kHIThemeSplitterAdornmentMetal = 1
};

/// The HI theme splitter adornment type.
typedef UInt32 HIThemeSplitterAdornment;

/// HI theme grow box kind values.
enum {
    /// HI theme grow box kind: normal.
    kHIThemeGrowBoxKindNormal = 0,
    /// HI theme grow box kind: none.
    kHIThemeGrowBoxKindNone = 1
};

/// The HI theme grow box kind type.
typedef UInt32 HIThemeGrowBoxKind;

/// HI theme grow box size values.
enum {
    /// HI theme grow box size: normal.
    kHIThemeGrowBoxSizeNormal = 0,
    /// HI theme grow box size: small.
    kHIThemeGrowBoxSizeSmall = 1
};

/// The HI theme grow box size type.
typedef UInt32 HIThemeGrowBoxSize;

/// HI theme group box kind values.
enum {
    /// HI theme group box kind: primary.
    kHIThemeGroupBoxKindPrimary = 0,
    /// HI theme group box kind: secondary.
    kHIThemeGroupBoxKindSecondary = 1,
    /// HI theme group box kind: primary opaque.
    kHIThemeGroupBoxKindPrimaryOpaque = 3,
    /// HI theme group box kind: secondary opaque.
    kHIThemeGroupBoxKindSecondaryOpaque = 4
};

/// The HI theme group box kind type.
typedef UInt32 HIThemeGroupBoxKind;

/// HI theme header kind values.
enum {
    /// HI theme header kind: window.
    kHIThemeHeaderKindWindow = 0,
    /// HI theme header kind: list.
    kHIThemeHeaderKindList = 1
};

/// The HI theme header kind type.
typedef UInt32 HIThemeHeaderKind;

/// HI theme frame values.
enum {
    /// HI theme frame: text field square.
    kHIThemeFrameTextFieldSquare = 0,
    /// HI theme frame: list box.
    kHIThemeFrameListBox = 1,
    /// HI theme frame: text field round.
    kHIThemeFrameTextFieldRound = 1000,
    /// HI theme frame: text field round small.
    kHIThemeFrameTextFieldRoundSmall = 1001,
    /// HI theme frame: text field round mini.
    kHIThemeFrameTextFieldRoundMini = 1002
};

/// The HI theme frame kind type.
typedef UInt32 HIThemeFrameKind;

/// Constants.
enum {
    /// HI theme menu title draw condensed.
    kHIThemeMenuTitleDrawCondensed = 1 << 0
};

/// The layout of an HI scroll bar track info.
struct HIScrollBarTrackInfo {
    /// Version.
    UInt32 version;
    /// Enable state.
    ThemeTrackEnableState enableState;
    /// Press state.
    ThemeTrackPressState pressState;
    /// Viewsize.
    CGFloat viewsize;
};

/// The HI scroll bar track info record.
typedef struct HIScrollBarTrackInfo HIScrollBarTrackInfo;

/// The layout of an HI theme track draw info.
struct HIThemeTrackDrawInfo {
    /// Version.
    UInt32 version;
    /// Kind.
    ThemeTrackKind kind;
    /// Bounds.
    HIRect bounds;
    /// Min.
    SInt32 min;
    /// Max.
    SInt32 max;
    /// Value.
    SInt32 value;
    /// Reserved.
    UInt32 reserved;
    /// Attributes.
    ThemeTrackAttributes attributes;
    /// Enable state.
    ThemeTrackEnableState enableState;
    /// Filler 1.
    UInt8 filler1;
    union {
        /// Scrollbar.
        ScrollBarTrackInfo scrollbar;
        /// Slider.
        SliderTrackInfo slider;
        /// Progress.
        ProgressTrackInfo progress;
    /// Track info.
    } trackInfo;
};

/// The HI theme track draw info record.
typedef struct HIThemeTrackDrawInfo HIThemeTrackDrawInfo;

/// The layout of an HI theme animation time info.
struct HIThemeAnimationTimeInfo {
    /// Start.
    CFAbsoluteTime start;
    /// Current.
    CFAbsoluteTime current;
};

/// The HI theme animation time info record.
typedef struct HIThemeAnimationTimeInfo HIThemeAnimationTimeInfo;

/// The layout of an HI theme animation frame info.
struct HIThemeAnimationFrameInfo {
    /// Index.
    UInt32 index;
};

/// The HI theme animation frame info record.
typedef struct HIThemeAnimationFrameInfo HIThemeAnimationFrameInfo;

/// The layout of an HI theme button draw info.
struct HIThemeButtonDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Kind.
    ThemeButtonKind kind;
    /// Value.
    ThemeButtonValue value;
    /// Adornment.
    ThemeButtonAdornment adornment;
    union {
        /// Time.
        HIThemeAnimationTimeInfo time;
        /// Frame.
        HIThemeAnimationFrameInfo frame;
    /// Animation.
    } animation;
};

/// The HI theme button draw info record.
typedef struct HIThemeButtonDrawInfo HIThemeButtonDrawInfo;

/// A pointer to a HI theme button draw info.
typedef HIThemeButtonDrawInfo *HIThemeButtonDrawInfoPtr;

/// The layout of an HI theme splitter draw info.
struct HIThemeSplitterDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Adornment.
    HIThemeSplitterAdornment adornment;
};

/// The HI theme splitter draw info record.
typedef struct HIThemeSplitterDrawInfo HIThemeSplitterDrawInfo;

/// A pointer to a HI theme splitter draw info.
typedef HIThemeSplitterDrawInfo *HIThemeSplitterDrawInfoPtr;

/// HI theme tab adornment values.
enum {
    /// HI theme tab adornment: none.
    kHIThemeTabAdornmentNone = 0,
    /// HI theme tab adornment: focus.
    kHIThemeTabAdornmentFocus = (1 << 2),
    /// HI theme tab adornment: leading separator.
    kHIThemeTabAdornmentLeadingSeparator = (1 << 3),
    /// HI theme tab adornment: trailing separator.
    kHIThemeTabAdornmentTrailingSeparator = (1 << 4)
};

/// The HI theme tab adornment type.
typedef UInt32 HIThemeTabAdornment;

/// HI theme tab size values.
enum {
    /// HI theme tab size: normal.
    kHIThemeTabSizeNormal = 0,
    /// HI theme tab size: small.
    kHIThemeTabSizeSmall = 1,
    /// HI theme tab size: mini.
    kHIThemeTabSizeMini = 3
};

/// The HI theme tab size type.
typedef UInt32 HIThemeTabSize;

/// HI theme tab position values.
enum {
    /// HI theme tab position: first.
    kHIThemeTabPositionFirst = 0,
    /// HI theme tab position: middle.
    kHIThemeTabPositionMiddle = 1,
    /// HI theme tab position: last.
    kHIThemeTabPositionLast = 2,
    /// HI theme tab position: only.
    kHIThemeTabPositionOnly = 3
};

/// The HI theme tab position type.
typedef UInt32 HIThemeTabPosition;

/// Constants.
enum {
    /// HI theme tab kind normal.
    kHIThemeTabKindNormal = 0
};

/// The HI theme tab kind type.
typedef UInt32 HIThemeTabKind;

/// The layout of an HI theme tab draw info.
struct HIThemeTabDrawInfo {
    /// Version.
    UInt32 version;
    /// Style.
    ThemeTabStyle style;
    /// Direction.
    ThemeTabDirection direction;
    /// Size.
    HIThemeTabSize size;
    /// Adornment.
    HIThemeTabAdornment adornment;
    /// Kind.
    HIThemeTabKind kind;
    /// Position.
    HIThemeTabPosition position;
};

/// The HI theme tab draw info record.
typedef struct HIThemeTabDrawInfo HIThemeTabDrawInfo;

/// The layout of an HI theme tab draw info version zero.
struct HIThemeTabDrawInfoVersionZero {
    /// Version.
    UInt32 version;
    /// Style.
    ThemeTabStyle style;
    /// Direction.
    ThemeTabDirection direction;
    /// Size.
    HIThemeTabSize size;
    /// Adornment.
    HIThemeTabAdornment adornment;
};

/// The HI theme tab draw info version zero record.
typedef struct HIThemeTabDrawInfoVersionZero HIThemeTabDrawInfoVersionZero;

/// Constants.
enum {
    /// HI theme tab pane adornment normal.
    kHIThemeTabPaneAdornmentNormal = 0
};

/// The HI theme tab pane adornment type.
typedef UInt32 HIThemeTabPaneAdornment;

/// The layout of an HI theme tab pane draw info.
struct HIThemeTabPaneDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Direction.
    ThemeTabDirection direction;
    /// Size.
    HIThemeTabSize size;
    /// Kind.
    HIThemeTabKind kind;
    /// Adornment.
    HIThemeTabPaneAdornment adornment;
};

/// The HI theme tab pane draw info record.
typedef struct HIThemeTabPaneDrawInfo HIThemeTabPaneDrawInfo;

/// The layout of an HI theme tab pane draw info version zero.
struct HIThemeTabPaneDrawInfoVersionZero {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Direction.
    ThemeTabDirection direction;
    /// Size.
    HIThemeTabSize size;
};

/// The HI theme tab pane draw info version zero record.
typedef struct HIThemeTabPaneDrawInfoVersionZero HIThemeTabPaneDrawInfoVersionZero;

/// HI theme menu draw info version values.
enum {
    /// HI theme menu draw info version: zero.
    kHIThemeMenuDrawInfoVersionZero = 0,
    /// HI theme menu draw info version: one.
    kHIThemeMenuDrawInfoVersionOne = 1001
};

/// The layout of an HI theme menu draw info.
struct HIThemeMenuDrawInfo {
    /// Version.
    UInt32 version;
    /// Menu type.
    ThemeMenuType menuType;
    /// Reserved 1.
    unsigned long reserved1;
    /// Reserved 2.
    CGFloat reserved2;
    /// Menu direction.
    UInt32 menuDirection;
    /// Reserved 3.
    CGFloat reserved3;
    /// Reserved 4.
    CGFloat reserved4;
};

/// The HI theme menu draw info record.
typedef struct HIThemeMenuDrawInfo HIThemeMenuDrawInfo;

/// A pointer to a HI theme menu draw info.
typedef HIThemeMenuDrawInfo *HIThemeMenuDrawInfoPtr;

/// The layout of an HI theme menu draw info version zero.
struct HIThemeMenuDrawInfoVersionZero {
    /// Version.
    UInt32 version;
    /// Menu type.
    ThemeMenuType menuType;
};

/// The HI theme menu draw info version zero record.
typedef struct HIThemeMenuDrawInfoVersionZero HIThemeMenuDrawInfoVersionZero;

/// A pointer to a HI theme menu draw info version zero.
typedef HIThemeMenuDrawInfoVersionZero *HIThemeMenuDrawInfoVersionZeroPtr;

/// The layout of an HI theme menu item draw info.
struct HIThemeMenuItemDrawInfo {
    /// Version.
    UInt32 version;
    /// Item type.
    ThemeMenuItemType itemType;
    /// State.
    ThemeMenuState state;
};

/// The HI theme menu item draw info record.
typedef struct HIThemeMenuItemDrawInfo HIThemeMenuItemDrawInfo;

/// A pointer to a HI theme menu item draw info.
typedef HIThemeMenuItemDrawInfo *HIThemeMenuItemDrawInfoPtr;

/// The layout of an HI theme frame draw info.
struct HIThemeFrameDrawInfo {
    /// Version.
    UInt32 version;
    /// Kind.
    HIThemeFrameKind kind;
    /// State.
    ThemeDrawState state;
    /// Is focused.
    Boolean isFocused;
};

/// The HI theme frame draw info record.
typedef struct HIThemeFrameDrawInfo HIThemeFrameDrawInfo;

/// A pointer to a HI theme frame draw info.
typedef HIThemeFrameDrawInfo *HIThemeFrameDrawInfoPtr;

/// The layout of an HI theme group box draw info.
struct HIThemeGroupBoxDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Kind.
    HIThemeGroupBoxKind kind;
};

/// The HI theme group box draw info record.
typedef struct HIThemeGroupBoxDrawInfo HIThemeGroupBoxDrawInfo;

/// A pointer to a HI theme group box draw info.
typedef HIThemeGroupBoxDrawInfo *HIThemeGroupBoxDrawInfoPtr;

/// The layout of an HI theme grabber draw info.
struct HIThemeGrabberDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
};

/// The HI theme grabber draw info record.
typedef struct HIThemeGrabberDrawInfo HIThemeGrabberDrawInfo;

/// A pointer to a HI theme grabber draw info.
typedef HIThemeGrabberDrawInfo *HIThemeGrabberDrawInfoPtr;

/// The layout of an HI theme placard draw info.
struct HIThemePlacardDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
};

/// The HI theme placard draw info record.
typedef struct HIThemePlacardDrawInfo HIThemePlacardDrawInfo;

/// A pointer to a HI theme placard draw info.
typedef HIThemePlacardDrawInfo *HIThemePlacardDrawInfoPtr;

/// The layout of an HI theme header draw info.
struct HIThemeHeaderDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Kind.
    HIThemeHeaderKind kind;
};

/// The HI theme header draw info record.
typedef struct HIThemeHeaderDrawInfo HIThemeHeaderDrawInfo;

/// A pointer to a HI theme header draw info.
typedef HIThemeHeaderDrawInfo *HIThemeHeaderDrawInfoPtr;

/// The layout of an HI theme menu bar draw info.
struct HIThemeMenuBarDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeMenuBarState state;
    /// Attributes.
    OptionBits attributes;
};

/// The HI theme menu bar draw info record.
typedef struct HIThemeMenuBarDrawInfo HIThemeMenuBarDrawInfo;

/// A pointer to a HI theme menu bar draw info.
typedef HIThemeMenuBarDrawInfo *HIThemeMenuBarDrawInfoPtr;

/// The layout of an HI theme menu title draw info.
struct HIThemeMenuTitleDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeMenuState state;
    /// Attributes.
    OptionBits attributes;
    /// Condensed title extra.
    CGFloat condensedTitleExtra;
};

/// The HI theme menu title draw info record.
typedef struct HIThemeMenuTitleDrawInfo HIThemeMenuTitleDrawInfo;

/// A pointer to a HI theme menu title draw info.
typedef HIThemeMenuTitleDrawInfo *HIThemeMenuTitleDrawInfoPtr;

/// The layout of an HI theme tick mark draw info.
struct HIThemeTickMarkDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
};

/// The HI theme tick mark draw info record.
typedef struct HIThemeTickMarkDrawInfo HIThemeTickMarkDrawInfo;

/// A pointer to a HI theme tick mark draw info.
typedef HIThemeTickMarkDrawInfo *HIThemeTickMarkDrawInfoPtr;

/// The layout of an HI theme window draw info.
struct HIThemeWindowDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Window type.
    ThemeWindowType windowType;
    /// Attributes.
    ThemeWindowAttributes attributes;
    /// Title height.
    CGFloat titleHeight;
    /// Title width.
    CGFloat titleWidth;
};

/// The HI theme window draw info record.
typedef struct HIThemeWindowDrawInfo HIThemeWindowDrawInfo;

/// A pointer to a HI theme window draw info.
typedef HIThemeWindowDrawInfo *HIThemeWindowDrawInfoPtr;

/// The layout of an HI theme window widget draw info.
struct HIThemeWindowWidgetDrawInfo {
    /// Version.
    UInt32 version;
    /// Widget state.
    ThemeDrawState widgetState;
    /// Widget type.
    ThemeTitleBarWidget widgetType;
    /// Window state.
    ThemeDrawState windowState;
    /// Window type.
    ThemeWindowType windowType;
    /// Attributes.
    ThemeWindowAttributes attributes;
    /// Title height.
    CGFloat titleHeight;
    /// Title width.
    CGFloat titleWidth;
};

/// The HI theme window widget draw info record.
typedef struct HIThemeWindowWidgetDrawInfo HIThemeWindowWidgetDrawInfo;

/// A pointer to a HI theme window widget draw info.
typedef HIThemeWindowWidgetDrawInfo *HIThemeWindowWidgetDrawInfoPtr;

/// The layout of an HI theme separator draw info.
struct HIThemeSeparatorDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
};

/// The HI theme separator draw info record.
typedef struct HIThemeSeparatorDrawInfo HIThemeSeparatorDrawInfo;

/// A pointer to a HI theme separator draw info.
typedef HIThemeSeparatorDrawInfo *HIThemeSeparatorDrawInfoPtr;

/// The layout of an HI theme scroll bar delimiters draw info.
struct HIThemeScrollBarDelimitersDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Window type.
    ThemeWindowType windowType;
    /// Attributes.
    ThemeWindowAttributes attributes;
};

/// The HI theme scroll bar delimiters draw info record.
typedef struct HIThemeScrollBarDelimitersDrawInfo HIThemeScrollBarDelimitersDrawInfo;

/// A pointer to a HI theme scroll bar delimiters draw info.
typedef HIThemeScrollBarDelimitersDrawInfo *HIThemeScrollBarDelimitersDrawInfoPtr;

/// The layout of an HI theme chasing arrows draw info.
struct HIThemeChasingArrowsDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Index.
    UInt32 index;
};

/// The HI theme chasing arrows draw info record.
typedef struct HIThemeChasingArrowsDrawInfo HIThemeChasingArrowsDrawInfo;

/// A pointer to a HI theme chasing arrows draw info.
typedef HIThemeChasingArrowsDrawInfo *HIThemeChasingArrowsDrawInfoPtr;

/// The layout of an HI theme popup arrow draw info.
struct HIThemePopupArrowDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Orientation.
    ThemeArrowOrientation orientation;
    /// Size.
    ThemePopupArrowSize size;
};

/// The HI theme popup arrow draw info record.
typedef struct HIThemePopupArrowDrawInfo HIThemePopupArrowDrawInfo;

/// A pointer to a HI theme popup arrow draw info.
typedef HIThemePopupArrowDrawInfo *HIThemePopupArrowDrawInfoPtr;

/// The layout of an HI theme grow box draw info.
struct HIThemeGrowBoxDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Kind.
    HIThemeGrowBoxKind kind;
    /// Direction.
    ThemeGrowDirection direction;
    /// Size.
    HIThemeGrowBoxSize size;
};

/// The HI theme grow box draw info record.
typedef struct HIThemeGrowBoxDrawInfo HIThemeGrowBoxDrawInfo;

/// A pointer to a HI theme grow box draw info.
typedef HIThemeGrowBoxDrawInfo *HIThemeGrowBoxDrawInfoPtr;

/// The layout of an HI theme background draw info.
struct HIThemeBackgroundDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Kind.
    ThemeBackgroundKind kind;
};

/// The HI theme background draw info record.
typedef struct HIThemeBackgroundDrawInfo HIThemeBackgroundDrawInfo;

/// A pointer to a HI theme background draw info.
typedef HIThemeBackgroundDrawInfo *HIThemeBackgroundDrawInfoPtr;

/// Draws button (HI theme).
extern OSStatus HIThemeDrawButton(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outLabelRect) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets button shape (HI theme).
extern OSStatus HIThemeGetButtonShape(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets button content bounds (HI theme).
extern OSStatus HIThemeGetButtonContentBounds(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIRect *outBounds) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets button background bounds (HI theme).
extern OSStatus HIThemeGetButtonBackgroundBounds(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIRect *outBounds) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws chasing arrows (HI theme).
extern OSStatus HIThemeDrawChasingArrows(const HIRect *inBounds, const HIThemeChasingArrowsDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws popup arrow (HI theme).
extern OSStatus HIThemeDrawPopupArrow(const HIRect *inBounds, const HIThemePopupArrowDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws menu bar background (HI theme).
extern OSStatus HIThemeDrawMenuBarBackground(const HIRect *inBounds, const HIThemeMenuBarDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws menu title (HI theme).
extern OSStatus HIThemeDrawMenuTitle(const HIRect *inMenuBarRect, const HIRect *inTitleRect, const HIThemeMenuTitleDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outLabelRect) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws menu background (HI theme).
extern OSStatus HIThemeDrawMenuBackground(const HIRect *inMenuRect, const HIThemeMenuDrawInfo *inMenuDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws menu item (HI theme).
extern OSStatus HIThemeDrawMenuItem(const HIRect *inMenuRect, const HIRect *inItemRect, const HIThemeMenuItemDrawInfo *inItemDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outContentRect) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws menu separator (HI theme).
extern OSStatus HIThemeDrawMenuSeparator(const HIRect *inMenuRect, const HIRect *inItemRect, const HIThemeMenuItemDrawInfo *inItemDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets menu background shape (HI theme).
extern OSStatus HIThemeGetMenuBackgroundShape(const HIRect *inMenuRect, const HIThemeMenuDrawInfo *inMenuDrawInfo, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// HI theme segment position values.
enum {
    /// HI theme segment position: first.
    kHIThemeSegmentPositionFirst = 0,
    /// HI theme segment position: middle.
    kHIThemeSegmentPositionMiddle = 1,
    /// HI theme segment position: last.
    kHIThemeSegmentPositionLast = 2,
    /// HI theme segment position: only.
    kHIThemeSegmentPositionOnly = 3
};

/// The HI theme segment position type.
typedef UInt32 HIThemeSegmentPosition;

/// HI theme segment kind values.
enum {
    /// HI theme segment kind: normal.
    kHIThemeSegmentKindNormal = 0,
    /// HI theme segment kind: textured.
    kHIThemeSegmentKindTextured = 1,
    /// HI theme segment kind: inset.
    kHIThemeSegmentKindInset = kHIThemeSegmentKindTextured
};

/// The HI theme segment kind type.
typedef UInt32 HIThemeSegmentKind;

/// HI theme segment size values.
enum {
    /// HI theme segment size: normal.
    kHIThemeSegmentSizeNormal = 0,
    /// HI theme segment size: small.
    kHIThemeSegmentSizeSmall = 1,
    /// HI theme segment size: mini.
    kHIThemeSegmentSizeMini = 3
};

/// The HI theme segment size type.
typedef UInt32 HIThemeSegmentSize;

/// HI theme segment adornment values.
enum {
    /// HI theme segment adornment: none.
    kHIThemeSegmentAdornmentNone = 0,
    /// HI theme segment adornment: focus.
    kHIThemeSegmentAdornmentFocus = (1 << 2),
    /// HI theme segment adornment: leading separator.
    kHIThemeSegmentAdornmentLeadingSeparator = (1 << 3),
    /// HI theme segment adornment: trailing separator.
    kHIThemeSegmentAdornmentTrailingSeparator = (1 << 4)
};

/// The HI theme segment adornment type.
typedef UInt32 HIThemeSegmentAdornment;

/// The layout of an HI theme segment draw info.
struct HIThemeSegmentDrawInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Value.
    ThemeButtonValue value;
    /// Size.
    HIThemeSegmentSize size;
    /// Kind.
    HIThemeSegmentKind kind;
    /// Position.
    HIThemeSegmentPosition position;
    /// Adornment.
    HIThemeSegmentAdornment adornment;
};

/// The HI theme segment draw info record.
typedef struct HIThemeSegmentDrawInfo HIThemeSegmentDrawInfo;

/// A pointer to a HI theme segment draw info.
typedef HIThemeSegmentDrawInfo *HIThemeSegmentDrawInfoPtr;

/// Draws segment (HI theme).
extern OSStatus HIThemeDrawSegment(const HIRect *inBounds, const HIThemeSegmentDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Draws tab pane (HI theme).
extern OSStatus HIThemeDrawTabPane(const HIRect *inRect, const HIThemeTabPaneDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws tab (HI theme).
extern OSStatus HIThemeDrawTab(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outLabelRect) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets tab pane draw shape (HI theme).
extern OSStatus HIThemeGetTabPaneDrawShape(const HIRect *inRect, ThemeTabDirection inDirection, HIThemeTabSize inTabSize, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets tab pane content shape (HI theme).
extern OSStatus HIThemeGetTabPaneContentShape(const HIRect *inRect, ThemeTabDirection inDirection, HIThemeTabSize inTabSize, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets tab draw shape (HI theme).
extern OSStatus HIThemeGetTabDrawShape(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets tab shape (HI theme).
extern OSStatus HIThemeGetTabShape(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// HI theme text truncation values.
enum {
    /// HI theme text truncation: none.
    kHIThemeTextTruncationNone = 0,
    /// HI theme text truncation: middle.
    kHIThemeTextTruncationMiddle = 1,
    /// HI theme text truncation: end.
    kHIThemeTextTruncationEnd = 2,
    /// HI theme text truncation: default.
    kHIThemeTextTruncationDefault = 3
};

/// The HI theme text truncation type.
typedef UInt32 HIThemeTextTruncation;

/// HI theme text horizontal flush values.
enum {
    /// HI theme text horizontal flush: left.
    kHIThemeTextHorizontalFlushLeft = 0,
    /// HI theme text horizontal flush: center.
    kHIThemeTextHorizontalFlushCenter = 1,
    /// HI theme text horizontal flush: right.
    kHIThemeTextHorizontalFlushRight = 2,
    /// HI theme text horizontal flush: default.
    kHIThemeTextHorizontalFlushDefault = 3
};

/// The HI theme text horizontal flush type.
typedef UInt32 HIThemeTextHorizontalFlush;

/// HI theme text vertical flush values.
enum {
    /// HI theme text vertical flush: top.
    kHIThemeTextVerticalFlushTop = 0,
    /// HI theme text vertical flush: center.
    kHIThemeTextVerticalFlushCenter = 1,
    /// HI theme text vertical flush: bottom.
    kHIThemeTextVerticalFlushBottom = 2,
    /// HI theme text vertical flush: default.
    kHIThemeTextVerticalFlushDefault = 3
};

/// The HI theme text vertical flush type.
typedef UInt32 HIThemeTextVerticalFlush;

/// HI theme text box option values.
enum {
    /// HI theme text box option: none.
    kHIThemeTextBoxOptionNone = 0,
    /// HI theme text box option: strongly vertical.
    kHIThemeTextBoxOptionStronglyVertical = (1 << 1),
    /// HI theme text box option: engraved.
    kHIThemeTextBoxOptionEngraved = (1 << 2),
    /// HI theme text box option: dont clip.
    kHIThemeTextBoxOptionDontClip = (1 << 18)
};

/// The HI theme text box options type.
typedef OptionBits HIThemeTextBoxOptions;

/// HI theme text info version values.
enum {
    /// HI theme text info version: zero.
    kHIThemeTextInfoVersionZero = 0,
    /// HI theme text info version: one.
    kHIThemeTextInfoVersionOne = 1
};

/// The layout of an HI theme text info.
struct HIThemeTextInfo {
    /// Version.
    UInt32 version;
    /// State.
    ThemeDrawState state;
    /// Font ID.
    ThemeFontID fontID;
    /// Horizontal flushness.
    HIThemeTextHorizontalFlush horizontalFlushness;
    /// Vertical flushness.
    HIThemeTextVerticalFlush verticalFlushness;
    /// Options.
    HIThemeTextBoxOptions options;
    /// Truncation position.
    HIThemeTextTruncation truncationPosition;
    /// Truncation max lines.
    UInt32 truncationMaxLines;
    /// Truncation happened.
    Boolean truncationHappened;
    /// Filler 1.
    UInt8 filler1;
    /// Font.
    CTFontRef font;
};

/// The HI theme text info record.
typedef struct HIThemeTextInfo HIThemeTextInfo;

/// Gets text dimensions (HI theme).
extern OSStatus HIThemeGetTextDimensions(CFTypeRef inString, CGFloat inWidth, HIThemeTextInfo *inTextInfo, CGFloat *outWidth, CGFloat *outHeight, CGFloat *outBaseline) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws text box (HI theme).
extern OSStatus HIThemeDrawTextBox(CFTypeRef inString, const HIRect *inBounds, HIThemeTextInfo *inTextInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets UI font type (HI theme).
extern CTFontUIFontType HIThemeGetUIFontType(ThemeFontID inFontID) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Draws track (HI theme).
extern OSStatus HIThemeDrawTrack(const HIThemeTrackDrawInfo *inDrawInfo, const HIRect *inGhostRect, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws track tick marks (HI theme).
extern OSStatus HIThemeDrawTrackTickMarks(const HIThemeTrackDrawInfo *inDrawInfo, ItemCount inNumTicks, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws tick mark (HI theme).
extern OSStatus HIThemeDrawTickMark(const HIRect *inBounds, const HIThemeTickMarkDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track thumb shape (HI theme).
extern OSStatus HIThemeGetTrackThumbShape(const HIThemeTrackDrawInfo *inDrawInfo, HIShapeRef *outThumbShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Tests track (HI theme hit).
extern Boolean HIThemeHitTestTrack(const HIThemeTrackDrawInfo *inDrawInfo, const HIPoint *inMousePoint, ControlPartCode *outPartHit) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track bounds (HI theme).
extern OSStatus HIThemeGetTrackBounds(const HIThemeTrackDrawInfo *inDrawInfo, HIRect *outBounds) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track part bounds (HI theme).
extern OSStatus HIThemeGetTrackPartBounds(const HIThemeTrackDrawInfo *inDrawInfo, ControlPartCode inPartCode, HIRect *outPartBounds) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track parts (HI theme).
extern OSStatus HIThemeGetTrackParts(const HIThemeTrackDrawInfo *inDrawInfo, UInt32 *outNumberOfParts, UInt32 inMaxParts, ControlPartCode *ioPartsBuffer) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track drag rect (HI theme).
extern OSStatus HIThemeGetTrackDragRect(const HIThemeTrackDrawInfo *inDrawInfo, HIRect *outDragRect) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track thumb position from offset (HI theme).
extern OSStatus HIThemeGetTrackThumbPositionFromOffset(const HIThemeTrackDrawInfo *inDrawInfo, const HIPoint *inThumbOffset, CGFloat *outRelativePosition) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track thumb position from bounds (HI theme).
extern OSStatus HIThemeGetTrackThumbPositionFromBounds(const HIThemeTrackDrawInfo *inDrawInfo, const HIRect *inThumbBounds, CGFloat *outRelativePosition) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets track live value (HI theme).
extern OSStatus HIThemeGetTrackLiveValue(const HIThemeTrackDrawInfo *inDrawInfo, CGFloat inRelativePosition, SInt32 *outValue) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets scroll bar track rect (HI theme).
extern OSStatus HIThemeGetScrollBarTrackRect(const HIRect *inBounds, const HIScrollBarTrackInfo *inTrackInfo, Boolean inIsHoriz, HIRect *outTrackBounds) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Tests scroll bar arrows (HI theme hit).
extern Boolean HIThemeHitTestScrollBarArrows(const HIRect *inScrollBarBounds, const HIScrollBarTrackInfo *inTrackInfo, Boolean inIsHoriz, const HIPoint *inPtHit, HIRect *outTrackBounds, ControlPartCode *outPartCode) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws scroll bar delimiters (HI theme).
extern OSStatus HIThemeDrawScrollBarDelimiters(const HIRect *inContRect, const HIThemeScrollBarDelimitersDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws window frame (HI theme).
extern OSStatus HIThemeDrawWindowFrame(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation, HIRect *outTitleRect) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws title bar widget (HI theme).
extern OSStatus HIThemeDrawTitleBarWidget(const HIRect *inContRect, const HIThemeWindowWidgetDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws grow box (HI theme).
extern OSStatus HIThemeDrawGrowBox(const HIPoint *inOrigin, const HIThemeGrowBoxDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets grow box bounds (HI theme).
extern OSStatus HIThemeGetGrowBoxBounds(const HIPoint *inOrigin, const HIThemeGrowBoxDrawInfo *inDrawInfo, HIRect *outBounds) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets window shape (HI theme).
extern OSStatus HIThemeGetWindowShape(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, WindowRegionCode inWinRegion, HIShapeRef *outShape) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Gets window region hit (HI theme).
extern Boolean HIThemeGetWindowRegionHit(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, const HIPoint *inPoint, WindowRegionCode *outRegionHit) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws frame (HI theme).
extern OSStatus HIThemeDrawFrame(const HIRect *inRect, const HIThemeFrameDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws group box (HI theme).
extern OSStatus HIThemeDrawGroupBox(const HIRect *inRect, const HIThemeGroupBoxDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws generic well (HI theme).
extern OSStatus HIThemeDrawGenericWell(const HIRect *inRect, const HIThemeButtonDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws pane splitter (HI theme).
extern OSStatus HIThemeDrawPaneSplitter(const HIRect *inRect, const HIThemeSplitterDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws grabber (HI theme).
extern OSStatus HIThemeDrawGrabber(const HIRect *inRect, const HIThemeGrabberDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws placard (HI theme).
extern OSStatus HIThemeDrawPlacard(const HIRect *inRect, const HIThemePlacardDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws header (HI theme).
extern OSStatus HIThemeDrawHeader(const HIRect *inRect, const HIThemeHeaderDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws focus rect (HI theme).
extern OSStatus HIThemeDrawFocusRect(const HIRect *inRect, Boolean inHasFocus, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// HI theme focus ring values.
enum {
    /// HI theme focus ring: only.
    kHIThemeFocusRingOnly = 0,
    /// HI theme focus ring: above.
    kHIThemeFocusRingAbove = 1,
    /// HI theme focus ring: below.
    kHIThemeFocusRingBelow = 2
};

/// The HI theme focus ring type.
typedef UInt32 HIThemeFocusRing;

/// Begins focus (HI theme).
extern OSStatus HIThemeBeginFocus(CGContextRef inContext, HIThemeFocusRing inRing, void *inReserved) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Ends focus (HI theme).
extern OSStatus HIThemeEndFocus(CGContextRef inContext) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Draws separator (HI theme).
extern OSStatus HIThemeDrawSeparator(const HIRect *inRect, const HIThemeSeparatorDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Sets fill (HI theme).
extern OSStatus HIThemeSetFill(ThemeBrush inBrush, void *inInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Sets stroke (HI theme).
extern OSStatus HIThemeSetStroke(ThemeBrush inBrush, void *inInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Sets text fill (HI theme).
extern OSStatus HIThemeSetTextFill(ThemeTextColor inColor, void *inInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Applies background (HI theme).
extern OSStatus HIThemeApplyBackground(const HIRect *inBounds, const HIThemeBackgroundDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Draws background (HI theme).
extern OSStatus HIThemeDrawBackground(const HIRect *inBounds, const HIThemeBackgroundDrawInfo *inDrawInfo, CGContextRef inContext, HIThemeOrientation inOrientation) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Creates CG color (HI theme brush).
extern OSStatus HIThemeBrushCreateCGColor(ThemeBrush inBrush, CGColorRef *outColor) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Gets text color for theme brush (HI theme).
extern OSStatus HIThemeGetTextColorForThemeBrush(ThemeBrush inBrush, Boolean inWindowIsActive, ThemeTextColor *outColor) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Gets theme menu separator height.
extern OSStatus GetThemeMenuSeparatorHeight(SInt16 *outHeight) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets theme menu item extra.
extern OSStatus GetThemeMenuItemExtra(ThemeMenuItemType inItemType, SInt16 *outHeight, SInt16 *outWidth) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets theme menu title extra.
extern OSStatus GetThemeMenuTitleExtra(SInt16 *outWidth, Boolean inIsSquished) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Theme metric values.
enum {
    /// Theme metric: scroll bar width.
    kThemeMetricScrollBarWidth = 0,
    /// Theme metric: small scroll bar width.
    kThemeMetricSmallScrollBarWidth = 1,
    /// Theme metric: check box height.
    kThemeMetricCheckBoxHeight = 2,
    /// Theme metric: radio button height.
    kThemeMetricRadioButtonHeight = 3,
    /// Theme metric: edit text whitespace.
    kThemeMetricEditTextWhitespace = 4,
    /// Theme metric: edit text frame outset.
    kThemeMetricEditTextFrameOutset = 5,
    /// Theme metric: list box frame outset.
    kThemeMetricListBoxFrameOutset = 6,
    /// Theme metric: focus rect outset.
    kThemeMetricFocusRectOutset = 7,
    /// Theme metric: image well thickness.
    kThemeMetricImageWellThickness = 8,
    /// Theme metric: scroll bar overlap.
    kThemeMetricScrollBarOverlap = 9,
    /// Theme metric: large tab height.
    kThemeMetricLargeTabHeight = 10,
    /// Theme metric: large tab caps width.
    kThemeMetricLargeTabCapsWidth = 11,
    /// Theme metric: tab frame overlap.
    kThemeMetricTabFrameOverlap = 12,
    /// Theme metric: tab indent or style.
    kThemeMetricTabIndentOrStyle = 13,
    /// Theme metric: tab overlap.
    kThemeMetricTabOverlap = 14,
    /// Theme metric: small tab height.
    kThemeMetricSmallTabHeight = 15,
    /// Theme metric: small tab caps width.
    kThemeMetricSmallTabCapsWidth = 16,
    /// Theme metric: push button height.
    kThemeMetricPushButtonHeight = 19,
    /// Theme metric: list header height.
    kThemeMetricListHeaderHeight = 20,
    /// Theme metric: disclosure triangle height.
    kThemeMetricDisclosureTriangleHeight = 25,
    /// Theme metric: disclosure triangle width.
    kThemeMetricDisclosureTriangleWidth = 26,
    /// Theme metric: little arrows height.
    kThemeMetricLittleArrowsHeight = 27,
    /// Theme metric: little arrows width.
    kThemeMetricLittleArrowsWidth = 28,
    /// Theme metric: popup button height.
    kThemeMetricPopupButtonHeight = 30,
    /// Theme metric: small popup button height.
    kThemeMetricSmallPopupButtonHeight = 31,
    /// Theme metric: large progress bar thickness.
    kThemeMetricLargeProgressBarThickness = 32,
    /// Theme metric: pull down height.
    kThemeMetricPullDownHeight = 33,
    /// Theme metric: small pull down height.
    kThemeMetricSmallPullDownHeight = 34,
    /// Theme metric: resize control height.
    kThemeMetricResizeControlHeight = 38,
    /// Theme metric: small resize control height.
    kThemeMetricSmallResizeControlHeight = 39,
    /// Theme metric: h slider height.
    kThemeMetricHSliderHeight = 41,
    /// Theme metric: h slider tick height.
    kThemeMetricHSliderTickHeight = 42,
    /// Theme metric: v slider width.
    kThemeMetricVSliderWidth = 45,
    /// Theme metric: v slider tick width.
    kThemeMetricVSliderTickWidth = 46,
    /// Theme metric: title bar controls height.
    kThemeMetricTitleBarControlsHeight = 49,
    /// Theme metric: check box width.
    kThemeMetricCheckBoxWidth = 50,
    /// Theme metric: radio button width.
    kThemeMetricRadioButtonWidth = 52,
    /// Theme metric: normal progress bar thickness.
    kThemeMetricNormalProgressBarThickness = 58,
    /// Theme metric: progress bar shadow outset.
    kThemeMetricProgressBarShadowOutset = 59,
    /// Theme metric: small progress bar shadow outset.
    kThemeMetricSmallProgressBarShadowOutset = 60,
    /// Theme metric: primary group box content inset.
    kThemeMetricPrimaryGroupBoxContentInset = 61,
    /// Theme metric: secondary group box content inset.
    kThemeMetricSecondaryGroupBoxContentInset = 62,
    /// Theme metric: menu mark column width.
    kThemeMetricMenuMarkColumnWidth = 63,
    /// Theme metric: menu excluded mark column width.
    kThemeMetricMenuExcludedMarkColumnWidth = 64,
    /// Theme metric: menu mark indent.
    kThemeMetricMenuMarkIndent = 65,
    /// Theme metric: menu text leading edge margin.
    kThemeMetricMenuTextLeadingEdgeMargin = 66,
    /// Theme metric: menu text trailing edge margin.
    kThemeMetricMenuTextTrailingEdgeMargin = 67,
    /// Theme metric: menu indent width.
    kThemeMetricMenuIndentWidth = 68,
    /// Theme metric: menu icon trailing edge margin.
    kThemeMetricMenuIconTrailingEdgeMargin = 69
};

/// Theme metric values.
enum {
    /// Theme metric: disclosure button height.
    kThemeMetricDisclosureButtonHeight = 17,
    /// Theme metric: round button size.
    kThemeMetricRoundButtonSize = 18,
    /// Theme metric: small check box height.
    kThemeMetricSmallCheckBoxHeight = 21,
    /// Theme metric: disclosure button width.
    kThemeMetricDisclosureButtonWidth = 22,
    /// Theme metric: small disclosure button height.
    kThemeMetricSmallDisclosureButtonHeight = 23,
    /// Theme metric: small disclosure button width.
    kThemeMetricSmallDisclosureButtonWidth = 24,
    /// Theme metric: pane splitter height.
    kThemeMetricPaneSplitterHeight = 29,
    /// Theme metric: small push button height.
    kThemeMetricSmallPushButtonHeight = 35,
    /// Theme metric: small radio button height.
    kThemeMetricSmallRadioButtonHeight = 36,
    /// Theme metric: relevance indicator height.
    kThemeMetricRelevanceIndicatorHeight = 37,
    /// Theme metric: large round button size.
    kThemeMetricLargeRoundButtonSize = 40,
    /// Theme metric: small h slider height.
    kThemeMetricSmallHSliderHeight = 43,
    /// Theme metric: small h slider tick height.
    kThemeMetricSmallHSliderTickHeight = 44,
    /// Theme metric: small v slider width.
    kThemeMetricSmallVSliderWidth = 47,
    /// Theme metric: small v slider tick width.
    kThemeMetricSmallVSliderTickWidth = 48,
    /// Theme metric: small check box width.
    kThemeMetricSmallCheckBoxWidth = 51,
    /// Theme metric: small radio button width.
    kThemeMetricSmallRadioButtonWidth = 53,
    /// Theme metric: small h slider min thumb width.
    kThemeMetricSmallHSliderMinThumbWidth = 54,
    /// Theme metric: small v slider min thumb height.
    kThemeMetricSmallVSliderMinThumbHeight = 55,
    /// Theme metric: small h slider tick offset.
    kThemeMetricSmallHSliderTickOffset = 56,
    /// Theme metric: small v slider tick offset.
    kThemeMetricSmallVSliderTickOffset = 57
};

/// Theme metric values.
enum {
    /// Theme metric: combo box large bottom shadow offset.
    kThemeMetricComboBoxLargeBottomShadowOffset = 70,
    /// Theme metric: combo box large right shadow offset.
    kThemeMetricComboBoxLargeRightShadowOffset = 71,
    /// Theme metric: combo box small bottom shadow offset.
    kThemeMetricComboBoxSmallBottomShadowOffset = 72,
    /// Theme metric: combo box small right shadow offset.
    kThemeMetricComboBoxSmallRightShadowOffset = 73,
    /// Theme metric: combo box large disclosure width.
    kThemeMetricComboBoxLargeDisclosureWidth = 74,
    /// Theme metric: combo box small disclosure width.
    kThemeMetricComboBoxSmallDisclosureWidth = 75,
    /// Theme metric: round text field content inset left.
    kThemeMetricRoundTextFieldContentInsetLeft = 76,
    /// Theme metric: round text field content inset right.
    kThemeMetricRoundTextFieldContentInsetRight = 77,
    /// Theme metric: round text field content inset bottom.
    kThemeMetricRoundTextFieldContentInsetBottom = 78,
    /// Theme metric: round text field content inset top.
    kThemeMetricRoundTextFieldContentInsetTop = 79,
    /// Theme metric: round text field content height.
    kThemeMetricRoundTextFieldContentHeight = 80,
    /// Theme metric: combo box mini bottom shadow offset.
    kThemeMetricComboBoxMiniBottomShadowOffset = 81,
    /// Theme metric: combo box mini disclosure width.
    kThemeMetricComboBoxMiniDisclosureWidth = 82,
    /// Theme metric: combo box mini right shadow offset.
    kThemeMetricComboBoxMiniRightShadowOffset = 83,
    /// Theme metric: little arrows mini height.
    kThemeMetricLittleArrowsMiniHeight = 84,
    /// Theme metric: little arrows mini width.
    kThemeMetricLittleArrowsMiniWidth = 85,
    /// Theme metric: little arrows small height.
    kThemeMetricLittleArrowsSmallHeight = 86,
    /// Theme metric: little arrows small width.
    kThemeMetricLittleArrowsSmallWidth = 87,
    /// Theme metric: mini check box height.
    kThemeMetricMiniCheckBoxHeight = 88,
    /// Theme metric: mini check box width.
    kThemeMetricMiniCheckBoxWidth = 89,
    /// Theme metric: mini disclosure button height.
    kThemeMetricMiniDisclosureButtonHeight = 90,
    /// Theme metric: mini disclosure button width.
    kThemeMetricMiniDisclosureButtonWidth = 91,
    /// Theme metric: mini h slider height.
    kThemeMetricMiniHSliderHeight = 92,
    /// Theme metric: mini h slider min thumb width.
    kThemeMetricMiniHSliderMinThumbWidth = 93,
    /// Theme metric: mini h slider tick height.
    kThemeMetricMiniHSliderTickHeight = 94,
    /// Theme metric: mini h slider tick offset.
    kThemeMetricMiniHSliderTickOffset = 95,
    /// Theme metric: mini popup button height.
    kThemeMetricMiniPopupButtonHeight = 96,
    /// Theme metric: mini pull down height.
    kThemeMetricMiniPullDownHeight = 97,
    /// Theme metric: mini push button height.
    kThemeMetricMiniPushButtonHeight = 98,
    /// Theme metric: mini radio button height.
    kThemeMetricMiniRadioButtonHeight = 99,
    /// Theme metric: mini radio button width.
    kThemeMetricMiniRadioButtonWidth = 100,
    /// Theme metric: mini tab caps width.
    kThemeMetricMiniTabCapsWidth = 101,
    /// Theme metric: mini tab frame overlap.
    kThemeMetricMiniTabFrameOverlap = 102,
    /// Theme metric: mini tab height.
    kThemeMetricMiniTabHeight = 103,
    /// Theme metric: mini tab overlap.
    kThemeMetricMiniTabOverlap = 104,
    /// Theme metric: mini v slider min thumb height.
    kThemeMetricMiniVSliderMinThumbHeight = 105,
    /// Theme metric: mini v slider tick offset.
    kThemeMetricMiniVSliderTickOffset = 106,
    /// Theme metric: mini v slider tick width.
    kThemeMetricMiniVSliderTickWidth = 107,
    /// Theme metric: mini v slider width.
    kThemeMetricMiniVSliderWidth = 108,
    /// Theme metric: round text field content inset with icon left.
    kThemeMetricRoundTextFieldContentInsetWithIconLeft = 109,
    /// Theme metric: round text field content inset with icon right.
    kThemeMetricRoundTextFieldContentInsetWithIconRight = 110,
    /// Theme metric: round text field mini content height.
    kThemeMetricRoundTextFieldMiniContentHeight = 111,
    /// Theme metric: round text field mini content inset bottom.
    kThemeMetricRoundTextFieldMiniContentInsetBottom = 112,
    /// Theme metric: round text field mini content inset left.
    kThemeMetricRoundTextFieldMiniContentInsetLeft = 113,
    /// Theme metric: round text field mini content inset right.
    kThemeMetricRoundTextFieldMiniContentInsetRight = 114,
    /// Theme metric: round text field mini content inset top.
    kThemeMetricRoundTextFieldMiniContentInsetTop = 115,
    /// Theme metric: round text field mini content inset with icon left.
    kThemeMetricRoundTextFieldMiniContentInsetWithIconLeft = 116,
    /// Theme metric: round text field mini content inset with icon right.
    kThemeMetricRoundTextFieldMiniContentInsetWithIconRight = 117,
    /// Theme metric: round text field small content height.
    kThemeMetricRoundTextFieldSmallContentHeight = 118,
    /// Theme metric: round text field small content inset bottom.
    kThemeMetricRoundTextFieldSmallContentInsetBottom = 119,
    /// Theme metric: round text field small content inset left.
    kThemeMetricRoundTextFieldSmallContentInsetLeft = 120,
    /// Theme metric: round text field small content inset right.
    kThemeMetricRoundTextFieldSmallContentInsetRight = 121,
    /// Theme metric: round text field small content inset top.
    kThemeMetricRoundTextFieldSmallContentInsetTop = 122,
    /// Theme metric: round text field small content inset with icon left.
    kThemeMetricRoundTextFieldSmallContentInsetWithIconLeft = 123,
    /// Theme metric: round text field small content inset with icon right.
    kThemeMetricRoundTextFieldSmallContentInsetWithIconRight = 124,
    /// Theme metric: small tab frame overlap.
    kThemeMetricSmallTabFrameOverlap = 125,
    /// Theme metric: small tab overlap.
    kThemeMetricSmallTabOverlap = 126,
    /// Theme metric: small pane splitter height.
    kThemeMetricSmallPaneSplitterHeight = 127
};

/// Theme metric values.
enum {
    /// Theme metric: h slider tick offset.
    kThemeMetricHSliderTickOffset = 128,
    /// Theme metric: v slider tick offset.
    kThemeMetricVSliderTickOffset = 129,
    /// Theme metric: slider min thumb height.
    kThemeMetricSliderMinThumbHeight = 130,
    /// Theme metric: slider min thumb width.
    kThemeMetricSliderMinThumbWidth = 131,
    /// Theme metric: scroll bar min thumb height.
    kThemeMetricScrollBarMinThumbHeight = 132,
    /// Theme metric: scroll bar min thumb width.
    kThemeMetricScrollBarMinThumbWidth = 133,
    /// Theme metric: small scroll bar min thumb height.
    kThemeMetricSmallScrollBarMinThumbHeight = 134,
    /// Theme metric: small scroll bar min thumb width.
    kThemeMetricSmallScrollBarMinThumbWidth = 135,
    /// Theme metric: button rounded height.
    kThemeMetricButtonRoundedHeight = 136,
    /// Theme metric: button rounded recessed height.
    kThemeMetricButtonRoundedRecessedHeight = 137
};

/// Theme metric values.
enum {
    /// Theme metric: separator size.
    kThemeMetricSeparatorSize = 138,
    /// Theme metric: textured push button height.
    kThemeMetricTexturedPushButtonHeight = 139,
    /// Theme metric: textured small push button height.
    kThemeMetricTexturedSmallPushButtonHeight = 140
};

/// The theme metric type.
typedef UInt32 ThemeMetric;

/// Gets theme metric.
extern OSStatus GetThemeMetric(ThemeMetric inMetric, SInt32 *outMetric) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Copies theme identifier.
extern OSStatus CopyThemeIdentifier(CFStringRef *outIdentifier) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Theme metric values.
enum {
    /// Theme metric: check box glyph height.
    kThemeMetricCheckBoxGlyphHeight = kThemeMetricCheckBoxHeight,
    /// Theme metric: radio button glyph height.
    kThemeMetricRadioButtonGlyphHeight = kThemeMetricRadioButtonHeight,
    /// Theme metric: disclosure button size.
    kThemeMetricDisclosureButtonSize = kThemeMetricDisclosureButtonHeight,
    /// Theme metric: best list header height.
    kThemeMetricBestListHeaderHeight = kThemeMetricListHeaderHeight,
    /// Theme metric: small progress bar thickness.
    kThemeMetricSmallProgressBarThickness = kThemeMetricNormalProgressBarThickness,
    /// Theme metric: progress bar thickness.
    kThemeMetricProgressBarThickness = kThemeMetricLargeProgressBarThickness
};

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __HITHEME__ */
