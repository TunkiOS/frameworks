/// Push, check box, radio, bevel and round buttons.
#ifndef __HIBUTTONVIEWS__
#define __HIBUTTONVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Control push values.
enum {
    /// Control push: button proc.
    kControlPushButtonProc = 368,
    /// Control push: but left icon proc.
    kControlPushButLeftIconProc = 374,
    /// Control push: but right icon proc.
    kControlPushButRightIconProc = 375
};

/// The control push button icon alignment type.
typedef UInt16 ControlPushButtonIconAlignment;

/// Control push button icon on values.
enum {
    /// Control push button icon on: left.
    kControlPushButtonIconOnLeft = 6,
    /// Control push button icon on: right.
    kControlPushButtonIconOnRight = 7
};

/// Control kind push values.
enum {
    /// Control kind push: button.
    kControlKindPushButton = 'push',
    /// Control kind push: icon button.
    kControlKindPushIconButton = 'picn'
};

/// The HIObject class identifier of the HI push button.
#define kHIPushButtonClassID CFSTR ("com.apple.HIPushButton")

/// Control push button values.
enum {
    /// Control push button: default tag.
    kControlPushButtonDefaultTag = 'dflt',
    /// Control push button: cancel tag.
    kControlPushButtonCancelTag = 'cncl',
    /// Control push button: content tag.
    kControlPushButtonContentTag = kControlContentTag,
    /// Control push button: icon alignment tag.
    kControlPushButtonIconAlignmentTag = 'cpia',
    /// Control push button: animating tag.
    kControlPushButtonAnimatingTag = 'anim'
};

/// Constants.
enum {
    /// Control push button is textured tag.
    kControlPushButtonIsTexturedTag = 'metl'
};

/// Constants.
enum {
    /// Control check box proc.
    kControlCheckBoxProc = 369
};

/// Constants.
enum {
    /// Control check box auto toggle proc.
    kControlCheckBoxAutoToggleProc = 371
};

/// Constants.
enum {
    /// Control kind check box.
    kControlKindCheckBox = 'cbox'
};

/// The HIObject class identifier of the HI check box.
#define kHICheckBoxClassID CFSTR ("com.apple.HICheckBox")

/// Control check box values.
enum {
    /// Control check box: unchecked value.
    kControlCheckBoxUncheckedValue = 0,
    /// Control check box: checked value.
    kControlCheckBoxCheckedValue = 1,
    /// Control check box: mixed value.
    kControlCheckBoxMixedValue = 2
};

/// Constants.
enum {
    /// Control radio button proc.
    kControlRadioButtonProc = 370
};

/// Constants.
enum {
    /// Control radio button auto toggle proc.
    kControlRadioButtonAutoToggleProc = 372
};

/// Control radio button values.
enum {
    /// Control radio button: unchecked value.
    kControlRadioButtonUncheckedValue = 0,
    /// Control radio button: checked value.
    kControlRadioButtonCheckedValue = 1,
    /// Control radio button: mixed value.
    kControlRadioButtonMixedValue = 2
};

/// Constants.
enum {
    /// Control kind radio button.
    kControlKindRadioButton = 'rdio'
};

/// The HIObject class identifier of the HI radio button.
#define kHIRadioButtonClassID CFSTR ("com.apple.HIRadioButton")

/// Constants.
enum {
    /// Control radio group proc.
    kControlRadioGroupProc = 416
};

/// Constants.
enum {
    /// Control kind radio group.
    kControlKindRadioGroup = 'rgrp'
};

/// The HIObject class identifier of the HI radio group.
#define kHIRadioGroupClassID CFSTR ("com.apple.HIRadioGroup")

/// Control bevel button values.
enum {
    /// Control bevel button: small bevel proc.
    kControlBevelButtonSmallBevelProc = 32,
    /// Control bevel button: normal bevel proc.
    kControlBevelButtonNormalBevelProc = 33,
    /// Control bevel button: large bevel proc.
    kControlBevelButtonLargeBevelProc = 34
};

/// Control bevel button values.
enum {
    /// Control bevel button: small bevel variant.
    kControlBevelButtonSmallBevelVariant = 0,
    /// Control bevel button: normal bevel variant.
    kControlBevelButtonNormalBevelVariant = (1 << 0),
    /// Control bevel button: large bevel variant.
    kControlBevelButtonLargeBevelVariant = (1 << 1),
    /// Control bevel button: menu on right variant.
    kControlBevelButtonMenuOnRightVariant = (1 << 2)
};

/// The control bevel thickness type.
typedef UInt16 ControlBevelThickness;

/// Control bevel button values.
enum {
    /// Control bevel button: small bevel.
    kControlBevelButtonSmallBevel = 0,
    /// Control bevel button: normal bevel.
    kControlBevelButtonNormalBevel = 1,
    /// Control bevel button: large bevel.
    kControlBevelButtonLargeBevel = 2
};

/// Control behavior values.
enum {
    /// Control behavior: pushbutton.
    kControlBehaviorPushbutton = 0,
    /// Control behavior: toggles.
    kControlBehaviorToggles = 0x0100,
    /// Control behavior: sticky.
    kControlBehaviorSticky = 0x0200,
    /// Control behavior: offset contents.
    kControlBehaviorOffsetContents = 0x8000,
    /// Control behavior: single value menu.
    kControlBehaviorSingleValueMenu = 0,
    /// Control behavior: multi value menu.
    kControlBehaviorMultiValueMenu = 0x4000
};

/// Constants.
enum {
    /// Control behavior command menu.
    kControlBehaviorCommandMenu = 0x2000
};

/// The control bevel button behavior type.
typedef UInt16 ControlBevelButtonBehavior;

/// The control bevel button menu behavior type.
typedef UInt16 ControlBevelButtonMenuBehavior;

/// The control bevel button menu placement type.
typedef UInt16 ControlBevelButtonMenuPlacement;

/// Control bevel button menu on values.
enum {
    /// Control bevel button menu on: bottom.
    kControlBevelButtonMenuOnBottom = 0,
    /// Control bevel button menu on: right.
    kControlBevelButtonMenuOnRight = (1 << 2)
};

/// Constants.
enum {
    /// Control kind bevel button.
    kControlKindBevelButton = 'bevl'
};

/// The HIObject class identifier of the HI bevel button.
#define kHIBevelButtonClassID CFSTR ("com.apple.HIBevelButton")

/// The control button graphic alignment type.
typedef SInt16 ControlButtonGraphicAlignment;

/// Control bevel button align values.
enum {
    /// Control bevel button align: sys direction.
    kControlBevelButtonAlignSysDirection = -1,
    /// Control bevel button align: center.
    kControlBevelButtonAlignCenter = 0,
    /// Control bevel button align: left.
    kControlBevelButtonAlignLeft = 1,
    /// Control bevel button align: right.
    kControlBevelButtonAlignRight = 2,
    /// Control bevel button align: top.
    kControlBevelButtonAlignTop = 3,
    /// Control bevel button align: bottom.
    kControlBevelButtonAlignBottom = 4,
    /// Control bevel button align: top left.
    kControlBevelButtonAlignTopLeft = 5,
    /// Control bevel button align: bottom left.
    kControlBevelButtonAlignBottomLeft = 6,
    /// Control bevel button align: top right.
    kControlBevelButtonAlignTopRight = 7,
    /// Control bevel button align: bottom right.
    kControlBevelButtonAlignBottomRight = 8
};

/// The control button text alignment type.
typedef SInt16 ControlButtonTextAlignment;

/// Control bevel button align text values.
enum {
    /// Control bevel button align text: sys direction.
    kControlBevelButtonAlignTextSysDirection = 0,
    /// Control bevel button align text: center.
    kControlBevelButtonAlignTextCenter = 1,
    /// Control bevel button align text: flush right.
    kControlBevelButtonAlignTextFlushRight = -1,
    /// Control bevel button align text: flush left.
    kControlBevelButtonAlignTextFlushLeft = -2
};

/// The control button text placement type.
typedef SInt16 ControlButtonTextPlacement;

/// Control bevel button place values.
enum {
    /// Control bevel button place: sys direction.
    kControlBevelButtonPlaceSysDirection = -1,
    /// Control bevel button place: normally.
    kControlBevelButtonPlaceNormally = 0,
    /// Control bevel button place: to right of graphic.
    kControlBevelButtonPlaceToRightOfGraphic = 1,
    /// Control bevel button place: to left of graphic.
    kControlBevelButtonPlaceToLeftOfGraphic = 2,
    /// Control bevel button place: below graphic.
    kControlBevelButtonPlaceBelowGraphic = 3,
    /// Control bevel button place: above graphic.
    kControlBevelButtonPlaceAboveGraphic = 4
};

/// Control bevel button values.
enum {
    /// Control bevel button: content tag.
    kControlBevelButtonContentTag = kControlContentTag,
    /// Control bevel button: transform tag.
    kControlBevelButtonTransformTag = 'tran',
    /// Control bevel button: text align tag.
    kControlBevelButtonTextAlignTag = 'tali',
    /// Control bevel button: text offset tag.
    kControlBevelButtonTextOffsetTag = 'toff',
    /// Control bevel button: graphic align tag.
    kControlBevelButtonGraphicAlignTag = 'gali',
    /// Control bevel button: graphic offset tag.
    kControlBevelButtonGraphicOffsetTag = 'goff',
    /// Control bevel button: text place tag.
    kControlBevelButtonTextPlaceTag = 'tplc',
    /// Control bevel button: menu value tag.
    kControlBevelButtonMenuValueTag = 'mval',
    /// Control bevel button: menu handle tag.
    kControlBevelButtonMenuHandleTag = 'mhnd',
    /// Control bevel button: menu ref tag.
    kControlBevelButtonMenuRefTag = 'mhnd',
    /// Control bevel button: center popup glyph tag.
    kControlBevelButtonCenterPopupGlyphTag = 'pglc'
};

/// Control bevel button values.
enum {
    /// Control bevel button: last menu tag.
    kControlBevelButtonLastMenuTag = 'lmnu',
    /// Control bevel button: menu delay tag.
    kControlBevelButtonMenuDelayTag = 'mdly'
};

/// Constants.
enum {
    /// Control bevel button scale icon tag.
    kControlBevelButtonScaleIconTag = 'scal'
};

/// Control bevel button values.
enum {
    /// Control bevel button: owned menu ref tag.
    kControlBevelButtonOwnedMenuRefTag = 'omrf',
    /// Control bevel button: kind tag.
    kControlBevelButtonKindTag = 'bebk'
};

/// Constants.
enum {
    /// Control bevel button is multi value menu tag.
    kControlBevelButtonIsMultiValueMenuTag = 'mult'
};

/// The control round button size type.
typedef SInt16 ControlRoundButtonSize;

/// Control round button values.
enum {
    /// Control round button: normal size.
    kControlRoundButtonNormalSize = kControlSizeNormal,
    /// Control round button: large size.
    kControlRoundButtonLargeSize = kControlSizeLarge
};

/// Control round button values.
enum {
    /// Control round button: content tag.
    kControlRoundButtonContentTag = kControlContentTag,
    /// Control round button: size tag.
    kControlRoundButtonSizeTag = kControlSizeTag
};

/// Constants.
enum {
    /// Control kind round button.
    kControlKindRoundButton = 'rndb'
};

/// The HIObject class identifier of the HI round button.
#define kHIRoundButtonClassID CFSTR ("com.apple.HIRoundButton")

#if !__LP64__

// The bevel button for 32-bit programs.

/// Makes a bevel button.
extern OSStatus CreateBevelButtonControl(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlBevelThickness thickness, ControlBevelButtonBehavior behavior, ControlButtonContentInfoPtr info, MenuID menuID, ControlBevelButtonMenuBehavior menuBehavior, ControlBevelButtonMenuPlacement menuPlacement, ControlRef *outControl);

/// Reads the chosen item of a bevel button's menu.
extern OSErr GetBevelButtonMenuValue(ControlRef inButton, MenuItemIndex *outValue);

/// Sets the chosen item of a bevel button's menu.
extern OSErr SetBevelButtonMenuValue(ControlRef inButton, MenuItemIndex inValue);

/// Reads a bevel button's menu.
extern OSErr GetBevelButtonMenuHandle(ControlRef inButton, MenuHandle *outHandle);

/// Reads a bevel button's content.
extern OSErr GetBevelButtonContentInfo(ControlRef inButton, ControlButtonContentInfoPtr outContent);

/// Gives a bevel button other content.
extern OSErr SetBevelButtonContentInfo(ControlRef inButton, ControlButtonContentInfoPtr inContent);

/// Sets the transform a bevel button draws an icon with.
extern OSErr SetBevelButtonTransform(ControlRef inButton, IconTransformType transform);

/// Sets where a bevel button's graphic goes.
extern OSErr SetBevelButtonGraphicAlignment(ControlRef inButton, ControlButtonGraphicAlignment inAlign, SInt16 inHOffset, SInt16 inVOffset);

/// Sets how a bevel button's title is aligned.
extern OSErr SetBevelButtonTextAlignment(ControlRef inButton, ControlButtonTextAlignment inAlign, SInt16 inHOffset);

/// Sets where a bevel button's title goes by its graphic.
extern OSErr SetBevelButtonTextPlacement(ControlRef inButton, ControlButtonTextPlacement inWhere);

/// Makes a round button of the normal or the large size.
extern OSStatus CreateRoundButtonControl(WindowRef inWindow, const Rect *inBoundsRect, ControlRoundButtonSize inSize, ControlButtonContentInfo *inContent, ControlRef *outControl);

/// Makes a push button with an icon beside its title.
extern OSStatus CreatePushButtonWithIconControl(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlButtonContentInfo *icon, ControlPushButtonIconAlignment iconAlignment, ControlRef *outControl);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HIBUTTONVIEWS__ */
