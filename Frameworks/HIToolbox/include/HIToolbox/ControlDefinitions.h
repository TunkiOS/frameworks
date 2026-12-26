/// Constants, tags and creation routines of the standard controls.
#ifndef __CONTROLDEFINITIONS__
#define __CONTROLDEFINITIONS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/Lists.h>
#include <HIToolbox/MacHelp.h>
#include <HIToolbox/Menus.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Constants.
enum {
    /// Push but proc.
    pushButProc = 0,
    /// Check box proc.
    checkBoxProc = 1,
    /// Radio but proc.
    radioButProc = 2,
    /// Scroll bar proc.
    scrollBarProc = 16,
    /// Popup menu proc.
    popupMenuProc = 1008
};

/// Control values.
enum {
    /// Control: label part.
    kControlLabelPart = 1,
    /// Control: menu part.
    kControlMenuPart = 2,
    /// Control: triangle part.
    kControlTrianglePart = 4,
    /// Control: edit text part.
    kControlEditTextPart = 5,
    /// Control: picture part.
    kControlPicturePart = 6,
    /// Control: icon part.
    kControlIconPart = 7,
    /// Control: clock part.
    kControlClockPart = 8,
    /// Control: list box part.
    kControlListBoxPart = 24,
    /// Control: list box double click part.
    kControlListBoxDoubleClickPart = 25,
    /// Control: image well part.
    kControlImageWellPart = 26,
    /// Control: radio group part.
    kControlRadioGroupPart = 27,
    /// Control: button part.
    kControlButtonPart = 10,
    /// Control: check box part.
    kControlCheckBoxPart = 11,
    /// Control: radio button part.
    kControlRadioButtonPart = 11,
    /// Control: up button part.
    kControlUpButtonPart = kAppearancePartUpButton,
    /// Control: down button part.
    kControlDownButtonPart = kAppearancePartDownButton,
    /// Control: page up part.
    kControlPageUpPart = kAppearancePartPageUpArea,
    /// Control: page down part.
    kControlPageDownPart = kAppearancePartPageDownArea,
    /// Control: clock hour day part.
    kControlClockHourDayPart = 9,
    /// Control: clock minute month part.
    kControlClockMinuteMonthPart = 10,
    /// Control: clock second year part.
    kControlClockSecondYearPart = 11,
    /// Control: clock AMPM part.
    kControlClockAMPMPart = 12,
    /// Control: data browser part.
    kControlDataBrowserPart = 24,
    /// Control: data browser dragged part.
    kControlDataBrowserDraggedPart = 25
};

/// Control edit text values.
enum {
    /// Control edit text: proc.
    kControlEditTextProc = 272,
    /// Control edit text: password proc.
    kControlEditTextPasswordProc = 274
};

/// Constants.
enum {
    /// Control edit text inline input proc.
    kControlEditTextInlineInputProc = 276
};

/// Constants.
enum {
    /// Control kind edit text.
    kControlKindEditText = 'etxt'
};

/// Control edit text values.
enum {
    /// Control edit text: TE handle tag.
    kControlEditTextTEHandleTag = 'than',
    /// Control edit text: inline pre update proc tag.
    kControlEditTextInlinePreUpdateProcTag = 'prup',
    /// Control edit text: inline post update proc tag.
    kControlEditTextInlinePostUpdateProcTag = 'poup'
};

/// Control picture values.
enum {
    /// Control picture: proc.
    kControlPictureProc = 304,
    /// Control picture: no track proc.
    kControlPictureNoTrackProc = 305
};

/// Constants.
enum {
    /// Control kind picture.
    kControlKindPicture = 'pict'
};

/// The HIObject class identifier of the HI picture view.
#define kHIPictureViewClassID CFSTR ("com.apple.HIPictureView")

/// Constants.
enum {
    /// Control picture handle tag.
    kControlPictureHandleTag = 'pich'
};

/// Control list box values.
enum {
    /// Control list box: proc.
    kControlListBoxProc = 352,
    /// Control list box: auto size proc.
    kControlListBoxAutoSizeProc = 353
};

/// Constants.
enum {
    /// Control kind list box.
    kControlKindListBox = 'lbox'
};

/// Control list box values.
enum {
    /// Control list box: list handle tag.
    kControlListBoxListHandleTag = 'lhan',
    /// Control list box: key filter tag.
    kControlListBoxKeyFilterTag = 1718383730,
    /// Control list box: font style tag.
    kControlListBoxFontStyleTag = 1718578804
};

/// Control list box values.
enum {
    /// Control list box: double click tag.
    kControlListBoxDoubleClickTag = 'dblc',
    /// Control list box: LDEF tag.
    kControlListBoxLDEFTag = 'ldef'
};

/// Constants.
enum {
    /// Control list desc res type.
    kControlListDescResType = 'ldes'
};

/// Control scroll text box values.
enum {
    /// Control scroll text box: proc.
    kControlScrollTextBoxProc = 432,
    /// Control scroll text box: auto scroll proc.
    kControlScrollTextBoxAutoScrollProc = 433
};

/// Constants.
enum {
    /// Control kind scrolling text box.
    kControlKindScrollingTextBox = 'stbx'
};

/// Control scroll text box values.
enum {
    /// Control scroll text box: delay before auto scroll tag.
    kControlScrollTextBoxDelayBeforeAutoScrollTag = 'stdl',
    /// Control scroll text box: delay between auto scroll tag.
    kControlScrollTextBoxDelayBetweenAutoScrollTag = 'scdl',
    /// Control scroll text box: auto scroll amount tag.
    kControlScrollTextBoxAutoScrollAmountTag = 'samt',
    /// Control scroll text box: contents tag.
    kControlScrollTextBoxContentsTag = 'tres',
    /// Control scroll text box: animating tag.
    kControlScrollTextBoxAnimatingTag = 'anim'
};

#if !__LP64__

/// Makes an edit text control, for a password if asked. The text and the style may be NULL.
extern OSStatus CreateEditTextControl(WindowRef window, const Rect *boundsRect, CFStringRef text, Boolean isPassword, Boolean useInlineInput, const ControlFontStyleRec *style, ControlRef *outControl);

/// Makes a box of text from a 'TEXT' resource that can't be edited, with a scroll bar or scrolling itself. Delays are in ticks.
extern OSStatus CreateScrollingTextBoxControl(WindowRef window, const Rect *boundsRect, SInt16 contentResID, Boolean autoScroll, UInt32 delayBeforeAutoScroll, UInt32 delayBetweenAutoScroll, UInt16 autoScrollAmount, ControlRef *outControl);

/// Makes a control that holds a list of empty cells, drawn as text unless a definition is given. With autoSize it is as high as whole cells.
extern OSStatus CreateListBoxControl(WindowRef window, const Rect *boundsRect, Boolean autoSize, SInt16 numRows, SInt16 numColumns, Boolean horizScroll, Boolean vertScroll, SInt16 cellHeight, SInt16 cellWidth, Boolean hasGrowSpace, const ListDefSpec *listDef, ControlRef *outControl);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __CONTROLDEFINITIONS__ */
