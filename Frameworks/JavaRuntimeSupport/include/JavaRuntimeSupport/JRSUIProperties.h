#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>
#import <JavaRuntimeSupport/JRSUIControl.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kJRSUI_Key_widget API_UNAVAILABLE(ios) = 1,
    kJRSUI_Key_state API_UNAVAILABLE(ios) = 2,
    kJRSUI_Key_size API_UNAVAILABLE(ios) = 3,
    kJRSUI_Key_direction API_UNAVAILABLE(ios) = 4,
    kJRSUI_Key_orientation API_UNAVAILABLE(ios) = 5,
    kJRSUI_Key_verticalAlignment API_UNAVAILABLE(ios) = 6,
    kJRSUI_Key_horizontalAlignment API_UNAVAILABLE(ios) = 7,
    kJRSUI_Key_position API_UNAVAILABLE(ios) = 8,
    kJRSUI_Key_pressedPart API_UNAVAILABLE(ios) = 9,
    kJRSUI_Key_variant API_UNAVAILABLE(ios) = 10,
    kJRSUI_Key_windowType API_UNAVAILABLE(ios) = 11,
    kJRSUI_Key_focused API_UNAVAILABLE(ios) = 12,
    kJRSUI_Key_indicatorOnly API_UNAVAILABLE(ios) = 13,
    kJRSUI_Key_noIndicator API_UNAVAILABLE(ios) = 14,
    kJRSUI_Key_nothingToScroll API_UNAVAILABLE(ios) = 15,
    kJRSUI_Key_arrowsOnly API_UNAVAILABLE(ios) = 16,
    kJRSUI_Key_frameOnly API_UNAVAILABLE(ios) = 17,
    kJRSUI_Key_segmentTrailingSeparator API_UNAVAILABLE(ios) = 18,
    kJRSUI_Key_segmentLeadingSeparator API_UNAVAILABLE(ios) = 29,
    kJRSUI_Key_maximumValue API_UNAVAILABLE(ios) = 19,
    kJRSUI_Key_value API_UNAVAILABLE(ios) = 20,
    kJRSUI_Key_animationStartTime API_UNAVAILABLE(ios) = 21,
    kJRSUI_Key_animationTime API_UNAVAILABLE(ios) = 22,
    kJRSUI_Key_animationFrame API_UNAVAILABLE(ios) = 23,
    kJRSUI_Key_thumbProportion API_UNAVAILABLE(ios) = 24,
    kJRSUI_Key_thumbStart API_UNAVAILABLE(ios) = 25,
    kJRSUI_Key_windowFrameDrawClipped API_UNAVAILABLE(ios) = 26,
    kJRSUI_Key_windowFrameDrawTitleSeparator API_UNAVAILABLE(ios) = 27,
    kJRSUI_Key_windowTitleBarHeight API_UNAVAILABLE(ios) = 28,
    kJRSUI_Key_presentationState API_UNAVAILABLE(ios) = 30,
    kJRSUI_Key_userInterfaceLayoutDirection API_UNAVAILABLE(ios) = 31
};
typedef CFIndex JRSUIKey API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CFTypeRef JRSUIGetKey(JRSUIKey value) __attribute__((cf_returns_not_retained));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetValueByKey(JRSUIControlRef control, CFTypeRef key, CFTypeRef value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_Widget_background API_UNAVAILABLE(ios) = 1,
    kJRSUI_Widget_buttonBevel API_UNAVAILABLE(ios) = 2,
    kJRSUI_Widget_buttonBevelInset API_UNAVAILABLE(ios) = 3,
    kJRSUI_Widget_buttonBevelRound API_UNAVAILABLE(ios) = 4,
    kJRSUI_Widget_buttonCheckBox API_UNAVAILABLE(ios) = 5,
    kJRSUI_Widget_buttonComboBox API_UNAVAILABLE(ios) = 6,
    kJRSUI_Widget_buttonComboBoxInset API_UNAVAILABLE(ios) = 7,
    kJRSUI_Widget_buttonDisclosure API_UNAVAILABLE(ios) = 8,
    kJRSUI_Widget_buttonListHeader API_UNAVAILABLE(ios) = 9,
    kJRSUI_Widget_buttonLittleArrows API_UNAVAILABLE(ios) = 10,
    kJRSUI_Widget_buttonPopDown API_UNAVAILABLE(ios) = 11,
    kJRSUI_Widget_buttonPopDownInset API_UNAVAILABLE(ios) = 12,
    kJRSUI_Widget_buttonPopDownSquare API_UNAVAILABLE(ios) = 13,
    kJRSUI_Widget_buttonPopUp API_UNAVAILABLE(ios) = 14,
    kJRSUI_Widget_buttonPopUpInset API_UNAVAILABLE(ios) = 15,
    kJRSUI_Widget_buttonPopUpSquare API_UNAVAILABLE(ios) = 16,
    kJRSUI_Widget_buttonPush API_UNAVAILABLE(ios) = 17,
    kJRSUI_Widget_buttonPushScope API_UNAVAILABLE(ios) = 18,
    kJRSUI_Widget_buttonPushScope2 API_UNAVAILABLE(ios) = 19,
    kJRSUI_Widget_buttonPushTextured API_UNAVAILABLE(ios) = 20,
    kJRSUI_Widget_buttonPushInset API_UNAVAILABLE(ios) = 21,
    kJRSUI_Widget_buttonPushInset2 API_UNAVAILABLE(ios) = 22,
    kJRSUI_Widget_buttonRadio API_UNAVAILABLE(ios) = 23,
    kJRSUI_Widget_buttonRound API_UNAVAILABLE(ios) = 24,
    kJRSUI_Widget_buttonRoundHelp API_UNAVAILABLE(ios) = 25,
    kJRSUI_Widget_buttonRoundInset API_UNAVAILABLE(ios) = 26,
    kJRSUI_Widget_buttonRoundInset2 API_UNAVAILABLE(ios) = 27,
    kJRSUI_Widget_buttonSearchFieldCancel API_UNAVAILABLE(ios) = 28,
    kJRSUI_Widget_buttonSearchFieldFind API_UNAVAILABLE(ios) = 29,
    kJRSUI_Widget_buttonSegmented API_UNAVAILABLE(ios) = 30,
    kJRSUI_Widget_buttonSegmentedInset API_UNAVAILABLE(ios) = 31,
    kJRSUI_Widget_buttonSegmentedInset2 API_UNAVAILABLE(ios) = 32,
    kJRSUI_Widget_buttonSegmentedSCurve API_UNAVAILABLE(ios) = 33,
    kJRSUI_Widget_buttonSegmentedTextured API_UNAVAILABLE(ios) = 34,
    kJRSUI_Widget_buttonSegmentedToolbar API_UNAVAILABLE(ios) = 35,
    kJRSUI_Widget_dial API_UNAVAILABLE(ios) = 36,
    kJRSUI_Widget_disclosureTriangle API_UNAVAILABLE(ios) = 37,
    kJRSUI_Widget_dividerGrabber API_UNAVAILABLE(ios) = 38,
    kJRSUI_Widget_dividerSeparatorBar API_UNAVAILABLE(ios) = 39,
    kJRSUI_Widget_dividerSplitter API_UNAVAILABLE(ios) = 40,
    kJRSUI_Widget_focus API_UNAVAILABLE(ios) = 41,
    kJRSUI_Widget_frameGroupBox API_UNAVAILABLE(ios) = 42,
    kJRSUI_Widget_frameGroupBoxSecondary API_UNAVAILABLE(ios) = 43,
    kJRSUI_Widget_frameListBox API_UNAVAILABLE(ios) = 44,
    kJRSUI_Widget_framePlacard API_UNAVAILABLE(ios) = 45,
    kJRSUI_Widget_frameTextField API_UNAVAILABLE(ios) = 46,
    kJRSUI_Widget_frameTextFieldRound API_UNAVAILABLE(ios) = 47,
    kJRSUI_Widget_frameWell API_UNAVAILABLE(ios) = 48,
    kJRSUI_Widget_growBox API_UNAVAILABLE(ios) = 49,
    kJRSUI_Widget_growBoxTextured API_UNAVAILABLE(ios) = 50,
    kJRSUI_Widget_gradient API_UNAVAILABLE(ios) = 51,
    kJRSUI_Widget_menu API_UNAVAILABLE(ios) = 52,
    kJRSUI_Widget_menuItem API_UNAVAILABLE(ios) = 53,
    kJRSUI_Widget_menuBar API_UNAVAILABLE(ios) = 54,
    kJRSUI_Widget_menuTitle API_UNAVAILABLE(ios) = 55,
    kJRSUI_Widget_progressBar API_UNAVAILABLE(ios) = 56,
    kJRSUI_Widget_progressIndeterminateBar API_UNAVAILABLE(ios) = 57,
    kJRSUI_Widget_progressRelevance API_UNAVAILABLE(ios) = 58,
    kJRSUI_Widget_progressSpinner API_UNAVAILABLE(ios) = 59,
    kJRSUI_Widget_scrollBar API_UNAVAILABLE(ios) = 60,
    kJRSUI_Widget_scrollColumnSizer API_UNAVAILABLE(ios) = 61,
    kJRSUI_Widget_slider API_UNAVAILABLE(ios) = 62,
    kJRSUI_Widget_sliderThumb API_UNAVAILABLE(ios) = 63,
    kJRSUI_Widget_synchronization API_UNAVAILABLE(ios) = 64,
    kJRSUI_Widget_tab API_UNAVAILABLE(ios) = 65,
    kJRSUI_Widget_titleBarCloseBox API_UNAVAILABLE(ios) = 66,
    kJRSUI_Widget_titleBarCollapseBox API_UNAVAILABLE(ios) = 67,
    kJRSUI_Widget_titleBarZoomBox API_UNAVAILABLE(ios) = 68,
    kJRSUI_Widget_titleBarToolbarButton API_UNAVAILABLE(ios) = 69,
    kJRSUI_Widget_toolbarItemWell API_UNAVAILABLE(ios) = 70,
    kJRSUI_Widget_windowFrame API_UNAVAILABLE(ios) = 71
};
typedef CFIndex JRSUIWidget API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetWidget(JRSUIControlRef control, JRSUIWidget value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_State_active API_UNAVAILABLE(ios) = 1,
    kJRSUI_State_inactive API_UNAVAILABLE(ios) = 2,
    kJRSUI_State_disabled API_UNAVAILABLE(ios) = 3,
    kJRSUI_State_pressed API_UNAVAILABLE(ios) = 4,
    kJRSUI_State_pulsed API_UNAVAILABLE(ios) = 5,
    kJRSUI_State_rollover API_UNAVAILABLE(ios) = 6,
    kJRSUI_State_drag API_UNAVAILABLE(ios) = 7
};
typedef CFIndex JRSUIState API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetState(JRSUIControlRef control, JRSUIState value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_Size_mini API_UNAVAILABLE(ios) = 1,
    kJRSUI_Size_small API_UNAVAILABLE(ios) = 2,
    kJRSUI_Size_regular API_UNAVAILABLE(ios) = 3,
    kJRSUI_Size_large API_UNAVAILABLE(ios) = 4
};
typedef CFIndex JRSUISize API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetSize(JRSUIControlRef control, JRSUISize value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_Direction_none API_UNAVAILABLE(ios) = 1,
    kJRSUI_Direction_up API_UNAVAILABLE(ios) = 2,
    kJRSUI_Direction_down API_UNAVAILABLE(ios) = 3,
    kJRSUI_Direction_left API_UNAVAILABLE(ios) = 4,
    kJRSUI_Direction_right API_UNAVAILABLE(ios) = 5,
    kJRSUI_Direction_north API_UNAVAILABLE(ios) = 6,
    kJRSUI_Direction_south API_UNAVAILABLE(ios) = 7,
    kJRSUI_Direction_east API_UNAVAILABLE(ios) = 8,
    kJRSUI_Direction_west API_UNAVAILABLE(ios) = 9
};
typedef CFIndex JRSUIDirection API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetDirection(JRSUIControlRef control, JRSUIDirection value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_Orientation_horizontal API_UNAVAILABLE(ios) = 1,
    kJRSUI_Orientation_vertical API_UNAVAILABLE(ios) = 2
};
typedef CFIndex JRSUIOrintation API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetOrientation(JRSUIControlRef control, JRSUIOrintation value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_AlignmentHorizontal_left API_UNAVAILABLE(ios) = 1,
    kJRSUI_AlignmentHorizontal_center API_UNAVAILABLE(ios) = 2,
    kJRSUI_AlignmentHorizontal_right API_UNAVAILABLE(ios) = 3
};
typedef CFIndex JRSUIAlignmentHorizontal API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetAlignmentVertical(JRSUIControlRef control, JRSUIAlignmentHorizontal value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_AlignmentVertical_top API_UNAVAILABLE(ios) = 1,
    kJRSUI_AlignmentVertical_center API_UNAVAILABLE(ios) = 2,
    kJRSUI_AlignmentVertical_bottom API_UNAVAILABLE(ios) = 3
};
typedef CFIndex JRSUIAlignmentVertical API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetAlignmentHorizontal(JRSUIControlRef control, JRSUIAlignmentVertical value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_SegmentPosition_first API_UNAVAILABLE(ios) = 1,
    kJRSUI_SegmentPosition_middle API_UNAVAILABLE(ios) = 2,
    kJRSUI_SegmentPosition_last API_UNAVAILABLE(ios) = 3,
    kJRSUI_SegmentPosition_only API_UNAVAILABLE(ios) = 4
};
typedef CFIndex JRSUISegmentPosition API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetSegmentPosition(JRSUIControlRef control, JRSUISegmentPosition value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_ScrollBarPart_none API_UNAVAILABLE(ios) = 1,
    kJRSUI_ScrollBarPart_thumb API_UNAVAILABLE(ios) = 2,
    kJRSUI_ScrollBarPart_arrowMin API_UNAVAILABLE(ios) = 3,
    kJRSUI_ScrollBarPart_arrowMax API_UNAVAILABLE(ios) = 4,
    kJRSUI_ScrollBarPart_arrowMaxInside API_UNAVAILABLE(ios) = 5,
    kJRSUI_ScrollBarPart_arrowMinInside API_UNAVAILABLE(ios) = 6,
    kJRSUI_ScrollBarPart_trackMin API_UNAVAILABLE(ios) = 7,
    kJRSUI_ScrollBarPart_trackMax API_UNAVAILABLE(ios) = 8
};
typedef CFIndex JRSUIScrollBarPart API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetScrollBarPart(JRSUIControlRef control, JRSUIScrollBarPart value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_Variant_menuGlyph API_UNAVAILABLE(ios) = 1,
    kJRSUI_Variant_menuPopup API_UNAVAILABLE(ios) = 2,
    kJRSUI_Variant_menuPulldown API_UNAVAILABLE(ios) = 3,
    kJRSUI_Variant_menuHierarchical API_UNAVAILABLE(ios) = 4,
    kJRSUI_Variant_gradientListBackgroundEven API_UNAVAILABLE(ios) = 5,
    kJRSUI_Variant_gradientListBackgroundOdd API_UNAVAILABLE(ios) = 6,
    kJRSUI_Variant_gradientSideBar API_UNAVAILABLE(ios) = 7,
    kJRSUI_Variant_gradientSideBarSelection API_UNAVAILABLE(ios) = 8,
    kJRSUI_Variant_gradientSideBarFocusedSelection API_UNAVAILABLE(ios) = 9
};
typedef CFIndex JRSUIVariant API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetVariant(JRSUIControlRef control, JRSUIVariant value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_WindowType_document API_UNAVAILABLE(ios) = 1,
    kJRSUI_WindowType_utility API_UNAVAILABLE(ios) = 2,
    kJRSUI_WindowType_titlelessUtility API_UNAVAILABLE(ios) = 3
};
typedef CFIndex JRSUIWindowType API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetWindowType(JRSUIControlRef control, JRSUIWindowType value);

enum API_UNAVAILABLE(ios) {
    kJRSUI_PresentationState_activeKey API_UNAVAILABLE(ios) = 1,
    kJRSUI_PresentationState_activeMain API_UNAVAILABLE(ios) = 2,
    kJRSUI_PresentationState_inactive API_UNAVAILABLE(ios) = 3
};
typedef CFIndex JRSUIPresentationState API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetPresentationState(JRSUIControlRef control, JRSUIPresentationState value) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));

enum API_UNAVAILABLE(ios) {
    kJRSUI_UserInterfaceLayoutDirection_leftToRight API_UNAVAILABLE(ios) = 1,
    kJRSUI_UserInterfaceLayoutDirection_rightToLeft API_UNAVAILABLE(ios) = 2
};
typedef CFIndex JRSUIUserInterfaceLayoutDirection API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetUserInterfaceLayoutDirection(JRSUIControlRef control, JRSUIUserInterfaceLayoutDirection value) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetShowArrows(JRSUIControlRef control, Boolean value);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSUIControlSetAnimating(JRSUIControlRef control, Boolean value);

#ifdef __cplusplus
}
#endif
