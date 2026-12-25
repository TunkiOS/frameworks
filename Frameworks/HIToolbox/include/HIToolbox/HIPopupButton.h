/// Pop-up buttons and pop-up arrows.
#ifndef __HIPOPUPBUTTON__
#define __HIPOPUPBUTTON__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Control popup values.
enum {
    /// Control popup: button proc.
    kControlPopupButtonProc = 400,
    /// Control popup: fixed width variant.
    kControlPopupFixedWidthVariant = 1 << 0,
    /// Control popup: variable width variant.
    kControlPopupVariableWidthVariant = 1 << 1,
    /// Control popup: use add res menu variant.
    kControlPopupUseAddResMenuVariant = 1 << 2,
    /// Control popup: use w font variant.
    kControlPopupUseWFontVariant = kControlUsesOwningWindowsFontVariant
};

/// Constants.
enum {
    /// Control kind popup button.
    kControlKindPopupButton = 'popb'
};

/// The HIObject class identifier of the HI popup button.
#define kHIPopupButtonClassID CFSTR ("com.apple.HIPopupButton")

/// Control popup button menu values.
enum {
    /// Control popup button menu: handle tag.
    kControlPopupButtonMenuHandleTag = 'mhan',
    /// Control popup button menu: ref tag.
    kControlPopupButtonMenuRefTag = 'mhan',
    /// Control popup button menu: ID tag.
    kControlPopupButtonMenuIDTag = 'mnid'
};

/// Control popup button values.
enum {
    /// Control popup button: extra height tag.
    kControlPopupButtonExtraHeightTag = 'exht',
    /// Control popup button: owned menu ref tag.
    kControlPopupButtonOwnedMenuRefTag = 'omrf'
};

/// Constants.
enum {
    /// Control popup button check current tag.
    kControlPopupButtonCheckCurrentTag = 'chck'
};

/// Control popup arrow values.
enum {
    /// Control popup arrow: east proc.
    kControlPopupArrowEastProc = 192,
    /// Control popup arrow: west proc.
    kControlPopupArrowWestProc = 193,
    /// Control popup arrow: north proc.
    kControlPopupArrowNorthProc = 194,
    /// Control popup arrow: south proc.
    kControlPopupArrowSouthProc = 195,
    /// Control popup arrow: small east proc.
    kControlPopupArrowSmallEastProc = 196,
    /// Control popup arrow: small west proc.
    kControlPopupArrowSmallWestProc = 197,
    /// Control popup arrow: small north proc.
    kControlPopupArrowSmallNorthProc = 198,
    /// Control popup arrow: small south proc.
    kControlPopupArrowSmallSouthProc = 199
};

/// Control popup arrow orientation values.
enum {
    /// Control popup arrow orientation: east.
    kControlPopupArrowOrientationEast = 0,
    /// Control popup arrow orientation: west.
    kControlPopupArrowOrientationWest = 1,
    /// Control popup arrow orientation: north.
    kControlPopupArrowOrientationNorth = 2,
    /// Control popup arrow orientation: south.
    kControlPopupArrowOrientationSouth = 3
};

/// The control popup arrow orientation type.
typedef UInt16 ControlPopupArrowOrientation;

/// Control popup arrow size values.
enum {
    /// Control popup arrow size: normal.
    kControlPopupArrowSizeNormal = 0,
    /// Control popup arrow size: small.
    kControlPopupArrowSizeSmall = 1
};

/// The control popup arrow size type.
typedef UInt16 ControlPopupArrowSize;

/// Constants.
enum {
    /// Control kind popup arrow.
    kControlKindPopupArrow = 'parr'
};

/// The HIObject class identifier of the HI popup arrow.
#define kHIPopupArrowClassID CFSTR ("com.apple.hipopuparrow")

/// Popup values.
enum {
    /// Popup: fixed width.
    popupFixedWidth = 1 << 0,
    /// Popup: variable width.
    popupVariableWidth = 1 << 1,
    /// Popup: use add res menu.
    popupUseAddResMenu = 1 << 2,
    /// Popup: use w font.
    popupUseWFont = 1 << 3
};

/// Popup title values.
enum {
    /// Popup title: bold.
    popupTitleBold = 1 << 8,
    /// Popup title: italic.
    popupTitleItalic = 1 << 9,
    /// Popup title: underline.
    popupTitleUnderline = 1 << 10,
    /// Popup title: outline.
    popupTitleOutline = 1 << 11,
    /// Popup title: shadow.
    popupTitleShadow = 1 << 12,
    /// Popup title: condense.
    popupTitleCondense = 1 << 13,
    /// Popup title: extend.
    popupTitleExtend = 1 << 14,
    /// Popup title: no style.
    popupTitleNoStyle = 1 << 15
};

/// Popup title values.
enum {
    /// Popup title: left just.
    popupTitleLeftJust = 0x00000000,
    /// Popup title: center just.
    popupTitleCenterJust = 0x00000001,
    /// Popup title: right just.
    popupTitleRightJust = 0x000000FF
};

#if !__LP64__

// The pop-up arrow for 32-bit programs.

/// Makes an arrow that marks a pop-up menu.
extern OSStatus CreatePopupArrowControl(WindowRef window, const Rect *boundsRect, ControlPopupArrowOrientation orientation, ControlPopupArrowSize size, ControlRef *outControl);

/// Makes a pop-up button over the menu with an ID, or over none yet for -12345.
extern OSStatus CreatePopupButtonControl(WindowRef window, const Rect *boundsRect, CFStringRef title, MenuID menuID, Boolean variableWidth, SInt16 titleWidth, SInt16 titleJustification, Style titleStyle, ControlRef *outControl);

#endif

#ifdef __cplusplus
}
#endif

#endif /* __HIPOPUPBUTTON__ */
