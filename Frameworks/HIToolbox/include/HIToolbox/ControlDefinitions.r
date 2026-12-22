/// Rez definitions for ControlDefinitions.h: its constants and resource templates.

#ifndef __CONTROLDEFINITIONS_R__
#define __CONTROLDEFINITIONS_R__

#ifndef __CONTROLS_R__
#include <HIToolbox/Controls.r>
#endif

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Push but proc.
#define pushButProc 0
/// Check box proc.
#define checkBoxProc 1
/// Radio but proc.
#define radioButProc 2
/// Scroll bar proc.
#define scrollBarProc 16
/// Popup menu proc.
#define popupMenuProc 1008

/// Control label part.
#define kControlLabelPart 1
/// Control menu part.
#define kControlMenuPart 2
/// Control triangle part.
#define kControlTrianglePart 4
/// Control edit text part.
#define kControlEditTextPart 5
/// Control picture part.
#define kControlPicturePart 6
/// Control icon part.
#define kControlIconPart 7
/// Control clock part.
#define kControlClockPart 8
/// Control list box part.
#define kControlListBoxPart 24
/// Control list box double click part.
#define kControlListBoxDoubleClickPart 25
/// Control image well part.
#define kControlImageWellPart 26
/// Control radio group part.
#define kControlRadioGroupPart 27
/// Control button part.
#define kControlButtonPart 10
/// Control check box part.
#define kControlCheckBoxPart 11
/// Control radio button part.
#define kControlRadioButtonPart 11
/// Control up button part.
#define kControlUpButtonPart 20
/// Control down button part.
#define kControlDownButtonPart 21
/// Control page up part.
#define kControlPageUpPart 22
/// Control page down part.
#define kControlPageDownPart 23
/// Control clock hour day part.
#define kControlClockHourDayPart 9
/// Control clock minute month part.
#define kControlClockMinuteMonthPart 10
/// Control clock second year part.
#define kControlClockSecondYearPart 11
/// Control clock AMPM part.
#define kControlClockAMPMPart 12
/// Control data browser part.
#define kControlDataBrowserPart 24
/// Control data browser dragged part.
#define kControlDataBrowserDraggedPart 25

/// Control edit text proc.
#define kControlEditTextProc 272
/// Control edit text password proc.
#define kControlEditTextPasswordProc 274

/// Control edit text inline input proc.
#define kControlEditTextInlineInputProc 276
/// Control kind edit text.
#define kControlKindEditText 'etxt'
/// Control picture proc.
#define kControlPictureProc 304
/// Control picture no track proc.
#define kControlPictureNoTrackProc 305

/// Control kind picture.
#define kControlKindPicture 'pict'
/// Control picture handle tag.
#define kControlPictureHandleTag 'pich'
/// Control list box proc.
#define kControlListBoxProc 352
/// Control list box auto size proc.
#define kControlListBoxAutoSizeProc 353

/// Control kind list box.
#define kControlKindListBox 'lbox'
/// Control list box list handle tag.
#define kControlListBoxListHandleTag 'lhan'
/// Control list box key filter tag.
#define kControlListBoxKeyFilterTag 'fltr'
/// Control list box font style tag.
#define kControlListBoxFontStyleTag 'font'

/// Control list box double click tag.
#define kControlListBoxDoubleClickTag 'dblc'
/// Control list box LDEF tag.
#define kControlListBoxLDEFTag 'ldef'

/// Control list desc res type.
#define kControlListDescResType 'ldes'
/// Control scroll text box proc.
#define kControlScrollTextBoxProc 432
/// Control scroll text box auto scroll proc.
#define kControlScrollTextBoxAutoScrollProc 433

/// Control kind scrolling text box.
#define kControlKindScrollingTextBox 'stbx'
/// Control scroll text box delay before auto scroll tag.
#define kControlScrollTextBoxDelayBeforeAutoScrollTag 'stdl'
/// Control scroll text box delay between auto scroll tag.
#define kControlScrollTextBoxDelayBetweenAutoScrollTag 'scdl'
/// Control scroll text box auto scroll amount tag.
#define kControlScrollTextBoxAutoScrollAmountTag 'samt'
/// Control scroll text box contents tag.
#define kControlScrollTextBoxContentsTag 'tres'
/// Control scroll text box animating tag.
#define kControlScrollTextBoxAnimatingTag 'anim'

/// The resource template of type 'ldes'.
type 'ldes'
{
    switch
 {
      case versionZero:
          key integer = 0;

         integer;
         integer;
         integer;
         integer;
         byte noVertScroll, hasVertScroll;
         fill byte;
         byte noHorizScroll, hasHorizScroll;
         fill byte;
         integer;
         byte noGrowSpace, hasGrowSpace;
         fill byte;
 };
};

#endif
