/// Rez definitions for HIPopupButton.h: its constants and resource templates.

#ifndef __HIPOPUPBUTTON_R__
#define __HIPOPUPBUTTON_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control popup button proc.
#define kControlPopupButtonProc 400
/// Control popup fixed width variant.
#define kControlPopupFixedWidthVariant 0x01
/// Control popup variable width variant.
#define kControlPopupVariableWidthVariant 0x02
/// Control popup use add res menu variant.
#define kControlPopupUseAddResMenuVariant 0x04
/// Control popup use w font variant.
#define kControlPopupUseWFontVariant 0x08

/// Control kind popup button.
#define kControlKindPopupButton 'popb'
/// Control popup button menu handle tag.
#define kControlPopupButtonMenuHandleTag 'mhan'
/// Control popup button menu ref tag.
#define kControlPopupButtonMenuRefTag 'mhan'
/// Control popup button menu ID tag.
#define kControlPopupButtonMenuIDTag 'mnid'

/// Control popup button extra height tag.
#define kControlPopupButtonExtraHeightTag 'exht'
/// Control popup button owned menu ref tag.
#define kControlPopupButtonOwnedMenuRefTag 'omrf'

/// Control popup button check current tag.
#define kControlPopupButtonCheckCurrentTag 'chck'
/// Control popup arrow east proc.
#define kControlPopupArrowEastProc 192
/// Control popup arrow west proc.
#define kControlPopupArrowWestProc 193
/// Control popup arrow north proc.
#define kControlPopupArrowNorthProc 194
/// Control popup arrow south proc.
#define kControlPopupArrowSouthProc 195
/// Control popup arrow small east proc.
#define kControlPopupArrowSmallEastProc 196
/// Control popup arrow small west proc.
#define kControlPopupArrowSmallWestProc 197
/// Control popup arrow small north proc.
#define kControlPopupArrowSmallNorthProc 198
/// Control popup arrow small south proc.
#define kControlPopupArrowSmallSouthProc 199

/// Control popup arrow orientation east.
#define kControlPopupArrowOrientationEast 0
/// Control popup arrow orientation west.
#define kControlPopupArrowOrientationWest 1
/// Control popup arrow orientation north.
#define kControlPopupArrowOrientationNorth 2
/// Control popup arrow orientation south.
#define kControlPopupArrowOrientationSouth 3

/// Control popup arrow size normal.
#define kControlPopupArrowSizeNormal 0
/// Control popup arrow size small.
#define kControlPopupArrowSizeSmall 1

/// Control kind popup arrow.
#define kControlKindPopupArrow 'parr'
/// Popup fixed width.
#define popupFixedWidth 0x01
/// Popup variable width.
#define popupVariableWidth 0x02
/// Popup use add res menu.
#define popupUseAddResMenu 0x04
/// Popup use w font.
#define popupUseWFont 0x08

/// Popup title bold.
#define popupTitleBold 0x0100
/// Popup title italic.
#define popupTitleItalic 0x0200
/// Popup title underline.
#define popupTitleUnderline 0x0400
/// Popup title outline.
#define popupTitleOutline 0x0800
/// Popup title shadow.
#define popupTitleShadow 0x1000
/// Popup title condense.
#define popupTitleCondense 0x2000
/// Popup title extend.
#define popupTitleExtend 0x4000
/// Popup title no style.
#define popupTitleNoStyle 0x8000

/// Popup title left just.
#define popupTitleLeftJust 0x00000000
/// Popup title center just.
#define popupTitleCenterJust 0x00000001
/// Popup title right just.
#define popupTitleRightJust 0x000000FF

#endif
