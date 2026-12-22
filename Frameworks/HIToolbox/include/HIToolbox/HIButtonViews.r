/// Rez definitions for HIButtonViews.h: its constants and resource templates.

#ifndef __HIBUTTONVIEWS_R__
#define __HIBUTTONVIEWS_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control push button proc.
#define kControlPushButtonProc 368
/// Control push but left icon proc.
#define kControlPushButLeftIconProc 374
/// Control push but right icon proc.
#define kControlPushButRightIconProc 375

/// Control push button icon on left.
#define kControlPushButtonIconOnLeft 6
/// Control push button icon on right.
#define kControlPushButtonIconOnRight 7

/// Control kind push button.
#define kControlKindPushButton 'push'
/// Control kind push icon button.
#define kControlKindPushIconButton 'picn'

/// Control push button default tag.
#define kControlPushButtonDefaultTag 'dflt'
/// Control push button cancel tag.
#define kControlPushButtonCancelTag 'cncl'
/// Control push button content tag.
#define kControlPushButtonContentTag 'cont'
/// Control push button icon alignment tag.
#define kControlPushButtonIconAlignmentTag 'cpia'
/// Control push button animating tag.
#define kControlPushButtonAnimatingTag 'anim'

/// Control push button is textured tag.
#define kControlPushButtonIsTexturedTag 'metl'
/// Control check box proc.
#define kControlCheckBoxProc 369
/// Control check box auto toggle proc.
#define kControlCheckBoxAutoToggleProc 371
/// Control kind check box.
#define kControlKindCheckBox 'cbox'
/// Control check box unchecked value.
#define kControlCheckBoxUncheckedValue 0
/// Control check box checked value.
#define kControlCheckBoxCheckedValue 1
/// Control check box mixed value.
#define kControlCheckBoxMixedValue 2

/// Control radio button proc.
#define kControlRadioButtonProc 370
/// Control radio button auto toggle proc.
#define kControlRadioButtonAutoToggleProc 372
/// Control radio button unchecked value.
#define kControlRadioButtonUncheckedValue 0
/// Control radio button checked value.
#define kControlRadioButtonCheckedValue 1
/// Control radio button mixed value.
#define kControlRadioButtonMixedValue 2

/// Control radio group proc.
#define kControlRadioGroupProc 416
/// Control kind radio group.
#define kControlKindRadioGroup 'rgrp'
/// Control bevel button small bevel proc.
#define kControlBevelButtonSmallBevelProc 32
/// Control bevel button normal bevel proc.
#define kControlBevelButtonNormalBevelProc 33
/// Control bevel button large bevel proc.
#define kControlBevelButtonLargeBevelProc 34

/// Control bevel button small bevel variant.
#define kControlBevelButtonSmallBevelVariant 0
/// Control bevel button normal bevel variant.
#define kControlBevelButtonNormalBevelVariant 0x01
/// Control bevel button large bevel variant.
#define kControlBevelButtonLargeBevelVariant 0x02
/// Control bevel button menu on right variant.
#define kControlBevelButtonMenuOnRightVariant 0x04

/// Control bevel button small bevel.
#define kControlBevelButtonSmallBevel 0
/// Control bevel button normal bevel.
#define kControlBevelButtonNormalBevel 1
/// Control bevel button large bevel.
#define kControlBevelButtonLargeBevel 2

/// Control behavior pushbutton.
#define kControlBehaviorPushbutton 0
/// Control behavior toggles.
#define kControlBehaviorToggles 0x0100
/// Control behavior sticky.
#define kControlBehaviorSticky 0x0200
/// Control behavior offset contents.
#define kControlBehaviorOffsetContents 0x8000
/// Control behavior single value menu.
#define kControlBehaviorSingleValueMenu 0
/// Control behavior multi value menu.
#define kControlBehaviorMultiValueMenu 0x4000

/// Control behavior command menu.
#define kControlBehaviorCommandMenu 0x2000
/// Control bevel button menu on bottom.
#define kControlBevelButtonMenuOnBottom 0
/// Control bevel button menu on right.
#define kControlBevelButtonMenuOnRight 0x04

/// Control kind bevel button.
#define kControlKindBevelButton 'bevl'
/// Control bevel button align sys direction.
#define kControlBevelButtonAlignSysDirection (-1)
/// Control bevel button align center.
#define kControlBevelButtonAlignCenter 0
/// Control bevel button align left.
#define kControlBevelButtonAlignLeft 1
/// Control bevel button align right.
#define kControlBevelButtonAlignRight 2
/// Control bevel button align top.
#define kControlBevelButtonAlignTop 3
/// Control bevel button align bottom.
#define kControlBevelButtonAlignBottom 4
/// Control bevel button align top left.
#define kControlBevelButtonAlignTopLeft 5
/// Control bevel button align bottom left.
#define kControlBevelButtonAlignBottomLeft 6
/// Control bevel button align top right.
#define kControlBevelButtonAlignTopRight 7
/// Control bevel button align bottom right.
#define kControlBevelButtonAlignBottomRight 8

/// Control bevel button align text sys direction.
#define kControlBevelButtonAlignTextSysDirection 0
/// Control bevel button align text center.
#define kControlBevelButtonAlignTextCenter 1
/// Control bevel button align text flush right.
#define kControlBevelButtonAlignTextFlushRight (-1)
/// Control bevel button align text flush left.
#define kControlBevelButtonAlignTextFlushLeft (-2)

/// Control bevel button place sys direction.
#define kControlBevelButtonPlaceSysDirection (-1)
/// Control bevel button place normally.
#define kControlBevelButtonPlaceNormally 0
/// Control bevel button place to right of graphic.
#define kControlBevelButtonPlaceToRightOfGraphic 1
/// Control bevel button place to left of graphic.
#define kControlBevelButtonPlaceToLeftOfGraphic 2
/// Control bevel button place below graphic.
#define kControlBevelButtonPlaceBelowGraphic 3
/// Control bevel button place above graphic.
#define kControlBevelButtonPlaceAboveGraphic 4

/// Control bevel button content tag.
#define kControlBevelButtonContentTag 'cont'
/// Control bevel button transform tag.
#define kControlBevelButtonTransformTag 'tran'
/// Control bevel button text align tag.
#define kControlBevelButtonTextAlignTag 'tali'
/// Control bevel button text offset tag.
#define kControlBevelButtonTextOffsetTag 'toff'
/// Control bevel button graphic align tag.
#define kControlBevelButtonGraphicAlignTag 'gali'
/// Control bevel button graphic offset tag.
#define kControlBevelButtonGraphicOffsetTag 'goff'
/// Control bevel button text place tag.
#define kControlBevelButtonTextPlaceTag 'tplc'
/// Control bevel button menu value tag.
#define kControlBevelButtonMenuValueTag 'mval'
/// Control bevel button menu handle tag.
#define kControlBevelButtonMenuHandleTag 'mhnd'
/// Control bevel button menu ref tag.
#define kControlBevelButtonMenuRefTag 'mhnd'
/// Control bevel button center popup glyph tag.
#define kControlBevelButtonCenterPopupGlyphTag 'pglc'

/// Control bevel button last menu tag.
#define kControlBevelButtonLastMenuTag 'lmnu'
/// Control bevel button menu delay tag.
#define kControlBevelButtonMenuDelayTag 'mdly'

/// Control bevel button scale icon tag.
#define kControlBevelButtonScaleIconTag 'scal'
/// Control bevel button owned menu ref tag.
#define kControlBevelButtonOwnedMenuRefTag 'omrf'
/// Control bevel button kind tag.
#define kControlBevelButtonKindTag 'bebk'

/// Control bevel button is multi value menu tag.
#define kControlBevelButtonIsMultiValueMenuTag 'mult'
/// Control round button normal size.
#define kControlRoundButtonNormalSize 0
/// Control round button large size.
#define kControlRoundButtonLargeSize 2

/// Control round button content tag.
#define kControlRoundButtonContentTag 'cont'
/// Control round button size tag.
#define kControlRoundButtonSizeTag 'size'

/// Control kind round button.
#define kControlKindRoundButton 'rndb'

#endif
