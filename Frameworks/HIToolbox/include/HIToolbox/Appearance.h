/// Theme metrics, colors, fonts, brushes and the classic Appearance Manager drawing calls.
#ifndef __APPEARANCE__
#define __APPEARANCE__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Appearance event class.
    kAppearanceEventClass = 'appr',
    /// AE appearance changed.
    kAEAppearanceChanged = 'thme',
    /// AE system font changed.
    kAESystemFontChanged = 'sysf',
    /// AE small system font changed.
    kAESmallSystemFontChanged = 'ssfn',
    /// AE views font changed.
    kAEViewsFontChanged = 'vfnt'
};

/// Theme values.
enum {
    /// Theme: data file type.
    kThemeDataFileType = 'thme',
    /// Theme: platinum file type.
    kThemePlatinumFileType = 'pltn',
    /// Theme: custom themes file type.
    kThemeCustomThemesFileType = 'scen',
    /// Theme: sound track file type.
    kThemeSoundTrackFileType = 'tsnd'
};

/// Theme appearance platinum.
#define kThemeAppearancePlatinum CFSTR ("com.apple.theme.appearance.platinum")

/// Theme appearance aqua.
#define kThemeAppearanceAqua CFSTR ("com.apple.theme.appearance.aqua")

/// Theme appearance aqua blue.
#define kThemeAppearanceAquaBlue CFSTR ("com.apple.theme.appearance.aqua.blue")

/// Theme appearance aqua graphite.
#define kThemeAppearanceAquaGraphite CFSTR ("com.apple.theme.appearance.aqua.graphite")

/// The appearance part code type.
typedef SInt16 AppearancePartCode;

/// Appearance part values.
enum {
    /// Appearance part: meta none.
    kAppearancePartMetaNone = 0,
    /// Appearance part: meta disabled.
    kAppearancePartMetaDisabled = 254,
    /// Appearance part: meta inactive.
    kAppearancePartMetaInactive = 255,
    /// Appearance part: indicator.
    kAppearancePartIndicator = 129,
    /// Appearance part: up button.
    kAppearancePartUpButton = 20,
    /// Appearance part: down button.
    kAppearancePartDownButton = 21,
    /// Appearance part: left button.
    kAppearancePartLeftButton = kAppearancePartUpButton,
    /// Appearance part: right button.
    kAppearancePartRightButton = kAppearancePartDownButton,
    /// Appearance part: page up area.
    kAppearancePartPageUpArea = 22,
    /// Appearance part: page down area.
    kAppearancePartPageDownArea = 23,
    /// Appearance part: page left area.
    kAppearancePartPageLeftArea = kAppearancePartPageUpArea,
    /// Appearance part: page right area.
    kAppearancePartPageRightArea = kAppearancePartPageDownArea
};

/// The appearance region code type.
typedef UInt16 AppearanceRegionCode;

/// Appearance region values.
enum {
    /// Appearance region: title bar.
    kAppearanceRegionTitleBar = 0,
    /// Appearance region: title text.
    kAppearanceRegionTitleText = 1,
    /// Appearance region: close box.
    kAppearanceRegionCloseBox = 2,
    /// Appearance region: zoom box.
    kAppearanceRegionZoomBox = 3,
    /// Appearance region: drag.
    kAppearanceRegionDrag = 5,
    /// Appearance region: grow.
    kAppearanceRegionGrow = 6,
    /// Appearance region: collapse box.
    kAppearanceRegionCollapseBox = 7,
    /// Appearance region: title proxy icon.
    kAppearanceRegionTitleProxyIcon = 8,
    /// Appearance region: structure.
    kAppearanceRegionStructure = 32,
    /// Appearance region: content.
    kAppearanceRegionContent = 33,
    /// Appearance region: toolbar button.
    kAppearanceRegionToolbarButton = 41
};

/// Theme brush values.
enum {
    /// Theme brush: dialog background active.
    kThemeBrushDialogBackgroundActive = 1,
    /// Theme brush: dialog background inactive.
    kThemeBrushDialogBackgroundInactive = 2,
    /// Theme brush: alert background active.
    kThemeBrushAlertBackgroundActive = 3,
    /// Theme brush: alert background inactive.
    kThemeBrushAlertBackgroundInactive = 4,
    /// Theme brush: modeless dialog background active.
    kThemeBrushModelessDialogBackgroundActive = 5,
    /// Theme brush: modeless dialog background inactive.
    kThemeBrushModelessDialogBackgroundInactive = 6,
    /// Theme brush: utility window background active.
    kThemeBrushUtilityWindowBackgroundActive = 7,
    /// Theme brush: utility window background inactive.
    kThemeBrushUtilityWindowBackgroundInactive = 8,
    /// Theme brush: list view sort column background.
    kThemeBrushListViewSortColumnBackground = 9,
    /// Theme brush: list view background.
    kThemeBrushListViewBackground = 10,
    /// Theme brush: icon label background.
    kThemeBrushIconLabelBackground = 11,
    /// Theme brush: list view separator.
    kThemeBrushListViewSeparator = 12,
    /// Theme brush: chasing arrows.
    kThemeBrushChasingArrows = 13,
    /// Theme brush: drag hilite.
    kThemeBrushDragHilite = 14,
    /// Theme brush: document window background.
    kThemeBrushDocumentWindowBackground = 15,
    /// Theme brush: finder window background.
    kThemeBrushFinderWindowBackground = 16,
    /// Theme brush: scroll bar delimiter active.
    kThemeBrushScrollBarDelimiterActive = 17,
    /// Theme brush: scroll bar delimiter inactive.
    kThemeBrushScrollBarDelimiterInactive = 18,
    /// Theme brush: focus highlight.
    kThemeBrushFocusHighlight = 19,
    /// Theme brush: popup arrow active.
    kThemeBrushPopupArrowActive = 20,
    /// Theme brush: popup arrow pressed.
    kThemeBrushPopupArrowPressed = 21,
    /// Theme brush: popup arrow inactive.
    kThemeBrushPopupArrowInactive = 22,
    /// Theme brush: apple guide coachmark.
    kThemeBrushAppleGuideCoachmark = 23,
    /// Theme brush: icon label background selected.
    kThemeBrushIconLabelBackgroundSelected = 24,
    /// Theme brush: static area fill.
    kThemeBrushStaticAreaFill = 25,
    /// Theme brush: active area fill.
    kThemeBrushActiveAreaFill = 26,
    /// Theme brush: button frame active.
    kThemeBrushButtonFrameActive = 27,
    /// Theme brush: button frame inactive.
    kThemeBrushButtonFrameInactive = 28,
    /// Theme brush: button face active.
    kThemeBrushButtonFaceActive = 29,
    /// Theme brush: button face inactive.
    kThemeBrushButtonFaceInactive = 30,
    /// Theme brush: button face pressed.
    kThemeBrushButtonFacePressed = 31,
    /// Theme brush: button active dark shadow.
    kThemeBrushButtonActiveDarkShadow = 32,
    /// Theme brush: button active dark highlight.
    kThemeBrushButtonActiveDarkHighlight = 33,
    /// Theme brush: button active light shadow.
    kThemeBrushButtonActiveLightShadow = 34,
    /// Theme brush: button active light highlight.
    kThemeBrushButtonActiveLightHighlight = 35,
    /// Theme brush: button inactive dark shadow.
    kThemeBrushButtonInactiveDarkShadow = 36,
    /// Theme brush: button inactive dark highlight.
    kThemeBrushButtonInactiveDarkHighlight = 37,
    /// Theme brush: button inactive light shadow.
    kThemeBrushButtonInactiveLightShadow = 38,
    /// Theme brush: button inactive light highlight.
    kThemeBrushButtonInactiveLightHighlight = 39,
    /// Theme brush: button pressed dark shadow.
    kThemeBrushButtonPressedDarkShadow = 40,
    /// Theme brush: button pressed dark highlight.
    kThemeBrushButtonPressedDarkHighlight = 41,
    /// Theme brush: button pressed light shadow.
    kThemeBrushButtonPressedLightShadow = 42,
    /// Theme brush: button pressed light highlight.
    kThemeBrushButtonPressedLightHighlight = 43,
    /// Theme brush: bevel active light.
    kThemeBrushBevelActiveLight = 44,
    /// Theme brush: bevel active dark.
    kThemeBrushBevelActiveDark = 45,
    /// Theme brush: bevel inactive light.
    kThemeBrushBevelInactiveLight = 46,
    /// Theme brush: bevel inactive dark.
    kThemeBrushBevelInactiveDark = 47,
    /// Theme brush: notification window background.
    kThemeBrushNotificationWindowBackground = 48,
    /// Theme brush: movable modal background.
    kThemeBrushMovableModalBackground = 49,
    /// Theme brush: sheet background opaque.
    kThemeBrushSheetBackgroundOpaque = 50,
    /// Theme brush: drawer background.
    kThemeBrushDrawerBackground = 51,
    /// Theme brush: toolbar background.
    kThemeBrushToolbarBackground = 52,
    /// Theme brush: sheet background transparent.
    kThemeBrushSheetBackgroundTransparent = 53,
    /// Theme brush: menu background.
    kThemeBrushMenuBackground = 54,
    /// Theme brush: menu background selected.
    kThemeBrushMenuBackgroundSelected = 55,
    /// Theme brush: list view odd row background.
    kThemeBrushListViewOddRowBackground = 56,
    /// Theme brush: list view even row background.
    kThemeBrushListViewEvenRowBackground = 57,
    /// Theme brush: list view column divider.
    kThemeBrushListViewColumnDivider = 58,
    /// Theme brush: sheet background.
    kThemeBrushSheetBackground = kThemeBrushSheetBackgroundOpaque,
    /// Theme brush: black.
    kThemeBrushBlack = -1,
    /// Theme brush: white.
    kThemeBrushWhite = -2,
    /// Theme brush: primary highlight color.
    kThemeBrushPrimaryHighlightColor = -3,
    /// Theme brush: secondary highlight color.
    kThemeBrushSecondaryHighlightColor = -4,
    /// Theme brush: alternate primary highlight color.
    kThemeBrushAlternatePrimaryHighlightColor = -5
};

/// The theme brush type.
typedef SInt16 ThemeBrush;

/// Theme text color values.
enum {
    /// Theme text color: dialog active.
    kThemeTextColorDialogActive = 1,
    /// Theme text color: dialog inactive.
    kThemeTextColorDialogInactive = 2,
    /// Theme text color: alert active.
    kThemeTextColorAlertActive = 3,
    /// Theme text color: alert inactive.
    kThemeTextColorAlertInactive = 4,
    /// Theme text color: modeless dialog active.
    kThemeTextColorModelessDialogActive = 5,
    /// Theme text color: modeless dialog inactive.
    kThemeTextColorModelessDialogInactive = 6,
    /// Theme text color: window header active.
    kThemeTextColorWindowHeaderActive = 7,
    /// Theme text color: window header inactive.
    kThemeTextColorWindowHeaderInactive = 8,
    /// Theme text color: placard active.
    kThemeTextColorPlacardActive = 9,
    /// Theme text color: placard inactive.
    kThemeTextColorPlacardInactive = 10,
    /// Theme text color: placard pressed.
    kThemeTextColorPlacardPressed = 11,
    /// Theme text color: push button active.
    kThemeTextColorPushButtonActive = 12,
    /// Theme text color: push button inactive.
    kThemeTextColorPushButtonInactive = 13,
    /// Theme text color: push button pressed.
    kThemeTextColorPushButtonPressed = 14,
    /// Theme text color: bevel button active.
    kThemeTextColorBevelButtonActive = 15,
    /// Theme text color: bevel button inactive.
    kThemeTextColorBevelButtonInactive = 16,
    /// Theme text color: bevel button pressed.
    kThemeTextColorBevelButtonPressed = 17,
    /// Theme text color: popup button active.
    kThemeTextColorPopupButtonActive = 18,
    /// Theme text color: popup button inactive.
    kThemeTextColorPopupButtonInactive = 19,
    /// Theme text color: popup button pressed.
    kThemeTextColorPopupButtonPressed = 20,
    /// Theme text color: icon label.
    kThemeTextColorIconLabel = 21,
    /// Theme text color: list view.
    kThemeTextColorListView = 22
};

/// Theme text color values.
enum {
    /// Theme text color: document window title active.
    kThemeTextColorDocumentWindowTitleActive = 23,
    /// Theme text color: document window title inactive.
    kThemeTextColorDocumentWindowTitleInactive = 24,
    /// Theme text color: movable modal window title active.
    kThemeTextColorMovableModalWindowTitleActive = 25,
    /// Theme text color: movable modal window title inactive.
    kThemeTextColorMovableModalWindowTitleInactive = 26,
    /// Theme text color: utility window title active.
    kThemeTextColorUtilityWindowTitleActive = 27,
    /// Theme text color: utility window title inactive.
    kThemeTextColorUtilityWindowTitleInactive = 28,
    /// Theme text color: popup window title active.
    kThemeTextColorPopupWindowTitleActive = 29,
    /// Theme text color: popup window title inactive.
    kThemeTextColorPopupWindowTitleInactive = 30,
    /// Theme text color: root menu active.
    kThemeTextColorRootMenuActive = 31,
    /// Theme text color: root menu selected.
    kThemeTextColorRootMenuSelected = 32,
    /// Theme text color: root menu disabled.
    kThemeTextColorRootMenuDisabled = 33,
    /// Theme text color: menu item active.
    kThemeTextColorMenuItemActive = 34,
    /// Theme text color: menu item selected.
    kThemeTextColorMenuItemSelected = 35,
    /// Theme text color: menu item disabled.
    kThemeTextColorMenuItemDisabled = 36,
    /// Theme text color: popup label active.
    kThemeTextColorPopupLabelActive = 37,
    /// Theme text color: popup label inactive.
    kThemeTextColorPopupLabelInactive = 38
};

/// Theme text color values.
enum {
    /// Theme text color: tab front active.
    kThemeTextColorTabFrontActive = 39,
    /// Theme text color: tab non front active.
    kThemeTextColorTabNonFrontActive = 40,
    /// Theme text color: tab non front pressed.
    kThemeTextColorTabNonFrontPressed = 41,
    /// Theme text color: tab front inactive.
    kThemeTextColorTabFrontInactive = 42,
    /// Theme text color: tab non front inactive.
    kThemeTextColorTabNonFrontInactive = 43,
    /// Theme text color: icon label selected.
    kThemeTextColorIconLabelSelected = 44,
    /// Theme text color: bevel button sticky active.
    kThemeTextColorBevelButtonStickyActive = 45,
    /// Theme text color: bevel button sticky inactive.
    kThemeTextColorBevelButtonStickyInactive = 46
};

/// Constants.
enum {
    /// Theme text color notification.
    kThemeTextColorNotification = 47
};

/// Constants.
enum {
    /// Theme text color system detail.
    kThemeTextColorSystemDetail = 48
};

/// Theme text color values.
enum {
    /// Theme text color: black.
    kThemeTextColorBlack = -1,
    /// Theme text color: white.
    kThemeTextColorWhite = -2
};

/// The theme text color type.
typedef SInt16 ThemeTextColor;

/// Theme state values.
enum {
    /// Theme state: inactive.
    kThemeStateInactive = 0,
    /// Theme state: active.
    kThemeStateActive = 1,
    /// Theme state: pressed.
    kThemeStatePressed = 2,
    /// Theme state: rollover.
    kThemeStateRollover = 6,
    /// Theme state: unavailable.
    kThemeStateUnavailable = 7,
    /// Theme state: unavailable inactive.
    kThemeStateUnavailableInactive = 8
};

/// Constants.
enum {
    /// Theme state disabled.
    kThemeStateDisabled = 0
};

/// Theme state pressed values.
enum {
    /// Theme state pressed: up.
    kThemeStatePressedUp = 2,
    /// Theme state pressed: down.
    kThemeStatePressedDown = 3
};

/// The theme draw state type.
typedef UInt32 ThemeDrawState;

/// Theme values.
enum {
    /// Theme: arrow cursor.
    kThemeArrowCursor = 0,
    /// Theme: copy arrow cursor.
    kThemeCopyArrowCursor = 1,
    /// Theme: alias arrow cursor.
    kThemeAliasArrowCursor = 2,
    /// Theme: contextual menu arrow cursor.
    kThemeContextualMenuArrowCursor = 3,
    /// Theme: i beam cursor.
    kThemeIBeamCursor = 4,
    /// Theme: cross cursor.
    kThemeCrossCursor = 5,
    /// Theme: plus cursor.
    kThemePlusCursor = 6,
    /// Theme: watch cursor.
    kThemeWatchCursor = 7,
    /// Theme: closed hand cursor.
    kThemeClosedHandCursor = 8,
    /// Theme: open hand cursor.
    kThemeOpenHandCursor = 9,
    /// Theme: pointing hand cursor.
    kThemePointingHandCursor = 10,
    /// Theme: counting up hand cursor.
    kThemeCountingUpHandCursor = 11,
    /// Theme: counting down hand cursor.
    kThemeCountingDownHandCursor = 12,
    /// Theme: counting up and down hand cursor.
    kThemeCountingUpAndDownHandCursor = 13,
    /// Theme: spinning cursor.
    kThemeSpinningCursor = 14,
    /// Theme: resize left cursor.
    kThemeResizeLeftCursor = 15,
    /// Theme: resize right cursor.
    kThemeResizeRightCursor = 16,
    /// Theme: resize left right cursor.
    kThemeResizeLeftRightCursor = 17,
    /// Theme: not allowed cursor.
    kThemeNotAllowedCursor = 18,
    /// Theme: resize up cursor.
    kThemeResizeUpCursor = 19,
    /// Theme: resize down cursor.
    kThemeResizeDownCursor = 20,
    /// Theme: resize up down cursor.
    kThemeResizeUpDownCursor = 21,
    /// Theme: poof cursor.
    kThemePoofCursor = 22
};

/// The theme cursor type.
typedef UInt32 ThemeCursor;

/// Theme menu bar values.
enum {
    /// Theme menu bar: normal.
    kThemeMenuBarNormal = 0,
    /// Theme menu bar: selected.
    kThemeMenuBarSelected = 1,
    /// Theme menu bar: inactive.
    kThemeMenuBarInactive = 2
};

/// The theme menu bar state type.
typedef UInt16 ThemeMenuBarState;

/// Constants.
enum {
    /// Theme menu square menu bar.
    kThemeMenuSquareMenuBar = (1 << 0)
};

/// Theme menu values.
enum {
    /// Theme menu: active.
    kThemeMenuActive = 0,
    /// Theme menu: selected.
    kThemeMenuSelected = 1,
    /// Theme menu: disabled.
    kThemeMenuDisabled = 3
};

/// The theme menu state type.
typedef UInt16 ThemeMenuState;

/// Theme menu type values.
enum {
    /// Theme menu type: pull down.
    kThemeMenuTypePullDown = 0,
    /// Theme menu type: pop up.
    kThemeMenuTypePopUp = 1,
    /// Theme menu type: hierarchical.
    kThemeMenuTypeHierarchical = 2,
    /// Theme menu type: inactive.
    kThemeMenuTypeInactive = 0x0100
};

/// The theme menu type type.
typedef UInt16 ThemeMenuType;

/// Theme menu item values.
enum {
    /// Theme menu item: plain.
    kThemeMenuItemPlain = 0,
    /// Theme menu item: hierarchical.
    kThemeMenuItemHierarchical = 1,
    /// Theme menu item: scroll up arrow.
    kThemeMenuItemScrollUpArrow = 2,
    /// Theme menu item: scroll down arrow.
    kThemeMenuItemScrollDownArrow = 3,
    /// Theme menu item: at top.
    kThemeMenuItemAtTop = 0x0100,
    /// Theme menu item: at bottom.
    kThemeMenuItemAtBottom = 0x0200,
    /// Theme menu item: hier background.
    kThemeMenuItemHierBackground = 0x0400,
    /// Theme menu item: pop up background.
    kThemeMenuItemPopUpBackground = 0x0800,
    /// Theme menu item: has icon.
    kThemeMenuItemHasIcon = 0x8000,
    /// Theme menu item: no background.
    kThemeMenuItemNoBackground = 0x4000,
    /// Theme menu item: align right.
    kThemeMenuItemAlignRight = 0x2000
};

/// The theme menu item type type.
typedef UInt16 ThemeMenuItemType;

/// Theme background values.
enum {
    /// Theme background: tab pane.
    kThemeBackgroundTabPane = 1,
    /// Theme background: placard.
    kThemeBackgroundPlacard = 2,
    /// Theme background: window header.
    kThemeBackgroundWindowHeader = 3,
    /// Theme background: list view window header.
    kThemeBackgroundListViewWindowHeader = 4,
    /// Theme background: secondary group box.
    kThemeBackgroundSecondaryGroupBox = 5,
    /// Theme background: metal.
    kThemeBackgroundMetal = 6
};

/// The theme background kind type.
typedef UInt32 ThemeBackgroundKind;

/// Theme values.
enum {
    /// Theme: name tag.
    kThemeNameTag = 'name',
    /// Theme: variant name tag.
    kThemeVariantNameTag = 'varn',
    /// Theme: variant base tint tag.
    kThemeVariantBaseTintTag = 'tint',
    /// Theme: highlight color tag.
    kThemeHighlightColorTag = 'hcol',
    /// Theme: scroll bar arrow style tag.
    kThemeScrollBarArrowStyleTag = 'sbar',
    /// Theme: scroll bar thumb style tag.
    kThemeScrollBarThumbStyleTag = 'sbth',
    /// Theme: sounds enabled tag.
    kThemeSoundsEnabledTag = 'snds',
    /// Theme: dbl click collapse tag.
    kThemeDblClickCollapseTag = 'coll'
};

/// Theme values.
enum {
    /// Theme: appearance file name tag.
    kThemeAppearanceFileNameTag = 'thme',
    /// Theme: system font tag.
    kThemeSystemFontTag = 'lgsf',
    /// Theme: small system font tag.
    kThemeSmallSystemFontTag = 'smsf',
    /// Theme: views font tag.
    kThemeViewsFontTag = 'vfnt',
    /// Theme: views font size tag.
    kThemeViewsFontSizeTag = 'vfsz',
    /// Theme: desktop pattern name tag.
    kThemeDesktopPatternNameTag = 'patn',
    /// Theme: desktop pattern tag.
    kThemeDesktopPatternTag = 'patt',
    /// Theme: desktop picture name tag.
    kThemeDesktopPictureNameTag = 'dpnm',
    /// Theme: desktop picture alias tag.
    kThemeDesktopPictureAliasTag = 'dpal',
    /// Theme: desktop picture alignment tag.
    kThemeDesktopPictureAlignmentTag = 'dpan',
    /// Theme: highlight color name tag.
    kThemeHighlightColorNameTag = 'hcnm',
    /// Theme: example picture ID tag.
    kThemeExamplePictureIDTag = 'epic',
    /// Theme: sound track name tag.
    kThemeSoundTrackNameTag = 'sndt',
    /// Theme: sound mask tag.
    kThemeSoundMaskTag = 'smsk',
    /// Theme: user defined tag.
    kThemeUserDefinedTag = 'user',
    /// Theme: smooth font enabled tag.
    kThemeSmoothFontEnabledTag = 'smoo',
    /// Theme: smooth font min size tag.
    kThemeSmoothFontMinSizeTag = 'smos'
};

/// Constants.
enum {
    /// Tiled on screen.
    kTiledOnScreen = 1,
    /// Center on screen.
    kCenterOnScreen = 2,
    /// Fit to screen.
    kFitToScreen = 3,
    /// Fill screen.
    kFillScreen = 4,
    /// Use best guess.
    kUseBestGuess = 5
};

/// Theme check box values.
enum {
    /// Theme check box: classic x.
    kThemeCheckBoxClassicX = 0,
    /// Theme check box: check mark.
    kThemeCheckBoxCheckMark = 1
};

/// The theme check box style type.
typedef UInt16 ThemeCheckBoxStyle;

/// Theme scroll bar arrows values.
enum {
    /// Theme scroll bar arrows: single.
    kThemeScrollBarArrowsSingle = 0,
    /// Theme scroll bar arrows: lower right.
    kThemeScrollBarArrowsLowerRight = 1
};

/// The theme scroll bar arrow style type.
typedef UInt16 ThemeScrollBarArrowStyle;

/// Theme scroll bar thumb values.
enum {
    /// Theme scroll bar thumb: normal.
    kThemeScrollBarThumbNormal = 0,
    /// Theme scroll bar thumb: proportional.
    kThemeScrollBarThumbProportional = 1
};

/// The theme scroll bar thumb style type.
typedef UInt16 ThemeScrollBarThumbStyle;

/// Theme values.
enum {
    /// Theme: system font.
    kThemeSystemFont = 0,
    /// Theme: small system font.
    kThemeSmallSystemFont = 1,
    /// Theme: small emphasized system font.
    kThemeSmallEmphasizedSystemFont = 2,
    /// Theme: views font.
    kThemeViewsFont = 3,
    /// Theme: emphasized system font.
    kThemeEmphasizedSystemFont = 4,
    /// Theme: application font.
    kThemeApplicationFont = 5,
    /// Theme: label font.
    kThemeLabelFont = 6,
    /// Theme: system font detail.
    kThemeSystemFontDetail = 7,
    /// Theme: system font detail emphasized.
    kThemeSystemFontDetailEmphasized = 8,
    /// Theme: menu title font.
    kThemeMenuTitleFont = 100,
    /// Theme: menu item font.
    kThemeMenuItemFont = 101,
    /// Theme: menu item mark font.
    kThemeMenuItemMarkFont = 102,
    /// Theme: menu item cmd key font.
    kThemeMenuItemCmdKeyFont = 103,
    /// Theme: window title font.
    kThemeWindowTitleFont = 104,
    /// Theme: push button font.
    kThemePushButtonFont = 105,
    /// Theme: utility window title font.
    kThemeUtilityWindowTitleFont = 106,
    /// Theme: alert header font.
    kThemeAlertHeaderFont = 107,
    /// Theme: toolbar font.
    kThemeToolbarFont = 108,
    /// Theme: mini system font.
    kThemeMiniSystemFont = 109,
    /// Theme: current port font.
    kThemeCurrentPortFont = 200,
    /// Theme: specified font.
    kThemeSpecifiedFont = 201
};

/// Constants.
enum {
    /// Public theme font count.
    kPublicThemeFontCount = 21
};

/// The theme font ID type.
typedef UInt16 ThemeFontID;

/// Theme tab values.
enum {
    /// Theme tab: non front.
    kThemeTabNonFront = 0,
    /// Theme tab: non front pressed.
    kThemeTabNonFrontPressed = 1,
    /// Theme tab: non front inactive.
    kThemeTabNonFrontInactive = 2,
    /// Theme tab: front.
    kThemeTabFront = 3,
    /// Theme tab: front inactive.
    kThemeTabFrontInactive = 4,
    /// Theme tab: non front unavailable.
    kThemeTabNonFrontUnavailable = 5,
    /// Theme tab: front unavailable.
    kThemeTabFrontUnavailable = 6
};

/// The theme tab style type.
typedef UInt16 ThemeTabStyle;

/// Theme tab values.
enum {
    /// Theme tab: north.
    kThemeTabNorth = 0,
    /// Theme tab: south.
    kThemeTabSouth = 1,
    /// Theme tab: east.
    kThemeTabEast = 2,
    /// Theme tab: west.
    kThemeTabWest = 3
};

/// The theme tab direction type.
typedef UInt16 ThemeTabDirection;

/// Theme values.
enum {
    /// Theme: small tab height.
    kThemeSmallTabHeight = 16,
    /// Theme: large tab height.
    kThemeLargeTabHeight = 21,
    /// Theme: tab pane overlap.
    kThemeTabPaneOverlap = 3,
    /// Theme: small tab height max.
    kThemeSmallTabHeightMax = 19,
    /// Theme: large tab height max.
    kThemeLargeTabHeightMax = 24
};

/// Theme values.
enum {
    /// Theme: scroll bar medium.
    kThemeScrollBarMedium = 0,
    /// Theme: scroll bar small.
    kThemeScrollBarSmall = 1,
    /// Theme: slider medium.
    kThemeSliderMedium = 2,
    /// Theme: progress bar medium.
    kThemeProgressBarMedium = 3,
    /// Theme: indeterminate bar medium.
    kThemeIndeterminateBarMedium = 4,
    /// Theme: relevance bar.
    kThemeRelevanceBar = 5,
    /// Theme: slider small.
    kThemeSliderSmall = 6,
    /// Theme: progress bar large.
    kThemeProgressBarLarge = 7,
    /// Theme: indeterminate bar large.
    kThemeIndeterminateBarLarge = 8
};

/// Theme values.
enum {
    /// Theme: scroll bar mini.
    kThemeScrollBarMini = 9,
    /// Theme: slider mini.
    kThemeSliderMini = 10,
    /// Theme: progress bar mini.
    kThemeProgressBarMini = 11,
    /// Theme: indeterminate bar mini.
    kThemeIndeterminateBarMini = 12
};

/// Theme values.
enum {
    /// Theme: medium scroll bar.
    kThemeMediumScrollBar = kThemeScrollBarMedium,
    /// Theme: small scroll bar.
    kThemeSmallScrollBar = kThemeScrollBarSmall,
    /// Theme: medium slider.
    kThemeMediumSlider = kThemeSliderMedium,
    /// Theme: medium progress bar.
    kThemeMediumProgressBar = kThemeProgressBarMedium,
    /// Theme: medium indeterminate bar.
    kThemeMediumIndeterminateBar = kThemeIndeterminateBarMedium,
    /// Theme: small slider.
    kThemeSmallSlider = kThemeSliderSmall,
    /// Theme: large progress bar.
    kThemeLargeProgressBar = kThemeProgressBarLarge,
    /// Theme: large indeterminate bar.
    kThemeLargeIndeterminateBar = kThemeIndeterminateBarLarge,
    /// Theme: mini scroll bar.
    kThemeMiniScrollBar = kThemeScrollBarMini,
    /// Theme: mini slider.
    kThemeMiniSlider = kThemeSliderMini,
    /// Theme: mini progress bar.
    kThemeMiniProgressBar = kThemeProgressBarMini,
    /// Theme: mini indeterminate bar.
    kThemeMiniIndeterminateBar = kThemeIndeterminateBarMini
};

/// The theme track kind type.
typedef UInt16 ThemeTrackKind;

/// Theme track values.
enum {
    /// Theme track: active.
    kThemeTrackActive = 0,
    /// Theme track: disabled.
    kThemeTrackDisabled = 1,
    /// Theme track: nothing to scroll.
    kThemeTrackNothingToScroll = 2,
    /// Theme track: inactive.
    kThemeTrackInactive = 3
};

/// The theme track enable state type.
typedef UInt8 ThemeTrackEnableState;

/// Theme values.
enum {
    /// Theme: left outside arrow pressed.
    kThemeLeftOutsideArrowPressed = 0x01,
    /// Theme: left inside arrow pressed.
    kThemeLeftInsideArrowPressed = 0x02,
    /// Theme: left track pressed.
    kThemeLeftTrackPressed = 0x04,
    /// Theme: thumb pressed.
    kThemeThumbPressed = 0x08,
    /// Theme: right track pressed.
    kThemeRightTrackPressed = 0x10,
    /// Theme: right inside arrow pressed.
    kThemeRightInsideArrowPressed = 0x20,
    /// Theme: right outside arrow pressed.
    kThemeRightOutsideArrowPressed = 0x40,
    /// Theme: top outside arrow pressed.
    kThemeTopOutsideArrowPressed = kThemeLeftOutsideArrowPressed,
    /// Theme: top inside arrow pressed.
    kThemeTopInsideArrowPressed = kThemeLeftInsideArrowPressed,
    /// Theme: top track pressed.
    kThemeTopTrackPressed = kThemeLeftTrackPressed,
    /// Theme: bottom track pressed.
    kThemeBottomTrackPressed = kThemeRightTrackPressed,
    /// Theme: bottom inside arrow pressed.
    kThemeBottomInsideArrowPressed = kThemeRightInsideArrowPressed,
    /// Theme: bottom outside arrow pressed.
    kThemeBottomOutsideArrowPressed = kThemeRightOutsideArrowPressed
};

/// The theme track press state type.
typedef UInt8 ThemeTrackPressState;

/// Theme thumb values.
enum {
    /// Theme thumb: plain.
    kThemeThumbPlain = 0,
    /// Theme thumb: upward.
    kThemeThumbUpward = 1,
    /// Theme thumb: downward.
    kThemeThumbDownward = 2
};

/// The theme thumb direction type.
typedef UInt8 ThemeThumbDirection;

/// Theme track values.
enum {
    /// Theme track: horizontal.
    kThemeTrackHorizontal = (1 << 0),
    /// Theme track: right to left.
    kThemeTrackRightToLeft = (1 << 1),
    /// Theme track: show thumb.
    kThemeTrackShowThumb = (1 << 2),
    /// Theme track: thumb rgn is not ghost.
    kThemeTrackThumbRgnIsNotGhost = (1 << 3),
    /// Theme track: no scroll bar arrows.
    kThemeTrackNoScrollBarArrows = (1 << 4),
    /// Theme track: has focus.
    kThemeTrackHasFocus = (1 << 5),
    /// Theme track: hide track.
    kThemeTrackHideTrack = (1 << 6)
};

/// The theme track attributes type.
typedef UInt16 ThemeTrackAttributes;

/// The layout of a scroll bar track info.
struct ScrollBarTrackInfo {
    /// Viewsize.
    SInt32 viewsize;
    /// Press state.
    ThemeTrackPressState pressState;
};

/// The scroll bar track info record.
typedef struct ScrollBarTrackInfo ScrollBarTrackInfo;

/// The layout of a slider track info.
struct SliderTrackInfo {
    /// Thumb dir.
    ThemeThumbDirection thumbDir;
    /// Press state.
    ThemeTrackPressState pressState;
};

/// The slider track info record.
typedef struct SliderTrackInfo SliderTrackInfo;

/// The layout of a progress track info.
struct ProgressTrackInfo {
    /// Phase.
    UInt8 phase;
};

/// The progress track info record.
typedef struct ProgressTrackInfo ProgressTrackInfo;

/// The layout of a theme track draw info.
struct ThemeTrackDrawInfo {
    /// Kind.
    ThemeTrackKind kind;
    /// Bounds.
    Rect bounds;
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

/// The theme track draw info record.
typedef struct ThemeTrackDrawInfo ThemeTrackDrawInfo;

/// Theme window values.
enum {
    /// Theme window: has grow.
    kThemeWindowHasGrow = (1 << 0),
    /// Theme window: has horizontal zoom.
    kThemeWindowHasHorizontalZoom = (1 << 3),
    /// Theme window: has vertical zoom.
    kThemeWindowHasVerticalZoom = (1 << 4),
    /// Theme window: has full zoom.
    kThemeWindowHasFullZoom = kThemeWindowHasHorizontalZoom + kThemeWindowHasVerticalZoom,
    /// Theme window: has close box.
    kThemeWindowHasCloseBox = (1 << 5),
    /// Theme window: has collapse box.
    kThemeWindowHasCollapseBox = (1 << 6),
    /// Theme window: has title text.
    kThemeWindowHasTitleText = (1 << 7),
    /// Theme window: is collapsed.
    kThemeWindowIsCollapsed = (1 << 8),
    /// Theme window: has dirty.
    kThemeWindowHasDirty = (1 << 9),
    /// Theme window: has toolbar button.
    kThemeWindowHasToolbarButton = (1 << 11)
};

/// The theme window attributes type.
typedef UInt32 ThemeWindowAttributes;

/// Theme values.
enum {
    /// Theme: document window.
    kThemeDocumentWindow = 0,
    /// Theme: dialog window.
    kThemeDialogWindow = 1,
    /// Theme: movable dialog window.
    kThemeMovableDialogWindow = 2,
    /// Theme: alert window.
    kThemeAlertWindow = 3,
    /// Theme: movable alert window.
    kThemeMovableAlertWindow = 4,
    /// Theme: plain dialog window.
    kThemePlainDialogWindow = 5,
    /// Theme: shadow dialog window.
    kThemeShadowDialogWindow = 6,
    /// Theme: popup window.
    kThemePopupWindow = 7,
    /// Theme: utility window.
    kThemeUtilityWindow = 8,
    /// Theme: utility side window.
    kThemeUtilitySideWindow = 9,
    /// Theme: sheet window.
    kThemeSheetWindow = 10,
    /// Theme: drawer window.
    kThemeDrawerWindow = 11
};

/// The theme window type type.
typedef UInt16 ThemeWindowType;

/// Theme widget values.
enum {
    /// Theme widget: close box.
    kThemeWidgetCloseBox = 0,
    /// Theme widget: zoom box.
    kThemeWidgetZoomBox = 1,
    /// Theme widget: collapse box.
    kThemeWidgetCollapseBox = 2,
    /// Theme widget: dirty close box.
    kThemeWidgetDirtyCloseBox = 6,
    /// Theme widget: toolbar button.
    kThemeWidgetToolbarButton = 7
};

/// The theme title bar widget type.
typedef UInt16 ThemeTitleBarWidget;

/// Theme arrow values.
enum {
    /// Theme arrow: left.
    kThemeArrowLeft = 0,
    /// Theme arrow: down.
    kThemeArrowDown = 1,
    /// Theme arrow: right.
    kThemeArrowRight = 2,
    /// Theme arrow: up.
    kThemeArrowUp = 3
};

/// The theme arrow orientation type.
typedef UInt16 ThemeArrowOrientation;

/// Theme arrow values.
enum {
    /// Theme arrow: 3 pt.
    kThemeArrow3pt = 0,
    /// Theme arrow: 5 pt.
    kThemeArrow5pt = 1,
    /// Theme arrow: 7 pt.
    kThemeArrow7pt = 2,
    /// Theme arrow: 9 pt.
    kThemeArrow9pt = 3
};

/// The theme popup arrow size type.
typedef UInt16 ThemePopupArrowSize;

/// Theme grow values.
enum {
    /// Theme grow: left.
    kThemeGrowLeft = (1 << 0),
    /// Theme grow: right.
    kThemeGrowRight = (1 << 1),
    /// Theme grow: up.
    kThemeGrowUp = (1 << 2),
    /// Theme grow: down.
    kThemeGrowDown = (1 << 3)
};

/// The theme grow direction type.
typedef UInt16 ThemeGrowDirection;

/// Theme values.
enum {
    /// Theme: push button.
    kThemePushButton = 0,
    /// Theme: check box.
    kThemeCheckBox = 1,
    /// Theme: radio button.
    kThemeRadioButton = 2,
    /// Theme: bevel button.
    kThemeBevelButton = 3,
    /// Theme: arrow button.
    kThemeArrowButton = 4,
    /// Theme: popup button.
    kThemePopupButton = 5,
    /// Theme: disclosure triangle.
    kThemeDisclosureTriangle = 6,
    /// Theme: inc dec button.
    kThemeIncDecButton = 7,
    /// Theme: bevel button small.
    kThemeBevelButtonSmall = 8,
    /// Theme: bevel button medium.
    kThemeBevelButtonMedium = 3,
    /// Theme: bevel button large.
    kThemeBevelButtonLarge = 9,
    /// Theme: list header button.
    kThemeListHeaderButton = 10,
    /// Theme: round button.
    kThemeRoundButton = 11,
    /// Theme: round button large.
    kThemeRoundButtonLarge = 12,
    /// Theme: check box small.
    kThemeCheckBoxSmall = 13,
    /// Theme: radio button small.
    kThemeRadioButtonSmall = 14,
    /// Theme: rounded bevel button.
    kThemeRoundedBevelButton = 15,
    /// Theme: combo box.
    kThemeComboBox = 16,
    /// Theme: combo box small.
    kThemeComboBoxSmall = 17
};

/// Theme values.
enum {
    /// Theme: combo box mini.
    kThemeComboBoxMini = 18,
    /// Theme: check box mini.
    kThemeCheckBoxMini = 19,
    /// Theme: radio button mini.
    kThemeRadioButtonMini = 20,
    /// Theme: inc dec button small.
    kThemeIncDecButtonSmall = 21,
    /// Theme: inc dec button mini.
    kThemeIncDecButtonMini = 22,
    /// Theme: arrow button small.
    kThemeArrowButtonSmall = 23,
    /// Theme: arrow button mini.
    kThemeArrowButtonMini = 24,
    /// Theme: push button normal.
    kThemePushButtonNormal = 25,
    /// Theme: push button small.
    kThemePushButtonSmall = 26,
    /// Theme: push button mini.
    kThemePushButtonMini = 27,
    /// Theme: popup button normal.
    kThemePopupButtonNormal = 28,
    /// Theme: popup button small.
    kThemePopupButtonSmall = 29,
    /// Theme: popup button mini.
    kThemePopupButtonMini = 30
};

/// Theme values.
enum {
    /// Theme: bevel button inset.
    kThemeBevelButtonInset = 31,
    /// Theme: push button textured.
    kThemePushButtonTextured = 32,
    /// Theme: push button textured small.
    kThemePushButtonTexturedSmall = 33,
    /// Theme: round button help.
    kThemeRoundButtonHelp = 34,
    /// Theme: push button inset.
    kThemePushButtonInset = kThemePushButtonTextured,
    /// Theme: push button inset small.
    kThemePushButtonInsetSmall = kThemePushButtonTexturedSmall
};

/// Theme values.
enum {
    /// Theme: normal check box.
    kThemeNormalCheckBox = kThemeCheckBox,
    /// Theme: normal radio button.
    kThemeNormalRadioButton = kThemeRadioButton,
    /// Theme: large bevel button.
    kThemeLargeBevelButton = kThemeBevelButtonLarge,
    /// Theme: medium bevel button.
    kThemeMediumBevelButton = kThemeBevelButtonMedium,
    /// Theme: mini check box.
    kThemeMiniCheckBox = kThemeCheckBoxMini,
    /// Theme: mini radio button.
    kThemeMiniRadioButton = kThemeRadioButtonMini,
    /// Theme: small bevel button.
    kThemeSmallBevelButton = kThemeBevelButtonSmall,
    /// Theme: small check box.
    kThemeSmallCheckBox = kThemeCheckBoxSmall,
    /// Theme: small radio button.
    kThemeSmallRadioButton = kThemeRadioButtonSmall,
    /// Theme: large round button.
    kThemeLargeRoundButton = kThemeRoundButtonLarge,
    /// Theme: disclosure button.
    kThemeDisclosureButton = kThemeDisclosureTriangle
};

/// The theme button kind type.
typedef UInt16 ThemeButtonKind;

/// Theme values.
enum {
    /// Theme: button off.
    kThemeButtonOff = 0,
    /// Theme: button on.
    kThemeButtonOn = 1,
    /// Theme: button mixed.
    kThemeButtonMixed = 2,
    /// Theme: disclosure right.
    kThemeDisclosureRight = 0,
    /// Theme: disclosure down.
    kThemeDisclosureDown = 1,
    /// Theme: disclosure left.
    kThemeDisclosureLeft = 2
};

/// The theme button value type.
typedef UInt16 ThemeButtonValue;

/// Theme adornment values.
enum {
    /// Theme adornment: none.
    kThemeAdornmentNone = 0,
    /// Theme adornment: default.
    kThemeAdornmentDefault = (1 << 0),
    /// Theme adornment: focus.
    kThemeAdornmentFocus = (1 << 2),
    /// Theme adornment: right to left.
    kThemeAdornmentRightToLeft = (1 << 4),
    /// Theme adornment: draw indicator only.
    kThemeAdornmentDrawIndicatorOnly = (1 << 5),
    /// Theme adornment: header button left neighbor selected.
    kThemeAdornmentHeaderButtonLeftNeighborSelected = (1 << 6),
    /// Theme adornment: header button right neighbor selected.
    kThemeAdornmentHeaderButtonRightNeighborSelected = (1 << 7),
    /// Theme adornment: header button sort up.
    kThemeAdornmentHeaderButtonSortUp = (1 << 8),
    /// Theme adornment: header menu button.
    kThemeAdornmentHeaderMenuButton = (1 << 9),
    /// Theme adornment: header button no shadow.
    kThemeAdornmentHeaderButtonNoShadow = (1 << 10),
    /// Theme adornment: header button shadow only.
    kThemeAdornmentHeaderButtonShadowOnly = (1 << 11),
    /// Theme adornment: header button no sort arrow.
    kThemeAdornmentHeaderButtonNoSortArrow = (1 << 12),
    /// Theme adornment: arrow left arrow.
    kThemeAdornmentArrowLeftArrow = (1 << 6),
    /// Theme adornment: arrow down arrow.
    kThemeAdornmentArrowDownArrow = (1 << 7),
    /// Theme adornment: arrow double arrow.
    kThemeAdornmentArrowDoubleArrow = (1 << 8),
    /// Theme adornment: arrow up arrow.
    kThemeAdornmentArrowUpArrow = (1 << 9),
    /// Theme adornment: arrow right arrow.
    kThemeAdornmentArrowRightArrow = (1 << 10)
};

/// Theme adornment values.
enum {
    /// Theme adornment: no shadow.
    kThemeAdornmentNoShadow = kThemeAdornmentHeaderButtonNoShadow,
    /// Theme adornment: shadow only.
    kThemeAdornmentShadowOnly = kThemeAdornmentHeaderButtonShadowOnly
};

/// The theme button adornment type.
typedef UInt16 ThemeButtonAdornment;

/// The layout of a theme button draw info.
struct ThemeButtonDrawInfo {
    /// State.
    ThemeDrawState state;
    /// Value.
    ThemeButtonValue value;
    /// Adornment.
    ThemeButtonAdornment adornment;
};

/// The theme button draw info record.
typedef struct ThemeButtonDrawInfo ThemeButtonDrawInfo;

/// A pointer to a theme button draw info.
typedef ThemeButtonDrawInfo *ThemeButtonDrawInfoPtr;

/// Theme values.
enum {
    /// Theme: no sounds.
    kThemeNoSounds = 0,
    /// Theme: window sounds mask.
    kThemeWindowSoundsMask = (1 << 0),
    /// Theme: menu sounds mask.
    kThemeMenuSoundsMask = (1 << 1),
    /// Theme: control sounds mask.
    kThemeControlSoundsMask = (1 << 2),
    /// Theme: finder sounds mask.
    kThemeFinderSoundsMask = (1 << 3)
};

/// Theme drag sound values.
enum {
    /// Theme drag sound: none.
    kThemeDragSoundNone = 0,
    /// Theme drag sound: move window.
    kThemeDragSoundMoveWindow = 'wmov',
    /// Theme drag sound: grow window.
    kThemeDragSoundGrowWindow = 'wgro',
    /// Theme drag sound: move util window.
    kThemeDragSoundMoveUtilWindow = 'umov',
    /// Theme drag sound: grow util window.
    kThemeDragSoundGrowUtilWindow = 'ugro',
    /// Theme drag sound: move dialog.
    kThemeDragSoundMoveDialog = 'dmov',
    /// Theme drag sound: move alert.
    kThemeDragSoundMoveAlert = 'amov',
    /// Theme drag sound: move icon.
    kThemeDragSoundMoveIcon = 'imov',
    /// Theme drag sound: slider thumb.
    kThemeDragSoundSliderThumb = 'slth',
    /// Theme drag sound: slider ghost.
    kThemeDragSoundSliderGhost = 'slgh',
    /// Theme drag sound: scroll bar thumb.
    kThemeDragSoundScrollBarThumb = 'sbth',
    /// Theme drag sound: scroll bar ghost.
    kThemeDragSoundScrollBarGhost = 'sbgh',
    /// Theme drag sound: scroll bar arrow decreasing.
    kThemeDragSoundScrollBarArrowDecreasing = 'sbad',
    /// Theme drag sound: scroll bar arrow increasing.
    kThemeDragSoundScrollBarArrowIncreasing = 'sbai',
    /// Theme drag sound: dragging.
    kThemeDragSoundDragging = 'drag'
};

/// The theme drag sound kind type.
typedef OSType ThemeDragSoundKind;

/// Theme sound values.
enum {
    /// Theme sound: none.
    kThemeSoundNone = 0,
    /// Theme sound: menu open.
    kThemeSoundMenuOpen = 'mnuo',
    /// Theme sound: menu close.
    kThemeSoundMenuClose = 'mnuc',
    /// Theme sound: menu item hilite.
    kThemeSoundMenuItemHilite = 'mnui',
    /// Theme sound: menu item release.
    kThemeSoundMenuItemRelease = 'mnus',
    /// Theme sound: window close press.
    kThemeSoundWindowClosePress = 'wclp',
    /// Theme sound: window close enter.
    kThemeSoundWindowCloseEnter = 'wcle',
    /// Theme sound: window close exit.
    kThemeSoundWindowCloseExit = 'wclx',
    /// Theme sound: window close release.
    kThemeSoundWindowCloseRelease = 'wclr',
    /// Theme sound: window zoom press.
    kThemeSoundWindowZoomPress = 'wzmp',
    /// Theme sound: window zoom enter.
    kThemeSoundWindowZoomEnter = 'wzme',
    /// Theme sound: window zoom exit.
    kThemeSoundWindowZoomExit = 'wzmx',
    /// Theme sound: window zoom release.
    kThemeSoundWindowZoomRelease = 'wzmr',
    /// Theme sound: window collapse press.
    kThemeSoundWindowCollapsePress = 'wcop',
    /// Theme sound: window collapse enter.
    kThemeSoundWindowCollapseEnter = 'wcoe',
    /// Theme sound: window collapse exit.
    kThemeSoundWindowCollapseExit = 'wcox',
    /// Theme sound: window collapse release.
    kThemeSoundWindowCollapseRelease = 'wcor',
    /// Theme sound: window drag boundary.
    kThemeSoundWindowDragBoundary = 'wdbd',
    /// Theme sound: util win close press.
    kThemeSoundUtilWinClosePress = 'uclp',
    /// Theme sound: util win close enter.
    kThemeSoundUtilWinCloseEnter = 'ucle',
    /// Theme sound: util win close exit.
    kThemeSoundUtilWinCloseExit = 'uclx',
    /// Theme sound: util win close release.
    kThemeSoundUtilWinCloseRelease = 'uclr',
    /// Theme sound: util win zoom press.
    kThemeSoundUtilWinZoomPress = 'uzmp',
    /// Theme sound: util win zoom enter.
    kThemeSoundUtilWinZoomEnter = 'uzme',
    /// Theme sound: util win zoom exit.
    kThemeSoundUtilWinZoomExit = 'uzmx',
    /// Theme sound: util win zoom release.
    kThemeSoundUtilWinZoomRelease = 'uzmr',
    /// Theme sound: util win collapse press.
    kThemeSoundUtilWinCollapsePress = 'ucop',
    /// Theme sound: util win collapse enter.
    kThemeSoundUtilWinCollapseEnter = 'ucoe',
    /// Theme sound: util win collapse exit.
    kThemeSoundUtilWinCollapseExit = 'ucox',
    /// Theme sound: util win collapse release.
    kThemeSoundUtilWinCollapseRelease = 'ucor',
    /// Theme sound: util win drag boundary.
    kThemeSoundUtilWinDragBoundary = 'udbd',
    /// Theme sound: window open.
    kThemeSoundWindowOpen = 'wopn',
    /// Theme sound: window close.
    kThemeSoundWindowClose = 'wcls',
    /// Theme sound: window zoom in.
    kThemeSoundWindowZoomIn = 'wzmi',
    /// Theme sound: window zoom out.
    kThemeSoundWindowZoomOut = 'wzmo',
    /// Theme sound: window collapse up.
    kThemeSoundWindowCollapseUp = 'wcol',
    /// Theme sound: window collapse down.
    kThemeSoundWindowCollapseDown = 'wexp',
    /// Theme sound: window activate.
    kThemeSoundWindowActivate = 'wact',
    /// Theme sound: util window open.
    kThemeSoundUtilWindowOpen = 'uopn',
    /// Theme sound: util window close.
    kThemeSoundUtilWindowClose = 'ucls',
    /// Theme sound: util window zoom in.
    kThemeSoundUtilWindowZoomIn = 'uzmi',
    /// Theme sound: util window zoom out.
    kThemeSoundUtilWindowZoomOut = 'uzmo',
    /// Theme sound: util window collapse up.
    kThemeSoundUtilWindowCollapseUp = 'ucol',
    /// Theme sound: util window collapse down.
    kThemeSoundUtilWindowCollapseDown = 'uexp',
    /// Theme sound: util window activate.
    kThemeSoundUtilWindowActivate = 'uact',
    /// Theme sound: dialog open.
    kThemeSoundDialogOpen = 'dopn',
    /// Theme sound: dialog close.
    kThemeSoundDialogClose = 'dlgc',
    /// Theme sound: alert open.
    kThemeSoundAlertOpen = 'aopn',
    /// Theme sound: alert close.
    kThemeSoundAlertClose = 'altc',
    /// Theme sound: popup window open.
    kThemeSoundPopupWindowOpen = 'pwop',
    /// Theme sound: popup window close.
    kThemeSoundPopupWindowClose = 'pwcl',
    /// Theme sound: button press.
    kThemeSoundButtonPress = 'btnp',
    /// Theme sound: button enter.
    kThemeSoundButtonEnter = 'btne',
    /// Theme sound: button exit.
    kThemeSoundButtonExit = 'btnx',
    /// Theme sound: button release.
    kThemeSoundButtonRelease = 'btnr',
    /// Theme sound: default button press.
    kThemeSoundDefaultButtonPress = 'dbtp',
    /// Theme sound: default button enter.
    kThemeSoundDefaultButtonEnter = 'dbte',
    /// Theme sound: default button exit.
    kThemeSoundDefaultButtonExit = 'dbtx',
    /// Theme sound: default button release.
    kThemeSoundDefaultButtonRelease = 'dbtr',
    /// Theme sound: cancel button press.
    kThemeSoundCancelButtonPress = 'cbtp',
    /// Theme sound: cancel button enter.
    kThemeSoundCancelButtonEnter = 'cbte',
    /// Theme sound: cancel button exit.
    kThemeSoundCancelButtonExit = 'cbtx',
    /// Theme sound: cancel button release.
    kThemeSoundCancelButtonRelease = 'cbtr',
    /// Theme sound: checkbox press.
    kThemeSoundCheckboxPress = 'chkp',
    /// Theme sound: checkbox enter.
    kThemeSoundCheckboxEnter = 'chke',
    /// Theme sound: checkbox exit.
    kThemeSoundCheckboxExit = 'chkx',
    /// Theme sound: checkbox release.
    kThemeSoundCheckboxRelease = 'chkr',
    /// Theme sound: radio press.
    kThemeSoundRadioPress = 'radp',
    /// Theme sound: radio enter.
    kThemeSoundRadioEnter = 'rade',
    /// Theme sound: radio exit.
    kThemeSoundRadioExit = 'radx',
    /// Theme sound: radio release.
    kThemeSoundRadioRelease = 'radr',
    /// Theme sound: scroll arrow press.
    kThemeSoundScrollArrowPress = 'sbap',
    /// Theme sound: scroll arrow enter.
    kThemeSoundScrollArrowEnter = 'sbae',
    /// Theme sound: scroll arrow exit.
    kThemeSoundScrollArrowExit = 'sbax',
    /// Theme sound: scroll arrow release.
    kThemeSoundScrollArrowRelease = 'sbar',
    /// Theme sound: scroll end of track.
    kThemeSoundScrollEndOfTrack = 'sbte',
    /// Theme sound: scroll track press.
    kThemeSoundScrollTrackPress = 'sbtp',
    /// Theme sound: slider end of track.
    kThemeSoundSliderEndOfTrack = 'slte',
    /// Theme sound: slider track press.
    kThemeSoundSliderTrackPress = 'sltp',
    /// Theme sound: balloon open.
    kThemeSoundBalloonOpen = 'blno',
    /// Theme sound: balloon close.
    kThemeSoundBalloonClose = 'blnc',
    /// Theme sound: bevel press.
    kThemeSoundBevelPress = 'bevp',
    /// Theme sound: bevel enter.
    kThemeSoundBevelEnter = 'beve',
    /// Theme sound: bevel exit.
    kThemeSoundBevelExit = 'bevx',
    /// Theme sound: bevel release.
    kThemeSoundBevelRelease = 'bevr',
    /// Theme sound: little arrow up press.
    kThemeSoundLittleArrowUpPress = 'laup',
    /// Theme sound: little arrow dn press.
    kThemeSoundLittleArrowDnPress = 'ladp',
    /// Theme sound: little arrow enter.
    kThemeSoundLittleArrowEnter = 'lare',
    /// Theme sound: little arrow exit.
    kThemeSoundLittleArrowExit = 'larx',
    /// Theme sound: little arrow up release.
    kThemeSoundLittleArrowUpRelease = 'laur',
    /// Theme sound: little arrow dn release.
    kThemeSoundLittleArrowDnRelease = 'ladr',
    /// Theme sound: popup press.
    kThemeSoundPopupPress = 'popp',
    /// Theme sound: popup enter.
    kThemeSoundPopupEnter = 'pope',
    /// Theme sound: popup exit.
    kThemeSoundPopupExit = 'popx',
    /// Theme sound: popup release.
    kThemeSoundPopupRelease = 'popr',
    /// Theme sound: disclosure press.
    kThemeSoundDisclosurePress = 'dscp',
    /// Theme sound: disclosure enter.
    kThemeSoundDisclosureEnter = 'dsce',
    /// Theme sound: disclosure exit.
    kThemeSoundDisclosureExit = 'dscx',
    /// Theme sound: disclosure release.
    kThemeSoundDisclosureRelease = 'dscr',
    /// Theme sound: tab pressed.
    kThemeSoundTabPressed = 'tabp',
    /// Theme sound: tab enter.
    kThemeSoundTabEnter = 'tabe',
    /// Theme sound: tab exit.
    kThemeSoundTabExit = 'tabx',
    /// Theme sound: tab release.
    kThemeSoundTabRelease = 'tabr',
    /// Theme sound: drag target hilite.
    kThemeSoundDragTargetHilite = 'dthi',
    /// Theme sound: drag target unhilite.
    kThemeSoundDragTargetUnhilite = 'dtuh',
    /// Theme sound: drag target drop.
    kThemeSoundDragTargetDrop = 'dtdr',
    /// Theme sound: empty trash.
    kThemeSoundEmptyTrash = 'ftrs',
    /// Theme sound: select item.
    kThemeSoundSelectItem = 'fsel',
    /// Theme sound: new item.
    kThemeSoundNewItem = 'fnew',
    /// Theme sound: receive drop.
    kThemeSoundReceiveDrop = 'fdrp',
    /// Theme sound: copy done.
    kThemeSoundCopyDone = 'fcpd',
    /// Theme sound: resolve alias.
    kThemeSoundResolveAlias = 'fral',
    /// Theme sound: launch app.
    kThemeSoundLaunchApp = 'flap',
    /// Theme sound: disk insert.
    kThemeSoundDiskInsert = 'dski',
    /// Theme sound: disk eject.
    kThemeSoundDiskEject = 'dske',
    /// Theme sound: finder drag on icon.
    kThemeSoundFinderDragOnIcon = 'fdon',
    /// Theme sound: finder drag off icon.
    kThemeSoundFinderDragOffIcon = 'fdof'
};

/// The theme sound kind type.
typedef OSType ThemeSoundKind;

/// Theme popup tab values.
enum {
    /// Theme popup tab: normal position.
    kThemePopupTabNormalPosition = 0,
    /// Theme popup tab: center on window.
    kThemePopupTabCenterOnWindow = 1,
    /// Theme popup tab: center on offset.
    kThemePopupTabCenterOnOffset = 2
};

/// The layout of a theme window metrics.
struct ThemeWindowMetrics {
    /// Metric size.
    UInt16 metricSize;
    /// Title height.
    SInt16 titleHeight;
    /// Title width.
    SInt16 titleWidth;
    /// Popup tab offset.
    SInt16 popupTabOffset;
    /// Popup tab width.
    SInt16 popupTabWidth;
    /// Popup tab position.
    UInt16 popupTabPosition;
};

/// The theme window metrics record.
typedef struct ThemeWindowMetrics ThemeWindowMetrics;

/// A pointer to a theme window metrics.
typedef ThemeWindowMetrics *ThemeWindowMetricsPtr;

/// The opaque struct behind a theme drawing state reference.
struct OpaqueThemeDrawingState;

/// An opaque reference to a theme drawing state.
typedef struct OpaqueThemeDrawingState *ThemeDrawingState;

/// The callback signature for theme tab title draw.
typedef void (*ThemeTabTitleDrawProcPtr)(const Rect *bounds, ThemeTabStyle style, ThemeTabDirection direction, SInt16 depth, Boolean isColorDev, URefCon userData);

/// The callback signature for theme erase.
typedef void (*ThemeEraseProcPtr)(const Rect *bounds, URefCon eraseData, SInt16 depth, Boolean isColorDev);

/// The callback signature for theme button draw.
typedef void (*ThemeButtonDrawProcPtr)(const Rect *bounds, ThemeButtonKind kind, const ThemeButtonDrawInfo *info, URefCon userData, SInt16 depth, Boolean isColorDev);

/// The callback signature for window title drawing.
typedef void (*WindowTitleDrawingProcPtr)(const Rect *bounds, SInt16 depth, Boolean colorDevice, URefCon userData);

/// The callback signature for theme iterator.
typedef Boolean (*ThemeIteratorProcPtr)(ConstStr255Param inFileName, SInt16 resID, Collection inThemeSettings, PRefCon inUserData);

/// A universal procedure pointer to a theme tab title draw callback.
typedef ThemeTabTitleDrawProcPtr ThemeTabTitleDrawUPP;

/// A universal procedure pointer to a theme erase callback.
typedef ThemeEraseProcPtr ThemeEraseUPP;

/// A universal procedure pointer to a theme button draw callback.
typedef ThemeButtonDrawProcPtr ThemeButtonDrawUPP;

/// A universal procedure pointer to a window title drawing callback.
typedef WindowTitleDrawingProcPtr WindowTitleDrawingUPP;

/// A universal procedure pointer to a theme iterator callback.
typedef ThemeIteratorProcPtr ThemeIteratorUPP;

/// Wraps a procedure as a theme tab title draw UPP.
extern ThemeTabTitleDrawUPP NewThemeTabTitleDrawUPP(ThemeTabTitleDrawProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a theme erase UPP.
extern ThemeEraseUPP NewThemeEraseUPP(ThemeEraseProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a theme button draw UPP.
extern ThemeButtonDrawUPP NewThemeButtonDrawUPP(ThemeButtonDrawProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a window title drawing UPP.
extern WindowTitleDrawingUPP NewWindowTitleDrawingUPP(WindowTitleDrawingProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a theme iterator UPP.
extern ThemeIteratorUPP NewThemeIteratorUPP(ThemeIteratorProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a theme tab title draw UPP.
extern void DisposeThemeTabTitleDrawUPP(ThemeTabTitleDrawUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a theme erase UPP.
extern void DisposeThemeEraseUPP(ThemeEraseUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a theme button draw UPP.
extern void DisposeThemeButtonDrawUPP(ThemeButtonDrawUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a window title drawing UPP.
extern void DisposeWindowTitleDrawingUPP(WindowTitleDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a theme iterator UPP.
extern void DisposeThemeIteratorUPP(ThemeIteratorUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a theme tab title draw UPP wraps.
extern void InvokeThemeTabTitleDrawUPP(const Rect *bounds, ThemeTabStyle style, ThemeTabDirection direction, SInt16 depth, Boolean isColorDev, URefCon userData, ThemeTabTitleDrawUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a theme erase UPP wraps.
extern void InvokeThemeEraseUPP(const Rect *bounds, URefCon eraseData, SInt16 depth, Boolean isColorDev, ThemeEraseUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a theme button draw UPP wraps.
extern void InvokeThemeButtonDrawUPP(const Rect *bounds, ThemeButtonKind kind, const ThemeButtonDrawInfo *info, URefCon userData, SInt16 depth, Boolean isColorDev, ThemeButtonDrawUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a window title drawing UPP wraps.
extern void InvokeWindowTitleDrawingUPP(const Rect *bounds, SInt16 depth, Boolean colorDevice, URefCon userData, WindowTitleDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a theme iterator UPP wraps.
extern Boolean InvokeThemeIteratorUPP(ConstStr255Param inFileName, SInt16 resID, Collection inThemeSettings, PRefCon inUserData, ThemeIteratorUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Inline and macro forms of the theme tab title draw UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ThemeTabTitleDrawUPP NewThemeTabTitleDrawUPP(ThemeTabTitleDrawProcPtr userRoutine) { return userRoutine; }
    inline void DisposeThemeTabTitleDrawUPP(ThemeTabTitleDrawUPP) { }
    inline void InvokeThemeTabTitleDrawUPP(const Rect *bounds, ThemeTabStyle style, ThemeTabDirection direction, SInt16 depth, Boolean isColorDev, URefCon userData, ThemeTabTitleDrawUPP userUPP) { (*userUPP)(bounds, style, direction, depth, isColorDev, userData); }
#else
    #define NewThemeTabTitleDrawUPP(userRoutine) ((ThemeTabTitleDrawUPP)userRoutine)
    #define DisposeThemeTabTitleDrawUPP(userUPP)
    #define InvokeThemeTabTitleDrawUPP(bounds, style, direction, depth, isColorDev, userData, userUPP) (*userUPP)(bounds, style, direction, depth, isColorDev, userData)
#endif

/// Inline and macro forms of the theme erase UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ThemeEraseUPP NewThemeEraseUPP(ThemeEraseProcPtr userRoutine) { return userRoutine; }
    inline void DisposeThemeEraseUPP(ThemeEraseUPP) { }
    inline void InvokeThemeEraseUPP(const Rect *bounds, URefCon eraseData, SInt16 depth, Boolean isColorDev, ThemeEraseUPP userUPP) { (*userUPP)(bounds, eraseData, depth, isColorDev); }
#else
    #define NewThemeEraseUPP(userRoutine) ((ThemeEraseUPP)userRoutine)
    #define DisposeThemeEraseUPP(userUPP)
    #define InvokeThemeEraseUPP(bounds, eraseData, depth, isColorDev, userUPP) (*userUPP)(bounds, eraseData, depth, isColorDev)
#endif

/// Inline and macro forms of the theme button draw UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ThemeButtonDrawUPP NewThemeButtonDrawUPP(ThemeButtonDrawProcPtr userRoutine) { return userRoutine; }
    inline void DisposeThemeButtonDrawUPP(ThemeButtonDrawUPP) { }
    inline void InvokeThemeButtonDrawUPP(const Rect *bounds, ThemeButtonKind kind, const ThemeButtonDrawInfo *info, URefCon userData, SInt16 depth, Boolean isColorDev, ThemeButtonDrawUPP userUPP) { (*userUPP)(bounds, kind, info, userData, depth, isColorDev); }
#else
    #define NewThemeButtonDrawUPP(userRoutine) ((ThemeButtonDrawUPP)userRoutine)
    #define DisposeThemeButtonDrawUPP(userUPP)
    #define InvokeThemeButtonDrawUPP(bounds, kind, info, userData, depth, isColorDev, userUPP) (*userUPP)(bounds, kind, info, userData, depth, isColorDev)
#endif

/// Inline and macro forms of the window title drawing UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline WindowTitleDrawingUPP NewWindowTitleDrawingUPP(WindowTitleDrawingProcPtr userRoutine) { return userRoutine; }
    inline void DisposeWindowTitleDrawingUPP(WindowTitleDrawingUPP) { }
    inline void InvokeWindowTitleDrawingUPP(const Rect *bounds, SInt16 depth, Boolean colorDevice, URefCon userData, WindowTitleDrawingUPP userUPP) { (*userUPP)(bounds, depth, colorDevice, userData); }
#else
    #define NewWindowTitleDrawingUPP(userRoutine) ((WindowTitleDrawingUPP)userRoutine)
    #define DisposeWindowTitleDrawingUPP(userUPP)
    #define InvokeWindowTitleDrawingUPP(bounds, depth, colorDevice, userData, userUPP) (*userUPP)(bounds, depth, colorDevice, userData)
#endif

/// Inline and macro forms of the theme iterator UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ThemeIteratorUPP NewThemeIteratorUPP(ThemeIteratorProcPtr userRoutine) { return userRoutine; }
    inline void DisposeThemeIteratorUPP(ThemeIteratorUPP) { }
    inline Boolean InvokeThemeIteratorUPP(ConstStr255Param inFileName, SInt16 resID, Collection inThemeSettings, PRefCon inUserData, ThemeIteratorUPP userUPP) { return (*userUPP)(inFileName, resID, inThemeSettings, inUserData); }
#else
    #define NewThemeIteratorUPP(userRoutine) ((ThemeIteratorUPP)userRoutine)
    #define DisposeThemeIteratorUPP(userUPP)
    #define InvokeThemeIteratorUPP(inFileName, resID, inThemeSettings, inUserData, userUPP) (*userUPP)(inFileName, resID, inThemeSettings, inUserData)
#endif

/// The callback signature for menu title drawing.
typedef void (*MenuTitleDrawingProcPtr)(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData);

/// The callback signature for menu item drawing.
typedef void (*MenuItemDrawingProcPtr)(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData);

/// A universal procedure pointer to a menu title drawing callback.
typedef MenuTitleDrawingProcPtr MenuTitleDrawingUPP;

/// A universal procedure pointer to a menu item drawing callback.
typedef MenuItemDrawingProcPtr MenuItemDrawingUPP;

/// Wraps a procedure as a menu title drawing UPP.
extern MenuTitleDrawingUPP NewMenuTitleDrawingUPP(MenuTitleDrawingProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a menu item drawing UPP.
extern MenuItemDrawingUPP NewMenuItemDrawingUPP(MenuItemDrawingProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a menu title drawing UPP.
extern void DisposeMenuTitleDrawingUPP(MenuTitleDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a menu item drawing UPP.
extern void DisposeMenuItemDrawingUPP(MenuItemDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a menu title drawing UPP wraps.
extern void InvokeMenuTitleDrawingUPP(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuTitleDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a menu item drawing UPP wraps.
extern void InvokeMenuItemDrawingUPP(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuItemDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Inline and macro forms of the menu title drawing UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline MenuTitleDrawingUPP NewMenuTitleDrawingUPP(MenuTitleDrawingProcPtr userRoutine) { return userRoutine; }
    inline void DisposeMenuTitleDrawingUPP(MenuTitleDrawingUPP) { }
    inline void InvokeMenuTitleDrawingUPP(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuTitleDrawingUPP userUPP) { (*userUPP)(inBounds, inDepth, inIsColorDevice, inUserData); }
#else
    #define NewMenuTitleDrawingUPP(userRoutine) ((MenuTitleDrawingUPP)userRoutine)
    #define DisposeMenuTitleDrawingUPP(userUPP)
    #define InvokeMenuTitleDrawingUPP(inBounds, inDepth, inIsColorDevice, inUserData, userUPP) (*userUPP)(inBounds, inDepth, inIsColorDevice, inUserData)
#endif

/// Inline and macro forms of the menu item drawing UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline MenuItemDrawingUPP NewMenuItemDrawingUPP(MenuItemDrawingProcPtr userRoutine) { return userRoutine; }
    inline void DisposeMenuItemDrawingUPP(MenuItemDrawingUPP) { }
    inline void InvokeMenuItemDrawingUPP(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuItemDrawingUPP userUPP) { (*userUPP)(inBounds, inDepth, inIsColorDevice, inUserData); }
#else
    #define NewMenuItemDrawingUPP(userRoutine) ((MenuItemDrawingUPP)userRoutine)
    #define DisposeMenuItemDrawingUPP(userUPP)
    #define InvokeMenuItemDrawingUPP(inBounds, inDepth, inIsColorDevice, inUserData, userUPP) (*userUPP)(inBounds, inDepth, inIsColorDevice, inUserData)
#endif

/// Appearance values.
enum {
    /// Error: appearance bad brush index.
    appearanceBadBrushIndexErr = -30560,
    /// Error: appearance process registered.
    appearanceProcessRegisteredErr = -30561,
    /// Error: appearance process not registered.
    appearanceProcessNotRegisteredErr = -30562,
    /// Error: appearance bad text color index.
    appearanceBadTextColorIndexErr = -30563,
    /// Appearance: theme has no accents.
    appearanceThemeHasNoAccents = -30564,
    /// Error: appearance bad cursor index.
    appearanceBadCursorIndexErr = -30565
};

/// Theme values.
enum {
    /// Theme: active dialog background brush.
    kThemeActiveDialogBackgroundBrush = kThemeBrushDialogBackgroundActive,
    /// Theme: inactive dialog background brush.
    kThemeInactiveDialogBackgroundBrush = kThemeBrushDialogBackgroundInactive,
    /// Theme: active alert background brush.
    kThemeActiveAlertBackgroundBrush = kThemeBrushAlertBackgroundActive,
    /// Theme: inactive alert background brush.
    kThemeInactiveAlertBackgroundBrush = kThemeBrushAlertBackgroundInactive,
    /// Theme: active modeless dialog background brush.
    kThemeActiveModelessDialogBackgroundBrush = kThemeBrushModelessDialogBackgroundActive,
    /// Theme: inactive modeless dialog background brush.
    kThemeInactiveModelessDialogBackgroundBrush = kThemeBrushModelessDialogBackgroundInactive,
    /// Theme: active utility window background brush.
    kThemeActiveUtilityWindowBackgroundBrush = kThemeBrushUtilityWindowBackgroundActive,
    /// Theme: inactive utility window background brush.
    kThemeInactiveUtilityWindowBackgroundBrush = kThemeBrushUtilityWindowBackgroundInactive,
    /// Theme: list view sort column background brush.
    kThemeListViewSortColumnBackgroundBrush = kThemeBrushListViewSortColumnBackground,
    /// Theme: list view background brush.
    kThemeListViewBackgroundBrush = kThemeBrushListViewBackground,
    /// Theme: icon label background brush.
    kThemeIconLabelBackgroundBrush = kThemeBrushIconLabelBackground,
    /// Theme: list view separator brush.
    kThemeListViewSeparatorBrush = kThemeBrushListViewSeparator,
    /// Theme: chasing arrows brush.
    kThemeChasingArrowsBrush = kThemeBrushChasingArrows,
    /// Theme: drag hilite brush.
    kThemeDragHiliteBrush = kThemeBrushDragHilite,
    /// Theme: document window background brush.
    kThemeDocumentWindowBackgroundBrush = kThemeBrushDocumentWindowBackground,
    /// Theme: finder window background brush.
    kThemeFinderWindowBackgroundBrush = kThemeBrushFinderWindowBackground
};

/// Theme values.
enum {
    /// Theme: active scroll bar delimiter brush.
    kThemeActiveScrollBarDelimiterBrush = kThemeBrushScrollBarDelimiterActive,
    /// Theme: inactive scroll bar delimiter brush.
    kThemeInactiveScrollBarDelimiterBrush = kThemeBrushScrollBarDelimiterInactive,
    /// Theme: focus highlight brush.
    kThemeFocusHighlightBrush = kThemeBrushFocusHighlight,
    /// Theme: active popup arrow brush.
    kThemeActivePopupArrowBrush = kThemeBrushPopupArrowActive,
    /// Theme: pressed popup arrow brush.
    kThemePressedPopupArrowBrush = kThemeBrushPopupArrowPressed,
    /// Theme: inactive popup arrow brush.
    kThemeInactivePopupArrowBrush = kThemeBrushPopupArrowInactive,
    /// Theme: apple guide coachmark brush.
    kThemeAppleGuideCoachmarkBrush = kThemeBrushAppleGuideCoachmark
};

/// Theme values.
enum {
    /// Theme: active dialog text color.
    kThemeActiveDialogTextColor = kThemeTextColorDialogActive,
    /// Theme: inactive dialog text color.
    kThemeInactiveDialogTextColor = kThemeTextColorDialogInactive,
    /// Theme: active alert text color.
    kThemeActiveAlertTextColor = kThemeTextColorAlertActive,
    /// Theme: inactive alert text color.
    kThemeInactiveAlertTextColor = kThemeTextColorAlertInactive,
    /// Theme: active modeless dialog text color.
    kThemeActiveModelessDialogTextColor = kThemeTextColorModelessDialogActive,
    /// Theme: inactive modeless dialog text color.
    kThemeInactiveModelessDialogTextColor = kThemeTextColorModelessDialogInactive,
    /// Theme: active window header text color.
    kThemeActiveWindowHeaderTextColor = kThemeTextColorWindowHeaderActive,
    /// Theme: inactive window header text color.
    kThemeInactiveWindowHeaderTextColor = kThemeTextColorWindowHeaderInactive,
    /// Theme: active placard text color.
    kThemeActivePlacardTextColor = kThemeTextColorPlacardActive,
    /// Theme: inactive placard text color.
    kThemeInactivePlacardTextColor = kThemeTextColorPlacardInactive,
    /// Theme: pressed placard text color.
    kThemePressedPlacardTextColor = kThemeTextColorPlacardPressed,
    /// Theme: active push button text color.
    kThemeActivePushButtonTextColor = kThemeTextColorPushButtonActive,
    /// Theme: inactive push button text color.
    kThemeInactivePushButtonTextColor = kThemeTextColorPushButtonInactive,
    /// Theme: pressed push button text color.
    kThemePressedPushButtonTextColor = kThemeTextColorPushButtonPressed,
    /// Theme: active bevel button text color.
    kThemeActiveBevelButtonTextColor = kThemeTextColorBevelButtonActive,
    /// Theme: inactive bevel button text color.
    kThemeInactiveBevelButtonTextColor = kThemeTextColorBevelButtonInactive,
    /// Theme: pressed bevel button text color.
    kThemePressedBevelButtonTextColor = kThemeTextColorBevelButtonPressed,
    /// Theme: active popup button text color.
    kThemeActivePopupButtonTextColor = kThemeTextColorPopupButtonActive,
    /// Theme: inactive popup button text color.
    kThemeInactivePopupButtonTextColor = kThemeTextColorPopupButtonInactive,
    /// Theme: pressed popup button text color.
    kThemePressedPopupButtonTextColor = kThemeTextColorPopupButtonPressed,
    /// Theme: icon label text color.
    kThemeIconLabelTextColor = kThemeTextColorIconLabel,
    /// Theme: list view text color.
    kThemeListViewTextColor = kThemeTextColorListView
};

/// Theme values.
enum {
    /// Theme: active document window title text color.
    kThemeActiveDocumentWindowTitleTextColor = kThemeTextColorDocumentWindowTitleActive,
    /// Theme: inactive document window title text color.
    kThemeInactiveDocumentWindowTitleTextColor = kThemeTextColorDocumentWindowTitleInactive,
    /// Theme: active movable modal window title text color.
    kThemeActiveMovableModalWindowTitleTextColor = kThemeTextColorMovableModalWindowTitleActive,
    /// Theme: inactive movable modal window title text color.
    kThemeInactiveMovableModalWindowTitleTextColor = kThemeTextColorMovableModalWindowTitleInactive,
    /// Theme: active utility window title text color.
    kThemeActiveUtilityWindowTitleTextColor = kThemeTextColorUtilityWindowTitleActive,
    /// Theme: inactive utility window title text color.
    kThemeInactiveUtilityWindowTitleTextColor = kThemeTextColorUtilityWindowTitleInactive,
    /// Theme: active popup window title color.
    kThemeActivePopupWindowTitleColor = kThemeTextColorPopupWindowTitleActive,
    /// Theme: inactive popup window title color.
    kThemeInactivePopupWindowTitleColor = kThemeTextColorPopupWindowTitleInactive,
    /// Theme: active root menu text color.
    kThemeActiveRootMenuTextColor = kThemeTextColorRootMenuActive,
    /// Theme: selected root menu text color.
    kThemeSelectedRootMenuTextColor = kThemeTextColorRootMenuSelected,
    /// Theme: disabled root menu text color.
    kThemeDisabledRootMenuTextColor = kThemeTextColorRootMenuDisabled,
    /// Theme: active menu item text color.
    kThemeActiveMenuItemTextColor = kThemeTextColorMenuItemActive,
    /// Theme: selected menu item text color.
    kThemeSelectedMenuItemTextColor = kThemeTextColorMenuItemSelected,
    /// Theme: disabled menu item text color.
    kThemeDisabledMenuItemTextColor = kThemeTextColorMenuItemDisabled,
    /// Theme: active popup label text color.
    kThemeActivePopupLabelTextColor = kThemeTextColorPopupLabelActive,
    /// Theme: inactive popup label text color.
    kThemeInactivePopupLabelTextColor = kThemeTextColorPopupLabelInactive
};

/// Constants.
enum {
    /// AE theme switch.
    kAEThemeSwitch = kAEAppearanceChanged
};

/// Theme values.
enum {
    /// Theme: no adornment.
    kThemeNoAdornment = kThemeAdornmentNone,
    /// Theme: default adornment.
    kThemeDefaultAdornment = kThemeAdornmentDefault,
    /// Theme: focus adornment.
    kThemeFocusAdornment = kThemeAdornmentFocus,
    /// Theme: right to left adornment.
    kThemeRightToLeftAdornment = kThemeAdornmentRightToLeft,
    /// Theme: draw indicator only.
    kThemeDrawIndicatorOnly = kThemeAdornmentDrawIndicatorOnly
};

/// Constants.
enum {
    /// Theme brush passive area fill.
    kThemeBrushPassiveAreaFill = kThemeBrushStaticAreaFill
};

/// Theme values.
enum {
    /// Theme: scroll bar.
    kThemeScrollBar = kThemeMediumScrollBar,
    /// Theme: slider.
    kThemeSlider = kThemeMediumSlider,
    /// Theme: progress bar.
    kThemeProgressBar = kThemeMediumProgressBar,
    /// Theme: indeterminate bar.
    kThemeIndeterminateBar = kThemeMediumIndeterminateBar
};

#if !__LP64__

// The Appearance Manager's QuickDraw drawing.

/// Draws a window header's background in a rectangle.
extern OSStatus DrawThemeWindowHeader(const Rect *inRect, ThemeDrawState inState);

/// Draws a list view window header's background in a rectangle.
extern OSStatus DrawThemeWindowListViewHeader(const Rect *inRect, ThemeDrawState inState);

/// Draws a placard in a rectangle.
extern OSStatus DrawThemePlacard(const Rect *inRect, ThemeDrawState inState);

/// Draws the frame of an editable text field around a rectangle.
extern OSStatus DrawThemeEditTextFrame(const Rect *inRect, ThemeDrawState inState);

/// Draws the frame of a list box around a rectangle.
extern OSStatus DrawThemeListBoxFrame(const Rect *inRect, ThemeDrawState inState);

/// Draws a primary group box in a rectangle.
extern OSStatus DrawThemePrimaryGroup(const Rect *inRect, ThemeDrawState inState);

/// Draws a secondary group box in a rectangle.
extern OSStatus DrawThemeSecondaryGroup(const Rect *inRect, ThemeDrawState inState);

/// Draws a separator line in a rectangle.
extern OSStatus DrawThemeSeparator(const Rect *inRect, ThemeDrawState inState);

/// Draws a modeless dialog's frame around a rectangle.
extern OSStatus DrawThemeModelessDialogFrame(const Rect *inRect, ThemeDrawState inState);

/// Draws a tab pane in a rectangle.
extern OSStatus DrawThemeTabPane(const Rect *inRect, ThemeDrawState inState);

/// Draws a slider tick mark in a rectangle.
extern OSStatus DrawThemeTickMark(const Rect *bounds, ThemeDrawState state);

/// Draws a well in a rectangle, its center filled or not.
extern OSStatus DrawThemeGenericWell(const Rect *inRect, ThemeDrawState inState, Boolean inFillCenter);

/// Draws the focus ring around a rectangle that has the focus.
extern OSStatus DrawThemeFocusRect(const Rect *inRect, Boolean inHasFocus);

/// Draws the focus ring around a region that has the focus.
extern OSStatus DrawThemeFocusRegion(RgnHandle inRegion, Boolean inHasFocus);

/// Draws a button of a kind in a state and value; procedures erase its background and draw its label.
extern OSStatus DrawThemeButton(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inNewInfo, const ThemeButtonDrawInfo *inPrevInfo, ThemeEraseUPP inEraseProc, ThemeButtonDrawUPP inLabelProc, URefCon inUserData);

/// The region a button of a kind covers.
extern OSStatus GetThemeButtonRegion(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inNewInfo, RgnHandle outRegion);

/// The rectangle a button's label goes in.
extern OSStatus GetThemeButtonContentBounds(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inDrawInfo, Rect *outBounds);

/// The rectangle a button draws over.
extern OSStatus GetThemeButtonBackgroundBounds(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inDrawInfo, Rect *outBounds);

/// Draws a tab of a style and direction; a procedure draws its title.
extern OSStatus DrawThemeTab(const Rect *inRect, ThemeTabStyle inStyle, ThemeTabDirection inDirection, ThemeTabTitleDrawUPP labelProc, URefCon userData);

/// The region a tab covers.
extern OSStatus GetThemeTabRegion(const Rect *inRect, ThemeTabStyle inStyle, ThemeTabDirection inDirection, RgnHandle ioRgn);

/// Draws the menu bar's background.
extern OSStatus DrawThemeMenuBarBackground(const Rect *inBounds, ThemeMenuBarState inState, UInt32 inAttributes);

/// Draws a menu title's highlight; a procedure draws the title.
extern OSStatus DrawThemeMenuTitle(const Rect *inMenuBarRect, const Rect *inTitleRect, ThemeMenuState inState, UInt32 inAttributes, MenuTitleDrawingUPP inTitleProc, URefCon inTitleData);

/// Draws a menu item's highlight; a procedure draws the item.
extern OSStatus DrawThemeMenuItem(const Rect *inMenuRect, const Rect *inItemRect, SInt16 inVirtualMenuTop, SInt16 inVirtualMenuBottom, ThemeMenuState inState, ThemeMenuItemType inItemType, MenuItemDrawingUPP inDrawProc, URefCon inUserData);

/// Draws a menu separator item.
extern OSStatus DrawThemeMenuSeparator(const Rect *inItemRect);

/// The region a menu's background covers.
extern OSStatus GetThemeMenuBackgroundRegion(const Rect *inMenuRect, ThemeMenuType menuType, RgnHandle region);

/// Draws a pop-up menu's arrow of an orientation and size.
extern OSStatus DrawThemePopupArrow(const Rect *bounds, ThemeArrowOrientation orientation, ThemePopupArrowSize size, ThemeDrawState state, ThemeEraseUPP eraseProc, URefCon eraseData);

/// Draws one frame of the chasing arrows.
extern OSStatus DrawThemeChasingArrows(const Rect *bounds, UInt32 theIndex, ThemeDrawState state, ThemeEraseUPP eraseProc, URefCon eraseData);

/// Draws a size box at a point, facing a direction.
extern OSStatus DrawThemeStandaloneGrowBox(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, ThemeDrawState state);

/// The rectangle a size box at a point covers.
extern OSStatus GetThemeStandaloneGrowBoxBounds(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, Rect *bounds);

/// Sets the current port's pen to a theme brush.
extern OSStatus SetThemePen(ThemeBrush inBrush, SInt16 inDepth, Boolean inIsColorDevice);

/// Sets the current port's background to a theme brush.
extern OSStatus SetThemeBackground(ThemeBrush inBrush, SInt16 inDepth, Boolean inIsColorDevice);

/// Sets the current port's text color to a theme text color.
extern OSStatus SetThemeTextColor(ThemeTextColor inColor, SInt16 inDepth, Boolean inIsColorDevice);

/// A theme brush's color.
extern OSStatus GetThemeBrushAsColor(ThemeBrush inBrush, SInt16 inDepth, Boolean inColorDev, RGBColor *outColor);

/// A theme text color's color.
extern OSStatus GetThemeTextColor(ThemeTextColor inColor, SInt16 inDepth, Boolean inColorDev, RGBColor *outColor);

/// The theme's scroll bar thumb style.
extern OSStatus GetThemeScrollBarThumbStyle(ThemeScrollBarThumbStyle *outStyle);

/// The theme's scroll bar arrow style.
extern OSStatus GetThemeScrollBarArrowStyle(ThemeScrollBarArrowStyle *outStyle);

/// The theme's check box style.
extern OSStatus GetThemeCheckBoxStyle(ThemeCheckBoxStyle *outStyle);

/// Registers the program as drawing with the theme.
extern OSStatus RegisterAppearanceClient(void);

/// Unregisters the program as drawing with the theme.
extern OSStatus UnregisterAppearanceClient(void);

/// Whether a process draws with the theme.
extern Boolean IsAppearanceClient(const ProcessSerialNumber *process);

/// Saves a copy of the current port's colors, pen and text settings.
extern OSStatus GetThemeDrawingState(ThemeDrawingState *outState);

/// Puts a saved drawing state back in the current port, disposing of it if asked.
extern OSStatus SetThemeDrawingState(ThemeDrawingState inState, Boolean inDisposeNow);

/// Disposes of a saved drawing state.
extern OSStatus DisposeThemeDrawingState(ThemeDrawingState inState);

/// Gives the current port a white background, a normal pen and srcOr text.
extern OSStatus NormalizeThemeDrawingState(void);

#endif /* !__LP64__ */

#if !__LP64__

// The Appearance Manager's tracks and window frames.

/// Draws a scroll bar, slider or progress track; a procedure erases its bounds first.
extern OSStatus DrawThemeTrack(const ThemeTrackDrawInfo *drawInfo, RgnHandle rgnGhost, ThemeEraseUPP eraseProc, URefCon eraseData);

/// Draws a slider's tick marks.
extern OSStatus DrawThemeTrackTickMarks(const ThemeTrackDrawInfo *drawInfo, ItemCount numTicks, ThemeEraseUPP eraseProc, URefCon eraseData);

/// Whether a point is on one of a track's parts, and which.
extern Boolean HitTestThemeTrack(const ThemeTrackDrawInfo *drawInfo, Point mousePoint, AppearancePartCode *partHit);

/// The rectangle of a track's own bar.
extern OSStatus GetThemeTrackBounds(const ThemeTrackDrawInfo *drawInfo, Rect *bounds);

/// The rectangle a track's thumb can be dragged in.
extern OSStatus GetThemeTrackDragRect(const ThemeTrackDrawInfo *drawInfo, Rect *dragRect);

/// The region a track's thumb covers.
extern OSStatus GetThemeTrackThumbRgn(const ThemeTrackDrawInfo *drawInfo, RgnHandle thumbRgn);

/// A track thumb's position, moved by an offset.
extern OSStatus GetThemeTrackThumbPositionFromOffset(const ThemeTrackDrawInfo *drawInfo, Point thumbOffset, SInt32 *relativePosition);

/// A track thumb's position, from where its region is.
extern OSStatus GetThemeTrackThumbPositionFromRegion(const ThemeTrackDrawInfo *drawInfo, RgnHandle thumbRgn, SInt32 *relativePosition);

/// The value a track's thumb position stands for.
extern OSStatus GetThemeTrackLiveValue(const ThemeTrackDrawInfo *drawInfo, SInt32 relativePosition, SInt32 *value);

/// A scroll bar's track, its arrows included.
extern OSStatus GetThemeScrollBarTrackRect(const Rect *bounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Rect *trackBounds);

/// Gives a scroll bar's track; the arrows are drawn with the track.
extern OSStatus DrawThemeScrollBarArrows(const Rect *bounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Rect *trackBounds);

/// Whether a point is on a scroll bar's arrows, and which.
extern Boolean HitTestThemeScrollBarArrows(const Rect *scrollBarBounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Point ptHit, Rect *trackBounds, AppearancePartCode *partcode);

/// Draws a window's frame around its content; a procedure draws the title.
extern OSStatus DrawThemeWindowFrame(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, WindowTitleDrawingUPP titleProc, URefCon titleData);

/// A region of a window's frame.
extern OSStatus GetThemeWindowRegion(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, AppearanceRegionCode winRegion, RgnHandle rgn);

/// Whether a point is in one of a window frame's regions, and which.
extern Boolean GetThemeWindowRegionHit(ThemeWindowType flavor, const Rect *inContRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes inAttributes, Point inPoint, AppearanceRegionCode *outRegionHit);

#endif /* !__LP64__ */

#if !__LP64__

// Theme text and fonts.

/// A theme font's family name, size and style.
extern OSStatus GetThemeFont(ThemeFontID inFontID, ScriptCode inScript, Str255 outFontName, SInt16 *outFontSize, Style *outStyle);

/// Sets the current port in a theme font.
extern OSStatus UseThemeFont(ThemeFontID inFontID, ScriptCode inScript);

/// How far the theme text's shadow reaches: nowhere.
extern OSStatus GetThemeTextShadowOutset(ThemeFontID inFontID, ThemeDrawState inState, Rect *outOutset);

/// How big text is in a theme font.
extern OSStatus GetThemeTextDimensions(CFStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, Boolean inWrapToWidth, Point *ioBounds, SInt16 *outBaseline);

/// Draws text in a theme font in a rectangle of the current port.
extern OSStatus DrawThemeTextBox(CFStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, Boolean inWrapToWidth, const Rect *inBoundingBox, SInt16 inJust, CGContextRef inContext);

/// Cuts a string to fit a width, with an ellipsis.
extern OSStatus TruncateThemeText(CFMutableStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, SInt16 inPixelWidthLimit, TruncCode inTruncWhere, Boolean *outTruncated);

#endif /* !__LP64__ */

#if !__LP64__

// Title bar widgets, backgrounds and cursors.

/// Draws one of a window frame's title bar widgets.
extern OSStatus DrawThemeTitleBarWidget(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, ThemeTitleBarWidget widget);

/// Draws nothing: the scroll bars draw their own edges.
extern OSStatus DrawThemeScrollBarDelimiters(ThemeWindowType flavor, const Rect *inContRect, ThemeDrawState state, ThemeWindowAttributes attributes);

/// Draws the grow box's square where a window can't grow.
extern OSStatus DrawThemeStandaloneNoGrowBox(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, ThemeDrawState state);

/// Draws a menu's background.
extern OSStatus DrawThemeMenuBackground(const Rect *inMenuRect, ThemeMenuType inMenuType);

/// Sets the background a kind of piece is erased with.
extern OSStatus ApplyThemeBackground(ThemeBackgroundKind inKind, const Rect *bounds, ThemeDrawState inState, SInt16 inDepth, Boolean inColorDev);

/// Answers that the theme has no accent colors.
extern OSStatus GetThemeAccentColors(CTabHandle *outColors);

/// Makes a window's content color a brush's.
extern OSStatus SetThemeWindowBackground(WindowRef inWindow, ThemeBrush inBrush, Boolean inUpdate);

/// Sets the text color for a window's dialog text.
extern OSStatus SetThemeTextColorForWindow(WindowRef inWindow, Boolean inActive, SInt16 inDepth, Boolean inColorDev);

/// Accepts one of the theme's cursors.
extern OSStatus SetThemeCursor(ThemeCursor inCursor);

/// Sets a theme cursor that can animate, at a step of its animation.
extern OSStatus SetAnimatedThemeCursor(ThemeCursor inCursor, UInt32 inAnimationStep);

/// Whether the theme is drawn in color at a depth.
extern Boolean IsThemeInColor(SInt16 inDepth, Boolean inIsColorDevice);

/// Whether a file type is a theme file's.
extern Boolean IsValidAppearanceFileType(OSType fileType);

#endif /* !__LP64__ */

#pragma pack(pop)

#if !__LP64__
/// Puts the theme's settings in a collection.
extern OSStatus GetTheme(Collection ioCollection);

/// Does nothing: the theme can't be changed.
extern OSStatus SetTheme(Collection ioCollection);

/// Does nothing: the callback isn't called.
extern OSStatus IterateThemes(ThemeIteratorUPP inProc, PRefCon inUserData);

/// Plays a sound of the theme, which has none.
extern OSStatus PlayThemeSound(ThemeSoundKind kind);

/// Starts a drag's sound, which the theme has none of.
extern OSStatus BeginThemeDragSound(ThemeDragSoundKind kind);

/// Ends a drag's sound.
extern OSStatus EndThemeDragSound(void);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __APPEARANCE__ */
