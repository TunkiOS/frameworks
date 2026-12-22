/// Rez definitions for Appearance.h: its constants and resource templates.

#ifndef __APPEARANCE_R__
#define __APPEARANCE_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Appearance event class.
#define kAppearanceEventClass 'appr'
/// AE appearance changed.
#define kAEAppearanceChanged 'thme'
/// AE system font changed.
#define kAESystemFontChanged 'sysf'
/// AE small system font changed.
#define kAESmallSystemFontChanged 'ssfn'
/// AE views font changed.
#define kAEViewsFontChanged 'vfnt'

/// Theme data file type.
#define kThemeDataFileType 'thme'
/// Theme platinum file type.
#define kThemePlatinumFileType 'pltn'
/// Theme custom themes file type.
#define kThemeCustomThemesFileType 'scen'
/// Theme sound track file type.
#define kThemeSoundTrackFileType 'tsnd'

/// Appearance part meta none.
#define kAppearancePartMetaNone 0
/// Appearance part meta disabled.
#define kAppearancePartMetaDisabled 254
/// Appearance part meta inactive.
#define kAppearancePartMetaInactive 255
/// Appearance part indicator.
#define kAppearancePartIndicator 129
/// Appearance part up button.
#define kAppearancePartUpButton 20
/// Appearance part down button.
#define kAppearancePartDownButton 21
/// Appearance part left button.
#define kAppearancePartLeftButton 20
/// Appearance part right button.
#define kAppearancePartRightButton 21
/// Appearance part page up area.
#define kAppearancePartPageUpArea 22
/// Appearance part page down area.
#define kAppearancePartPageDownArea 23
/// Appearance part page left area.
#define kAppearancePartPageLeftArea 22
/// Appearance part page right area.
#define kAppearancePartPageRightArea 23

/// Appearance region title bar.
#define kAppearanceRegionTitleBar 0
/// Appearance region title text.
#define kAppearanceRegionTitleText 1
/// Appearance region close box.
#define kAppearanceRegionCloseBox 2
/// Appearance region zoom box.
#define kAppearanceRegionZoomBox 3
/// Appearance region drag.
#define kAppearanceRegionDrag 5
/// Appearance region grow.
#define kAppearanceRegionGrow 6
/// Appearance region collapse box.
#define kAppearanceRegionCollapseBox 7
/// Appearance region title proxy icon.
#define kAppearanceRegionTitleProxyIcon 8
/// Appearance region structure.
#define kAppearanceRegionStructure 32
/// Appearance region content.
#define kAppearanceRegionContent 33
/// Appearance region toolbar button.
#define kAppearanceRegionToolbarButton 41

/// Theme brush dialog background active.
#define kThemeBrushDialogBackgroundActive 1
/// Theme brush dialog background inactive.
#define kThemeBrushDialogBackgroundInactive 2
/// Theme brush alert background active.
#define kThemeBrushAlertBackgroundActive 3
/// Theme brush alert background inactive.
#define kThemeBrushAlertBackgroundInactive 4
/// Theme brush modeless dialog background active.
#define kThemeBrushModelessDialogBackgroundActive 5
/// Theme brush modeless dialog background inactive.
#define kThemeBrushModelessDialogBackgroundInactive 6
/// Theme brush utility window background active.
#define kThemeBrushUtilityWindowBackgroundActive 7
/// Theme brush utility window background inactive.
#define kThemeBrushUtilityWindowBackgroundInactive 8
/// Theme brush list view sort column background.
#define kThemeBrushListViewSortColumnBackground 9
/// Theme brush list view background.
#define kThemeBrushListViewBackground 10
/// Theme brush icon label background.
#define kThemeBrushIconLabelBackground 11
/// Theme brush list view separator.
#define kThemeBrushListViewSeparator 12
/// Theme brush chasing arrows.
#define kThemeBrushChasingArrows 13
/// Theme brush drag hilite.
#define kThemeBrushDragHilite 14
/// Theme brush document window background.
#define kThemeBrushDocumentWindowBackground 15
/// Theme brush finder window background.
#define kThemeBrushFinderWindowBackground 16
/// Theme brush scroll bar delimiter active.
#define kThemeBrushScrollBarDelimiterActive 17
/// Theme brush scroll bar delimiter inactive.
#define kThemeBrushScrollBarDelimiterInactive 18
/// Theme brush focus highlight.
#define kThemeBrushFocusHighlight 19
/// Theme brush popup arrow active.
#define kThemeBrushPopupArrowActive 20
/// Theme brush popup arrow pressed.
#define kThemeBrushPopupArrowPressed 21
/// Theme brush popup arrow inactive.
#define kThemeBrushPopupArrowInactive 22
/// Theme brush apple guide coachmark.
#define kThemeBrushAppleGuideCoachmark 23
/// Theme brush icon label background selected.
#define kThemeBrushIconLabelBackgroundSelected 24
/// Theme brush static area fill.
#define kThemeBrushStaticAreaFill 25
/// Theme brush active area fill.
#define kThemeBrushActiveAreaFill 26
/// Theme brush button frame active.
#define kThemeBrushButtonFrameActive 27
/// Theme brush button frame inactive.
#define kThemeBrushButtonFrameInactive 28
/// Theme brush button face active.
#define kThemeBrushButtonFaceActive 29
/// Theme brush button face inactive.
#define kThemeBrushButtonFaceInactive 30
/// Theme brush button face pressed.
#define kThemeBrushButtonFacePressed 31
/// Theme brush button active dark shadow.
#define kThemeBrushButtonActiveDarkShadow 32
/// Theme brush button active dark highlight.
#define kThemeBrushButtonActiveDarkHighlight 33
/// Theme brush button active light shadow.
#define kThemeBrushButtonActiveLightShadow 34
/// Theme brush button active light highlight.
#define kThemeBrushButtonActiveLightHighlight 35
/// Theme brush button inactive dark shadow.
#define kThemeBrushButtonInactiveDarkShadow 36
/// Theme brush button inactive dark highlight.
#define kThemeBrushButtonInactiveDarkHighlight 37
/// Theme brush button inactive light shadow.
#define kThemeBrushButtonInactiveLightShadow 38
/// Theme brush button inactive light highlight.
#define kThemeBrushButtonInactiveLightHighlight 39
/// Theme brush button pressed dark shadow.
#define kThemeBrushButtonPressedDarkShadow 40
/// Theme brush button pressed dark highlight.
#define kThemeBrushButtonPressedDarkHighlight 41
/// Theme brush button pressed light shadow.
#define kThemeBrushButtonPressedLightShadow 42
/// Theme brush button pressed light highlight.
#define kThemeBrushButtonPressedLightHighlight 43
/// Theme brush bevel active light.
#define kThemeBrushBevelActiveLight 44
/// Theme brush bevel active dark.
#define kThemeBrushBevelActiveDark 45
/// Theme brush bevel inactive light.
#define kThemeBrushBevelInactiveLight 46
/// Theme brush bevel inactive dark.
#define kThemeBrushBevelInactiveDark 47
/// Theme brush notification window background.
#define kThemeBrushNotificationWindowBackground 48
/// Theme brush movable modal background.
#define kThemeBrushMovableModalBackground 49
/// Theme brush sheet background opaque.
#define kThemeBrushSheetBackgroundOpaque 50
/// Theme brush drawer background.
#define kThemeBrushDrawerBackground 51
/// Theme brush toolbar background.
#define kThemeBrushToolbarBackground 52
/// Theme brush sheet background transparent.
#define kThemeBrushSheetBackgroundTransparent 53
/// Theme brush menu background.
#define kThemeBrushMenuBackground 54
/// Theme brush menu background selected.
#define kThemeBrushMenuBackgroundSelected 55
/// Theme brush list view odd row background.
#define kThemeBrushListViewOddRowBackground 56
/// Theme brush list view even row background.
#define kThemeBrushListViewEvenRowBackground 57
/// Theme brush list view column divider.
#define kThemeBrushListViewColumnDivider 58
/// Theme brush sheet background.
#define kThemeBrushSheetBackground 50
/// Theme brush black.
#define kThemeBrushBlack (-1)
/// Theme brush white.
#define kThemeBrushWhite (-2)
/// Theme brush primary highlight color.
#define kThemeBrushPrimaryHighlightColor (-3)
/// Theme brush secondary highlight color.
#define kThemeBrushSecondaryHighlightColor (-4)
/// Theme brush alternate primary highlight color.
#define kThemeBrushAlternatePrimaryHighlightColor (-5)

/// Theme text color dialog active.
#define kThemeTextColorDialogActive 1
/// Theme text color dialog inactive.
#define kThemeTextColorDialogInactive 2
/// Theme text color alert active.
#define kThemeTextColorAlertActive 3
/// Theme text color alert inactive.
#define kThemeTextColorAlertInactive 4
/// Theme text color modeless dialog active.
#define kThemeTextColorModelessDialogActive 5
/// Theme text color modeless dialog inactive.
#define kThemeTextColorModelessDialogInactive 6
/// Theme text color window header active.
#define kThemeTextColorWindowHeaderActive 7
/// Theme text color window header inactive.
#define kThemeTextColorWindowHeaderInactive 8
/// Theme text color placard active.
#define kThemeTextColorPlacardActive 9
/// Theme text color placard inactive.
#define kThemeTextColorPlacardInactive 10
/// Theme text color placard pressed.
#define kThemeTextColorPlacardPressed 11
/// Theme text color push button active.
#define kThemeTextColorPushButtonActive 12
/// Theme text color push button inactive.
#define kThemeTextColorPushButtonInactive 13
/// Theme text color push button pressed.
#define kThemeTextColorPushButtonPressed 14
/// Theme text color bevel button active.
#define kThemeTextColorBevelButtonActive 15
/// Theme text color bevel button inactive.
#define kThemeTextColorBevelButtonInactive 16
/// Theme text color bevel button pressed.
#define kThemeTextColorBevelButtonPressed 17
/// Theme text color popup button active.
#define kThemeTextColorPopupButtonActive 18
/// Theme text color popup button inactive.
#define kThemeTextColorPopupButtonInactive 19
/// Theme text color popup button pressed.
#define kThemeTextColorPopupButtonPressed 20
/// Theme text color icon label.
#define kThemeTextColorIconLabel 21
/// Theme text color list view.
#define kThemeTextColorListView 22

/// Theme text color document window title active.
#define kThemeTextColorDocumentWindowTitleActive 23
/// Theme text color document window title inactive.
#define kThemeTextColorDocumentWindowTitleInactive 24
/// Theme text color movable modal window title active.
#define kThemeTextColorMovableModalWindowTitleActive 25
/// Theme text color movable modal window title inactive.
#define kThemeTextColorMovableModalWindowTitleInactive 26
/// Theme text color utility window title active.
#define kThemeTextColorUtilityWindowTitleActive 27
/// Theme text color utility window title inactive.
#define kThemeTextColorUtilityWindowTitleInactive 28
/// Theme text color popup window title active.
#define kThemeTextColorPopupWindowTitleActive 29
/// Theme text color popup window title inactive.
#define kThemeTextColorPopupWindowTitleInactive 30
/// Theme text color root menu active.
#define kThemeTextColorRootMenuActive 31
/// Theme text color root menu selected.
#define kThemeTextColorRootMenuSelected 32
/// Theme text color root menu disabled.
#define kThemeTextColorRootMenuDisabled 33
/// Theme text color menu item active.
#define kThemeTextColorMenuItemActive 34
/// Theme text color menu item selected.
#define kThemeTextColorMenuItemSelected 35
/// Theme text color menu item disabled.
#define kThemeTextColorMenuItemDisabled 36
/// Theme text color popup label active.
#define kThemeTextColorPopupLabelActive 37
/// Theme text color popup label inactive.
#define kThemeTextColorPopupLabelInactive 38

/// Theme text color tab front active.
#define kThemeTextColorTabFrontActive 39
/// Theme text color tab non front active.
#define kThemeTextColorTabNonFrontActive 40
/// Theme text color tab non front pressed.
#define kThemeTextColorTabNonFrontPressed 41
/// Theme text color tab front inactive.
#define kThemeTextColorTabFrontInactive 42
/// Theme text color tab non front inactive.
#define kThemeTextColorTabNonFrontInactive 43
/// Theme text color icon label selected.
#define kThemeTextColorIconLabelSelected 44
/// Theme text color bevel button sticky active.
#define kThemeTextColorBevelButtonStickyActive 45
/// Theme text color bevel button sticky inactive.
#define kThemeTextColorBevelButtonStickyInactive 46

/// Theme text color notification.
#define kThemeTextColorNotification 47
/// Theme text color system detail.
#define kThemeTextColorSystemDetail 48
/// Theme text color black.
#define kThemeTextColorBlack (-1)
/// Theme text color white.
#define kThemeTextColorWhite (-2)

/// Theme state inactive.
#define kThemeStateInactive 0
/// Theme state active.
#define kThemeStateActive 1
/// Theme state pressed.
#define kThemeStatePressed 2
/// Theme state rollover.
#define kThemeStateRollover 6
/// Theme state unavailable.
#define kThemeStateUnavailable 7
/// Theme state unavailable inactive.
#define kThemeStateUnavailableInactive 8

/// Theme state disabled.
#define kThemeStateDisabled 0
/// Theme state pressed up.
#define kThemeStatePressedUp 2
/// Theme state pressed down.
#define kThemeStatePressedDown 3

/// Theme arrow cursor.
#define kThemeArrowCursor 0
/// Theme copy arrow cursor.
#define kThemeCopyArrowCursor 1
/// Theme alias arrow cursor.
#define kThemeAliasArrowCursor 2
/// Theme contextual menu arrow cursor.
#define kThemeContextualMenuArrowCursor 3
/// Theme i beam cursor.
#define kThemeIBeamCursor 4
/// Theme cross cursor.
#define kThemeCrossCursor 5
/// Theme plus cursor.
#define kThemePlusCursor 6
/// Theme watch cursor.
#define kThemeWatchCursor 7
/// Theme closed hand cursor.
#define kThemeClosedHandCursor 8
/// Theme open hand cursor.
#define kThemeOpenHandCursor 9
/// Theme pointing hand cursor.
#define kThemePointingHandCursor 10
/// Theme counting up hand cursor.
#define kThemeCountingUpHandCursor 11
/// Theme counting down hand cursor.
#define kThemeCountingDownHandCursor 12
/// Theme counting up and down hand cursor.
#define kThemeCountingUpAndDownHandCursor 13
/// Theme spinning cursor.
#define kThemeSpinningCursor 14
/// Theme resize left cursor.
#define kThemeResizeLeftCursor 15
/// Theme resize right cursor.
#define kThemeResizeRightCursor 16
/// Theme resize left right cursor.
#define kThemeResizeLeftRightCursor 17
/// Theme not allowed cursor.
#define kThemeNotAllowedCursor 18
/// Theme resize up cursor.
#define kThemeResizeUpCursor 19
/// Theme resize down cursor.
#define kThemeResizeDownCursor 20
/// Theme resize up down cursor.
#define kThemeResizeUpDownCursor 21
/// Theme poof cursor.
#define kThemePoofCursor 22

/// Theme menu bar normal.
#define kThemeMenuBarNormal 0
/// Theme menu bar selected.
#define kThemeMenuBarSelected 1

/// Theme menu square menu bar.
#define kThemeMenuSquareMenuBar 0x01
/// Theme menu active.
#define kThemeMenuActive 0
/// Theme menu selected.
#define kThemeMenuSelected 1
/// Theme menu disabled.
#define kThemeMenuDisabled 3

/// Theme menu type pull down.
#define kThemeMenuTypePullDown 0
/// Theme menu type pop up.
#define kThemeMenuTypePopUp 1
/// Theme menu type hierarchical.
#define kThemeMenuTypeHierarchical 2
/// Theme menu type inactive.
#define kThemeMenuTypeInactive 0x0100

/// Theme menu item plain.
#define kThemeMenuItemPlain 0
/// Theme menu item hierarchical.
#define kThemeMenuItemHierarchical 1
/// Theme menu item scroll up arrow.
#define kThemeMenuItemScrollUpArrow 2
/// Theme menu item scroll down arrow.
#define kThemeMenuItemScrollDownArrow 3
/// Theme menu item at top.
#define kThemeMenuItemAtTop 0x0100
/// Theme menu item at bottom.
#define kThemeMenuItemAtBottom 0x0200
/// Theme menu item hier background.
#define kThemeMenuItemHierBackground 0x0400
/// Theme menu item pop up background.
#define kThemeMenuItemPopUpBackground 0x0800
/// Theme menu item has icon.
#define kThemeMenuItemHasIcon 0x8000
/// Theme menu item no background.
#define kThemeMenuItemNoBackground 0x4000
/// Theme menu item align right.
#define kThemeMenuItemAlignRight 0x2000

/// Theme background tab pane.
#define kThemeBackgroundTabPane 1
/// Theme background placard.
#define kThemeBackgroundPlacard 2
/// Theme background window header.
#define kThemeBackgroundWindowHeader 3
/// Theme background list view window header.
#define kThemeBackgroundListViewWindowHeader 4
/// Theme background secondary group box.
#define kThemeBackgroundSecondaryGroupBox 5
/// Theme background metal.
#define kThemeBackgroundMetal 6

/// Theme name tag.
#define kThemeNameTag 'name'
/// Theme variant name tag.
#define kThemeVariantNameTag 'varn'
/// Theme variant base tint tag.
#define kThemeVariantBaseTintTag 'tint'
/// Theme highlight color tag.
#define kThemeHighlightColorTag 'hcol'
/// Theme scroll bar arrow style tag.
#define kThemeScrollBarArrowStyleTag 'sbar'
/// Theme scroll bar thumb style tag.
#define kThemeScrollBarThumbStyleTag 'sbth'
/// Theme sounds enabled tag.
#define kThemeSoundsEnabledTag 'snds'
/// Theme dbl click collapse tag.
#define kThemeDblClickCollapseTag 'coll'

/// Theme appearance file name tag.
#define kThemeAppearanceFileNameTag 'thme'
/// Theme system font tag.
#define kThemeSystemFontTag 'lgsf'
/// Theme small system font tag.
#define kThemeSmallSystemFontTag 'smsf'
/// Theme views font tag.
#define kThemeViewsFontTag 'vfnt'
/// Theme views font size tag.
#define kThemeViewsFontSizeTag 'vfsz'
/// Theme desktop pattern name tag.
#define kThemeDesktopPatternNameTag 'patn'
/// Theme desktop pattern tag.
#define kThemeDesktopPatternTag 'patt'
/// Theme desktop picture name tag.
#define kThemeDesktopPictureNameTag 'dpnm'
/// Theme desktop picture alias tag.
#define kThemeDesktopPictureAliasTag 'dpal'
/// Theme desktop picture alignment tag.
#define kThemeDesktopPictureAlignmentTag 'dpan'
/// Theme highlight color name tag.
#define kThemeHighlightColorNameTag 'hcnm'
/// Theme example picture ID tag.
#define kThemeExamplePictureIDTag 'epic'
/// Theme sound track name tag.
#define kThemeSoundTrackNameTag 'sndt'
/// Theme sound mask tag.
#define kThemeSoundMaskTag 'smsk'
/// Theme user defined tag.
#define kThemeUserDefinedTag 'user'
/// Theme smooth font enabled tag.
#define kThemeSmoothFontEnabledTag 'smoo'
/// Theme smooth font min size tag.
#define kThemeSmoothFontMinSizeTag 'smos'

/// Tiled on screen.
#define kTiledOnScreen 1
/// Center on screen.
#define kCenterOnScreen 2
/// Fit to screen.
#define kFitToScreen 3
/// Fill screen.
#define kFillScreen 4
/// Use best guess.
#define kUseBestGuess 5

/// Theme check box classic x.
#define kThemeCheckBoxClassicX 0
/// Theme check box check mark.
#define kThemeCheckBoxCheckMark 1

/// Theme scroll bar arrows single.
#define kThemeScrollBarArrowsSingle 0
/// Theme scroll bar arrows lower right.
#define kThemeScrollBarArrowsLowerRight 1

/// Theme scroll bar thumb normal.
#define kThemeScrollBarThumbNormal 0
/// Theme scroll bar thumb proportional.
#define kThemeScrollBarThumbProportional 1

/// Theme system font.
#define kThemeSystemFont 0
/// Theme small system font.
#define kThemeSmallSystemFont 1
/// Theme small emphasized system font.
#define kThemeSmallEmphasizedSystemFont 2
/// Theme views font.
#define kThemeViewsFont 3
/// Theme emphasized system font.
#define kThemeEmphasizedSystemFont 4
/// Theme application font.
#define kThemeApplicationFont 5
/// Theme label font.
#define kThemeLabelFont 6
/// Theme system font detail.
#define kThemeSystemFontDetail 7
/// Theme system font detail emphasized.
#define kThemeSystemFontDetailEmphasized 8
/// Theme menu title font.
#define kThemeMenuTitleFont 100
/// Theme menu item font.
#define kThemeMenuItemFont 101
/// Theme menu item mark font.
#define kThemeMenuItemMarkFont 102
/// Theme menu item cmd key font.
#define kThemeMenuItemCmdKeyFont 103
/// Theme window title font.
#define kThemeWindowTitleFont 104
/// Theme push button font.
#define kThemePushButtonFont 105
/// Theme utility window title font.
#define kThemeUtilityWindowTitleFont 106
/// Theme alert header font.
#define kThemeAlertHeaderFont 107
/// Theme toolbar font.
#define kThemeToolbarFont 108
/// Theme mini system font.
#define kThemeMiniSystemFont 109
/// Theme current port font.
#define kThemeCurrentPortFont 200
/// Theme specified font.
#define kThemeSpecifiedFont 201

/// Public theme font count.
#define kPublicThemeFontCount 21
/// Theme tab non front.
#define kThemeTabNonFront 0
/// Theme tab non front pressed.
#define kThemeTabNonFrontPressed 1
/// Theme tab non front inactive.
#define kThemeTabNonFrontInactive 2
/// Theme tab front.
#define kThemeTabFront 3
/// Theme tab front inactive.
#define kThemeTabFrontInactive 4
/// Theme tab non front unavailable.
#define kThemeTabNonFrontUnavailable 5
/// Theme tab front unavailable.
#define kThemeTabFrontUnavailable 6

/// Theme tab north.
#define kThemeTabNorth 0
/// Theme tab south.
#define kThemeTabSouth 1
/// Theme tab east.
#define kThemeTabEast 2
/// Theme tab west.
#define kThemeTabWest 3

/// Theme small tab height.
#define kThemeSmallTabHeight 16
/// Theme large tab height.
#define kThemeLargeTabHeight 21
/// Theme tab pane overlap.
#define kThemeTabPaneOverlap 3
/// Theme small tab height max.
#define kThemeSmallTabHeightMax 19
/// Theme large tab height max.
#define kThemeLargeTabHeightMax 24

/// Theme scroll bar medium.
#define kThemeScrollBarMedium 0
/// Theme scroll bar small.
#define kThemeScrollBarSmall 1
/// Theme slider medium.
#define kThemeSliderMedium 2
/// Theme progress bar medium.
#define kThemeProgressBarMedium 3
/// Theme indeterminate bar medium.
#define kThemeIndeterminateBarMedium 4
/// Theme relevance bar.
#define kThemeRelevanceBar 5
/// Theme slider small.
#define kThemeSliderSmall 6
/// Theme progress bar large.
#define kThemeProgressBarLarge 7
/// Theme indeterminate bar large.
#define kThemeIndeterminateBarLarge 8

/// Theme scroll bar mini.
#define kThemeScrollBarMini 9
/// Theme slider mini.
#define kThemeSliderMini 10
/// Theme progress bar mini.
#define kThemeProgressBarMini 11
/// Theme indeterminate bar mini.
#define kThemeIndeterminateBarMini 12

/// Theme medium scroll bar.
#define kThemeMediumScrollBar 0
/// Theme small scroll bar.
#define kThemeSmallScrollBar 1
/// Theme medium slider.
#define kThemeMediumSlider 2
/// Theme medium progress bar.
#define kThemeMediumProgressBar 3
/// Theme medium indeterminate bar.
#define kThemeMediumIndeterminateBar 4
/// Theme small slider.
#define kThemeSmallSlider 6
/// Theme large progress bar.
#define kThemeLargeProgressBar 7
/// Theme large indeterminate bar.
#define kThemeLargeIndeterminateBar 8
/// Theme mini scroll bar.
#define kThemeMiniScrollBar 9
/// Theme mini slider.
#define kThemeMiniSlider 10
/// Theme mini progress bar.
#define kThemeMiniProgressBar 11
/// Theme mini indeterminate bar.
#define kThemeMiniIndeterminateBar 12

/// Theme track active.
#define kThemeTrackActive 0
/// Theme track disabled.
#define kThemeTrackDisabled 1
/// Theme track nothing to scroll.
#define kThemeTrackNothingToScroll 2
/// Theme track inactive.
#define kThemeTrackInactive 3

/// Theme left outside arrow pressed.
#define kThemeLeftOutsideArrowPressed 0x01
/// Theme left inside arrow pressed.
#define kThemeLeftInsideArrowPressed 0x02
/// Theme left track pressed.
#define kThemeLeftTrackPressed 0x04
/// Theme thumb pressed.
#define kThemeThumbPressed 0x08
/// Theme right track pressed.
#define kThemeRightTrackPressed 0x10
/// Theme right inside arrow pressed.
#define kThemeRightInsideArrowPressed 0x20
/// Theme right outside arrow pressed.
#define kThemeRightOutsideArrowPressed 0x40
/// Theme top outside arrow pressed.
#define kThemeTopOutsideArrowPressed 0x01
/// Theme top inside arrow pressed.
#define kThemeTopInsideArrowPressed 0x02
/// Theme top track pressed.
#define kThemeTopTrackPressed 0x04
/// Theme bottom track pressed.
#define kThemeBottomTrackPressed 0x10
/// Theme bottom inside arrow pressed.
#define kThemeBottomInsideArrowPressed 0x20
/// Theme bottom outside arrow pressed.
#define kThemeBottomOutsideArrowPressed 0x40

/// Theme thumb plain.
#define kThemeThumbPlain 0
/// Theme thumb upward.
#define kThemeThumbUpward 1
/// Theme thumb downward.
#define kThemeThumbDownward 2

/// Theme track horizontal.
#define kThemeTrackHorizontal 0x01
/// Theme track right to left.
#define kThemeTrackRightToLeft 0x02
/// Theme track show thumb.
#define kThemeTrackShowThumb 0x04
/// Theme track thumb rgn is not ghost.
#define kThemeTrackThumbRgnIsNotGhost 0x08
/// Theme track no scroll bar arrows.
#define kThemeTrackNoScrollBarArrows 0x10
/// Theme track has focus.
#define kThemeTrackHasFocus 0x20
/// Theme track hide track.
#define kThemeTrackHideTrack 0x40

/// Theme window has grow.
#define kThemeWindowHasGrow 0x01
/// Theme window has horizontal zoom.
#define kThemeWindowHasHorizontalZoom 0x08
/// Theme window has vertical zoom.
#define kThemeWindowHasVerticalZoom 0x10
/// Theme window has full zoom.
#define kThemeWindowHasFullZoom 0x18
/// Theme window has close box.
#define kThemeWindowHasCloseBox 0x20
/// Theme window has collapse box.
#define kThemeWindowHasCollapseBox 0x40
/// Theme window has title text.
#define kThemeWindowHasTitleText 0x80
/// Theme window is collapsed.
#define kThemeWindowIsCollapsed 0x0100
/// Theme window has dirty.
#define kThemeWindowHasDirty 0x0200
/// Theme window has toolbar button.
#define kThemeWindowHasToolbarButton 0x0800

/// Theme document window.
#define kThemeDocumentWindow 0
/// Theme dialog window.
#define kThemeDialogWindow 1
/// Theme movable dialog window.
#define kThemeMovableDialogWindow 2
/// Theme alert window.
#define kThemeAlertWindow 3
/// Theme movable alert window.
#define kThemeMovableAlertWindow 4
/// Theme plain dialog window.
#define kThemePlainDialogWindow 5
/// Theme shadow dialog window.
#define kThemeShadowDialogWindow 6
/// Theme popup window.
#define kThemePopupWindow 7
/// Theme utility window.
#define kThemeUtilityWindow 8
/// Theme utility side window.
#define kThemeUtilitySideWindow 9
/// Theme sheet window.
#define kThemeSheetWindow 10
/// Theme drawer window.
#define kThemeDrawerWindow 11

/// Theme widget close box.
#define kThemeWidgetCloseBox 0
/// Theme widget zoom box.
#define kThemeWidgetZoomBox 1
/// Theme widget collapse box.
#define kThemeWidgetCollapseBox 2
/// Theme widget dirty close box.
#define kThemeWidgetDirtyCloseBox 6
/// Theme widget toolbar button.
#define kThemeWidgetToolbarButton 7

/// Theme arrow left.
#define kThemeArrowLeft 0
/// Theme arrow down.
#define kThemeArrowDown 1
/// Theme arrow right.
#define kThemeArrowRight 2
/// Theme arrow up.
#define kThemeArrowUp 3

/// Theme arrow 3 pt.
#define kThemeArrow3pt 0
/// Theme arrow 5 pt.
#define kThemeArrow5pt 1
/// Theme arrow 7 pt.
#define kThemeArrow7pt 2
/// Theme arrow 9 pt.
#define kThemeArrow9pt 3

/// Theme grow left.
#define kThemeGrowLeft 0x01
/// Theme grow right.
#define kThemeGrowRight 0x02
/// Theme grow up.
#define kThemeGrowUp 0x04
/// Theme grow down.
#define kThemeGrowDown 0x08

/// Theme push button.
#define kThemePushButton 0
/// Theme check box.
#define kThemeCheckBox 1
/// Theme radio button.
#define kThemeRadioButton 2
/// Theme bevel button.
#define kThemeBevelButton 3
/// Theme arrow button.
#define kThemeArrowButton 4
/// Theme popup button.
#define kThemePopupButton 5
/// Theme disclosure triangle.
#define kThemeDisclosureTriangle 6
/// Theme inc dec button.
#define kThemeIncDecButton 7
/// Theme bevel button small.
#define kThemeBevelButtonSmall 8
/// Theme bevel button medium.
#define kThemeBevelButtonMedium 3
/// Theme bevel button large.
#define kThemeBevelButtonLarge 9
/// Theme list header button.
#define kThemeListHeaderButton 10
/// Theme round button.
#define kThemeRoundButton 11
/// Theme round button large.
#define kThemeRoundButtonLarge 12
/// Theme check box small.
#define kThemeCheckBoxSmall 13
/// Theme radio button small.
#define kThemeRadioButtonSmall 14
/// Theme rounded bevel button.
#define kThemeRoundedBevelButton 15
/// Theme combo box.
#define kThemeComboBox 16
/// Theme combo box small.
#define kThemeComboBoxSmall 17

/// Theme combo box mini.
#define kThemeComboBoxMini 18
/// Theme check box mini.
#define kThemeCheckBoxMini 19
/// Theme radio button mini.
#define kThemeRadioButtonMini 20
/// Theme inc dec button small.
#define kThemeIncDecButtonSmall 21
/// Theme inc dec button mini.
#define kThemeIncDecButtonMini 22
/// Theme arrow button small.
#define kThemeArrowButtonSmall 23
/// Theme arrow button mini.
#define kThemeArrowButtonMini 24
/// Theme push button normal.
#define kThemePushButtonNormal 25
/// Theme push button small.
#define kThemePushButtonSmall 26
/// Theme push button mini.
#define kThemePushButtonMini 27
/// Theme popup button normal.
#define kThemePopupButtonNormal 28
/// Theme popup button small.
#define kThemePopupButtonSmall 29
/// Theme popup button mini.
#define kThemePopupButtonMini 30

/// Theme bevel button inset.
#define kThemeBevelButtonInset 31
/// Theme push button textured.
#define kThemePushButtonTextured 32
/// Theme push button textured small.
#define kThemePushButtonTexturedSmall 33
/// Theme round button help.
#define kThemeRoundButtonHelp 34
/// Theme push button inset.
#define kThemePushButtonInset 32
/// Theme push button inset small.
#define kThemePushButtonInsetSmall 33

/// Theme normal check box.
#define kThemeNormalCheckBox 1
/// Theme normal radio button.
#define kThemeNormalRadioButton 2
/// Theme large bevel button.
#define kThemeLargeBevelButton 9
/// Theme medium bevel button.
#define kThemeMediumBevelButton 3
/// Theme mini check box.
#define kThemeMiniCheckBox 19
/// Theme mini radio button.
#define kThemeMiniRadioButton 20
/// Theme small bevel button.
#define kThemeSmallBevelButton 8
/// Theme small check box.
#define kThemeSmallCheckBox 13
/// Theme small radio button.
#define kThemeSmallRadioButton 14
/// Theme large round button.
#define kThemeLargeRoundButton 12
/// Theme disclosure button.
#define kThemeDisclosureButton 6

/// Theme button off.
#define kThemeButtonOff 0
/// Theme button on.
#define kThemeButtonOn 1
/// Theme button mixed.
#define kThemeButtonMixed 2
/// Theme disclosure right.
#define kThemeDisclosureRight 0
/// Theme disclosure down.
#define kThemeDisclosureDown 1
/// Theme disclosure left.
#define kThemeDisclosureLeft 2

/// Theme adornment none.
#define kThemeAdornmentNone 0
/// Theme adornment default.
#define kThemeAdornmentDefault 0x01
/// Theme adornment focus.
#define kThemeAdornmentFocus 0x04
/// Theme adornment right to left.
#define kThemeAdornmentRightToLeft 0x10
/// Theme adornment draw indicator only.
#define kThemeAdornmentDrawIndicatorOnly 0x20
/// Theme adornment header button left neighbor selected.
#define kThemeAdornmentHeaderButtonLeftNeighborSelected 0x40
/// Theme adornment header button right neighbor selected.
#define kThemeAdornmentHeaderButtonRightNeighborSelected 0x80
/// Theme adornment header button sort up.
#define kThemeAdornmentHeaderButtonSortUp 0x0100
/// Theme adornment header menu button.
#define kThemeAdornmentHeaderMenuButton 0x0200
/// Theme adornment header button no shadow.
#define kThemeAdornmentHeaderButtonNoShadow 0x0400
/// Theme adornment header button shadow only.
#define kThemeAdornmentHeaderButtonShadowOnly 0x0800
/// Theme adornment header button no sort arrow.
#define kThemeAdornmentHeaderButtonNoSortArrow 0x1000
/// Theme adornment arrow left arrow.
#define kThemeAdornmentArrowLeftArrow 0x40
/// Theme adornment arrow down arrow.
#define kThemeAdornmentArrowDownArrow 0x80
/// Theme adornment arrow double arrow.
#define kThemeAdornmentArrowDoubleArrow 0x0100
/// Theme adornment arrow up arrow.
#define kThemeAdornmentArrowUpArrow 0x0200
/// Theme adornment arrow right arrow.
#define kThemeAdornmentArrowRightArrow 0x0400

/// Theme adornment no shadow.
#define kThemeAdornmentNoShadow 0x0400
/// Theme adornment shadow only.
#define kThemeAdornmentShadowOnly 0x0800

/// Theme no sounds.
#define kThemeNoSounds 0
/// Theme window sounds mask.
#define kThemeWindowSoundsMask 0x01
/// Theme menu sounds mask.
#define kThemeMenuSoundsMask 0x02
/// Theme control sounds mask.
#define kThemeControlSoundsMask 0x04
/// Theme finder sounds mask.
#define kThemeFinderSoundsMask 0x08

/// Theme drag sound none.
#define kThemeDragSoundNone 0
/// Theme drag sound move window.
#define kThemeDragSoundMoveWindow 'wmov'
/// Theme drag sound grow window.
#define kThemeDragSoundGrowWindow 'wgro'
/// Theme drag sound move util window.
#define kThemeDragSoundMoveUtilWindow 'umov'
/// Theme drag sound grow util window.
#define kThemeDragSoundGrowUtilWindow 'ugro'
/// Theme drag sound move dialog.
#define kThemeDragSoundMoveDialog 'dmov'
/// Theme drag sound move alert.
#define kThemeDragSoundMoveAlert 'amov'
/// Theme drag sound move icon.
#define kThemeDragSoundMoveIcon 'imov'
/// Theme drag sound slider thumb.
#define kThemeDragSoundSliderThumb 'slth'
/// Theme drag sound slider ghost.
#define kThemeDragSoundSliderGhost 'slgh'
/// Theme drag sound scroll bar thumb.
#define kThemeDragSoundScrollBarThumb 'sbth'
/// Theme drag sound scroll bar ghost.
#define kThemeDragSoundScrollBarGhost 'sbgh'
/// Theme drag sound scroll bar arrow decreasing.
#define kThemeDragSoundScrollBarArrowDecreasing 'sbad'
/// Theme drag sound scroll bar arrow increasing.
#define kThemeDragSoundScrollBarArrowIncreasing 'sbai'
/// Theme drag sound dragging.
#define kThemeDragSoundDragging 'drag'

/// Theme sound none.
#define kThemeSoundNone 0
/// Theme sound menu open.
#define kThemeSoundMenuOpen 'mnuo'
/// Theme sound menu close.
#define kThemeSoundMenuClose 'mnuc'
/// Theme sound menu item hilite.
#define kThemeSoundMenuItemHilite 'mnui'
/// Theme sound menu item release.
#define kThemeSoundMenuItemRelease 'mnus'
/// Theme sound window close press.
#define kThemeSoundWindowClosePress 'wclp'
/// Theme sound window close enter.
#define kThemeSoundWindowCloseEnter 'wcle'
/// Theme sound window close exit.
#define kThemeSoundWindowCloseExit 'wclx'
/// Theme sound window close release.
#define kThemeSoundWindowCloseRelease 'wclr'
/// Theme sound window zoom press.
#define kThemeSoundWindowZoomPress 'wzmp'
/// Theme sound window zoom enter.
#define kThemeSoundWindowZoomEnter 'wzme'
/// Theme sound window zoom exit.
#define kThemeSoundWindowZoomExit 'wzmx'
/// Theme sound window zoom release.
#define kThemeSoundWindowZoomRelease 'wzmr'
/// Theme sound window collapse press.
#define kThemeSoundWindowCollapsePress 'wcop'
/// Theme sound window collapse enter.
#define kThemeSoundWindowCollapseEnter 'wcoe'
/// Theme sound window collapse exit.
#define kThemeSoundWindowCollapseExit 'wcox'
/// Theme sound window collapse release.
#define kThemeSoundWindowCollapseRelease 'wcor'
/// Theme sound window drag boundary.
#define kThemeSoundWindowDragBoundary 'wdbd'
/// Theme sound util win close press.
#define kThemeSoundUtilWinClosePress 'uclp'
/// Theme sound util win close enter.
#define kThemeSoundUtilWinCloseEnter 'ucle'
/// Theme sound util win close exit.
#define kThemeSoundUtilWinCloseExit 'uclx'
/// Theme sound util win close release.
#define kThemeSoundUtilWinCloseRelease 'uclr'
/// Theme sound util win zoom press.
#define kThemeSoundUtilWinZoomPress 'uzmp'
/// Theme sound util win zoom enter.
#define kThemeSoundUtilWinZoomEnter 'uzme'
/// Theme sound util win zoom exit.
#define kThemeSoundUtilWinZoomExit 'uzmx'
/// Theme sound util win zoom release.
#define kThemeSoundUtilWinZoomRelease 'uzmr'
/// Theme sound util win collapse press.
#define kThemeSoundUtilWinCollapsePress 'ucop'
/// Theme sound util win collapse enter.
#define kThemeSoundUtilWinCollapseEnter 'ucoe'
/// Theme sound util win collapse exit.
#define kThemeSoundUtilWinCollapseExit 'ucox'
/// Theme sound util win collapse release.
#define kThemeSoundUtilWinCollapseRelease 'ucor'
/// Theme sound util win drag boundary.
#define kThemeSoundUtilWinDragBoundary 'udbd'
/// Theme sound window open.
#define kThemeSoundWindowOpen 'wopn'
/// Theme sound window close.
#define kThemeSoundWindowClose 'wcls'
/// Theme sound window zoom in.
#define kThemeSoundWindowZoomIn 'wzmi'
/// Theme sound window zoom out.
#define kThemeSoundWindowZoomOut 'wzmo'
/// Theme sound window collapse up.
#define kThemeSoundWindowCollapseUp 'wcol'
/// Theme sound window collapse down.
#define kThemeSoundWindowCollapseDown 'wexp'
/// Theme sound window activate.
#define kThemeSoundWindowActivate 'wact'
/// Theme sound util window open.
#define kThemeSoundUtilWindowOpen 'uopn'
/// Theme sound util window close.
#define kThemeSoundUtilWindowClose 'ucls'
/// Theme sound util window zoom in.
#define kThemeSoundUtilWindowZoomIn 'uzmi'
/// Theme sound util window zoom out.
#define kThemeSoundUtilWindowZoomOut 'uzmo'
/// Theme sound util window collapse up.
#define kThemeSoundUtilWindowCollapseUp 'ucol'
/// Theme sound util window collapse down.
#define kThemeSoundUtilWindowCollapseDown 'uexp'
/// Theme sound util window activate.
#define kThemeSoundUtilWindowActivate 'uact'
/// Theme sound dialog open.
#define kThemeSoundDialogOpen 'dopn'
/// Theme sound dialog close.
#define kThemeSoundDialogClose 'dlgc'
/// Theme sound alert open.
#define kThemeSoundAlertOpen 'aopn'
/// Theme sound alert close.
#define kThemeSoundAlertClose 'altc'
/// Theme sound popup window open.
#define kThemeSoundPopupWindowOpen 'pwop'
/// Theme sound popup window close.
#define kThemeSoundPopupWindowClose 'pwcl'
/// Theme sound button press.
#define kThemeSoundButtonPress 'btnp'
/// Theme sound button enter.
#define kThemeSoundButtonEnter 'btne'
/// Theme sound button exit.
#define kThemeSoundButtonExit 'btnx'
/// Theme sound button release.
#define kThemeSoundButtonRelease 'btnr'
/// Theme sound default button press.
#define kThemeSoundDefaultButtonPress 'dbtp'
/// Theme sound default button enter.
#define kThemeSoundDefaultButtonEnter 'dbte'
/// Theme sound default button exit.
#define kThemeSoundDefaultButtonExit 'dbtx'
/// Theme sound default button release.
#define kThemeSoundDefaultButtonRelease 'dbtr'
/// Theme sound cancel button press.
#define kThemeSoundCancelButtonPress 'cbtp'
/// Theme sound cancel button enter.
#define kThemeSoundCancelButtonEnter 'cbte'
/// Theme sound cancel button exit.
#define kThemeSoundCancelButtonExit 'cbtx'
/// Theme sound cancel button release.
#define kThemeSoundCancelButtonRelease 'cbtr'
/// Theme sound checkbox press.
#define kThemeSoundCheckboxPress 'chkp'
/// Theme sound checkbox enter.
#define kThemeSoundCheckboxEnter 'chke'
/// Theme sound checkbox exit.
#define kThemeSoundCheckboxExit 'chkx'
/// Theme sound checkbox release.
#define kThemeSoundCheckboxRelease 'chkr'
/// Theme sound radio press.
#define kThemeSoundRadioPress 'radp'
/// Theme sound radio enter.
#define kThemeSoundRadioEnter 'rade'
/// Theme sound radio exit.
#define kThemeSoundRadioExit 'radx'
/// Theme sound radio release.
#define kThemeSoundRadioRelease 'radr'
/// Theme sound scroll arrow press.
#define kThemeSoundScrollArrowPress 'sbap'
/// Theme sound scroll arrow enter.
#define kThemeSoundScrollArrowEnter 'sbae'
/// Theme sound scroll arrow exit.
#define kThemeSoundScrollArrowExit 'sbax'
/// Theme sound scroll arrow release.
#define kThemeSoundScrollArrowRelease 'sbar'
/// Theme sound scroll end of track.
#define kThemeSoundScrollEndOfTrack 'sbte'
/// Theme sound scroll track press.
#define kThemeSoundScrollTrackPress 'sbtp'
/// Theme sound slider end of track.
#define kThemeSoundSliderEndOfTrack 'slte'
/// Theme sound slider track press.
#define kThemeSoundSliderTrackPress 'sltp'
/// Theme sound balloon open.
#define kThemeSoundBalloonOpen 'blno'
/// Theme sound balloon close.
#define kThemeSoundBalloonClose 'blnc'
/// Theme sound bevel press.
#define kThemeSoundBevelPress 'bevp'
/// Theme sound bevel enter.
#define kThemeSoundBevelEnter 'beve'
/// Theme sound bevel exit.
#define kThemeSoundBevelExit 'bevx'
/// Theme sound bevel release.
#define kThemeSoundBevelRelease 'bevr'
/// Theme sound little arrow up press.
#define kThemeSoundLittleArrowUpPress 'laup'
/// Theme sound little arrow dn press.
#define kThemeSoundLittleArrowDnPress 'ladp'
/// Theme sound little arrow enter.
#define kThemeSoundLittleArrowEnter 'lare'
/// Theme sound little arrow exit.
#define kThemeSoundLittleArrowExit 'larx'
/// Theme sound little arrow up release.
#define kThemeSoundLittleArrowUpRelease 'laur'
/// Theme sound little arrow dn release.
#define kThemeSoundLittleArrowDnRelease 'ladr'
/// Theme sound popup press.
#define kThemeSoundPopupPress 'popp'
/// Theme sound popup enter.
#define kThemeSoundPopupEnter 'pope'
/// Theme sound popup exit.
#define kThemeSoundPopupExit 'popx'
/// Theme sound popup release.
#define kThemeSoundPopupRelease 'popr'
/// Theme sound disclosure press.
#define kThemeSoundDisclosurePress 'dscp'
/// Theme sound disclosure enter.
#define kThemeSoundDisclosureEnter 'dsce'
/// Theme sound disclosure exit.
#define kThemeSoundDisclosureExit 'dscx'
/// Theme sound disclosure release.
#define kThemeSoundDisclosureRelease 'dscr'
/// Theme sound tab pressed.
#define kThemeSoundTabPressed 'tabp'
/// Theme sound tab enter.
#define kThemeSoundTabEnter 'tabe'
/// Theme sound tab exit.
#define kThemeSoundTabExit 'tabx'
/// Theme sound tab release.
#define kThemeSoundTabRelease 'tabr'
/// Theme sound drag target hilite.
#define kThemeSoundDragTargetHilite 'dthi'
/// Theme sound drag target unhilite.
#define kThemeSoundDragTargetUnhilite 'dtuh'
/// Theme sound drag target drop.
#define kThemeSoundDragTargetDrop 'dtdr'
/// Theme sound empty trash.
#define kThemeSoundEmptyTrash 'ftrs'
/// Theme sound select item.
#define kThemeSoundSelectItem 'fsel'
/// Theme sound new item.
#define kThemeSoundNewItem 'fnew'
/// Theme sound receive drop.
#define kThemeSoundReceiveDrop 'fdrp'
/// Theme sound copy done.
#define kThemeSoundCopyDone 'fcpd'
/// Theme sound resolve alias.
#define kThemeSoundResolveAlias 'fral'
/// Theme sound launch app.
#define kThemeSoundLaunchApp 'flap'
/// Theme sound disk insert.
#define kThemeSoundDiskInsert 'dski'
/// Theme sound disk eject.
#define kThemeSoundDiskEject 'dske'
/// Theme sound finder drag on icon.
#define kThemeSoundFinderDragOnIcon 'fdon'
/// Theme sound finder drag off icon.
#define kThemeSoundFinderDragOffIcon 'fdof'

/// Theme popup tab normal position.
#define kThemePopupTabNormalPosition 0
/// Theme popup tab center on window.
#define kThemePopupTabCenterOnWindow 1
/// Theme popup tab center on offset.
#define kThemePopupTabCenterOnOffset 2

/// Appearance bad brush index err.
#define appearanceBadBrushIndexErr (-30560)
/// Appearance process registered err.
#define appearanceProcessRegisteredErr (-30561)
/// Appearance process not registered err.
#define appearanceProcessNotRegisteredErr (-30562)
/// Appearance bad text color index err.
#define appearanceBadTextColorIndexErr (-30563)
/// Appearance theme has no accents.
#define appearanceThemeHasNoAccents (-30564)
/// Appearance bad cursor index err.
#define appearanceBadCursorIndexErr (-30565)

/// Theme active dialog background brush.
#define kThemeActiveDialogBackgroundBrush 1
/// Theme inactive dialog background brush.
#define kThemeInactiveDialogBackgroundBrush 2
/// Theme active alert background brush.
#define kThemeActiveAlertBackgroundBrush 3
/// Theme inactive alert background brush.
#define kThemeInactiveAlertBackgroundBrush 4
/// Theme active modeless dialog background brush.
#define kThemeActiveModelessDialogBackgroundBrush 5
/// Theme inactive modeless dialog background brush.
#define kThemeInactiveModelessDialogBackgroundBrush 6
/// Theme active utility window background brush.
#define kThemeActiveUtilityWindowBackgroundBrush 7
/// Theme inactive utility window background brush.
#define kThemeInactiveUtilityWindowBackgroundBrush 8
/// Theme list view sort column background brush.
#define kThemeListViewSortColumnBackgroundBrush 9
/// Theme list view background brush.
#define kThemeListViewBackgroundBrush 10
/// Theme icon label background brush.
#define kThemeIconLabelBackgroundBrush 11
/// Theme list view separator brush.
#define kThemeListViewSeparatorBrush 12
/// Theme chasing arrows brush.
#define kThemeChasingArrowsBrush 13
/// Theme drag hilite brush.
#define kThemeDragHiliteBrush 14
/// Theme document window background brush.
#define kThemeDocumentWindowBackgroundBrush 15
/// Theme finder window background brush.
#define kThemeFinderWindowBackgroundBrush 16

/// Theme active scroll bar delimiter brush.
#define kThemeActiveScrollBarDelimiterBrush 17
/// Theme inactive scroll bar delimiter brush.
#define kThemeInactiveScrollBarDelimiterBrush 18
/// Theme focus highlight brush.
#define kThemeFocusHighlightBrush 19
/// Theme active popup arrow brush.
#define kThemeActivePopupArrowBrush 20
/// Theme pressed popup arrow brush.
#define kThemePressedPopupArrowBrush 21
/// Theme inactive popup arrow brush.
#define kThemeInactivePopupArrowBrush 22
/// Theme apple guide coachmark brush.
#define kThemeAppleGuideCoachmarkBrush 23

/// Theme active dialog text color.
#define kThemeActiveDialogTextColor 1
/// Theme inactive dialog text color.
#define kThemeInactiveDialogTextColor 2
/// Theme active alert text color.
#define kThemeActiveAlertTextColor 3
/// Theme inactive alert text color.
#define kThemeInactiveAlertTextColor 4
/// Theme active modeless dialog text color.
#define kThemeActiveModelessDialogTextColor 5
/// Theme inactive modeless dialog text color.
#define kThemeInactiveModelessDialogTextColor 6
/// Theme active window header text color.
#define kThemeActiveWindowHeaderTextColor 7
/// Theme inactive window header text color.
#define kThemeInactiveWindowHeaderTextColor 8
/// Theme active placard text color.
#define kThemeActivePlacardTextColor 9
/// Theme inactive placard text color.
#define kThemeInactivePlacardTextColor 10
/// Theme pressed placard text color.
#define kThemePressedPlacardTextColor 11
/// Theme active push button text color.
#define kThemeActivePushButtonTextColor 12
/// Theme inactive push button text color.
#define kThemeInactivePushButtonTextColor 13
/// Theme pressed push button text color.
#define kThemePressedPushButtonTextColor 14
/// Theme active bevel button text color.
#define kThemeActiveBevelButtonTextColor 15
/// Theme inactive bevel button text color.
#define kThemeInactiveBevelButtonTextColor 16
/// Theme pressed bevel button text color.
#define kThemePressedBevelButtonTextColor 17
/// Theme active popup button text color.
#define kThemeActivePopupButtonTextColor 18
/// Theme inactive popup button text color.
#define kThemeInactivePopupButtonTextColor 19
/// Theme pressed popup button text color.
#define kThemePressedPopupButtonTextColor 20
/// Theme icon label text color.
#define kThemeIconLabelTextColor 21
/// Theme list view text color.
#define kThemeListViewTextColor 22

/// Theme active document window title text color.
#define kThemeActiveDocumentWindowTitleTextColor 23
/// Theme inactive document window title text color.
#define kThemeInactiveDocumentWindowTitleTextColor 24
/// Theme active movable modal window title text color.
#define kThemeActiveMovableModalWindowTitleTextColor 25
/// Theme inactive movable modal window title text color.
#define kThemeInactiveMovableModalWindowTitleTextColor 26
/// Theme active utility window title text color.
#define kThemeActiveUtilityWindowTitleTextColor 27
/// Theme inactive utility window title text color.
#define kThemeInactiveUtilityWindowTitleTextColor 28
/// Theme active popup window title color.
#define kThemeActivePopupWindowTitleColor 29
/// Theme inactive popup window title color.
#define kThemeInactivePopupWindowTitleColor 30
/// Theme active root menu text color.
#define kThemeActiveRootMenuTextColor 31
/// Theme selected root menu text color.
#define kThemeSelectedRootMenuTextColor 32
/// Theme disabled root menu text color.
#define kThemeDisabledRootMenuTextColor 33
/// Theme active menu item text color.
#define kThemeActiveMenuItemTextColor 34
/// Theme selected menu item text color.
#define kThemeSelectedMenuItemTextColor 35
/// Theme disabled menu item text color.
#define kThemeDisabledMenuItemTextColor 36
/// Theme active popup label text color.
#define kThemeActivePopupLabelTextColor 37
/// Theme inactive popup label text color.
#define kThemeInactivePopupLabelTextColor 38

/// AE theme switch.
#define kAEThemeSwitch 'thme'
/// Theme no adornment.
#define kThemeNoAdornment 0
/// Theme default adornment.
#define kThemeDefaultAdornment 0x01
/// Theme focus adornment.
#define kThemeFocusAdornment 0x04
/// Theme right to left adornment.
#define kThemeRightToLeftAdornment 0x10
/// Theme draw indicator only.
#define kThemeDrawIndicatorOnly 0x20

/// Theme brush passive area fill.
#define kThemeBrushPassiveAreaFill 25
/// Theme scroll bar.
#define kThemeScrollBar 0
/// Theme slider.
#define kThemeSlider 2
/// Theme progress bar.
#define kThemeProgressBar 3
/// Theme indeterminate bar.
#define kThemeIndeterminateBar 4

#endif
