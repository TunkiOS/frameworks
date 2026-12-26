/// The combo box view: an editable text field with a list of choices.
#ifndef __HICOMBOBOX__
#define __HICOMBOBOX__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI combo box.
#define kHIComboBoxClassID CFSTR ("com.apple.HIComboBox")

/// Constants.
enum {
    /// Event class HI combo box.
    kEventClassHIComboBox = 'hicb'
};

/// Constants.
enum {
    /// Event param combo box list selected item index.
    kEventParamComboBoxListSelectedItemIndex = 'cbli'
};

/// Constants.
enum {
    /// Event combo box list item selected.
    kEventComboBoxListItemSelected = 1
};

/// HI combo box values.
enum {
    /// HI combo box: no attributes.
    kHIComboBoxNoAttributes = 0,
    /// HI combo box: auto completion attribute.
    kHIComboBoxAutoCompletionAttribute = (1 << 0),
    /// HI combo box: auto disclosure attribute.
    kHIComboBoxAutoDisclosureAttribute = (1 << 1),
    /// HI combo box: auto sort attribute.
    kHIComboBoxAutoSortAttribute = (1 << 2),
    /// HI combo box: auto size list attribute.
    kHIComboBoxAutoSizeListAttribute = (1 << 3),
    /// HI combo box: standard attributes.
    kHIComboBoxStandardAttributes = (kHIComboBoxAutoCompletionAttribute | kHIComboBoxAutoDisclosureAttribute | kHIComboBoxAutoSizeListAttribute)
};

/// Constants.
enum {
    /// Control kind HI combo box.
    kControlKindHIComboBox = 'cbbx'
};

/// HI combo box values.
enum {
    /// HI combo box: edit text part.
    kHIComboBoxEditTextPart = 5,
    /// HI combo box: disclosure part.
    kHIComboBoxDisclosurePart = 28
};

/// HI combo box values.
enum {
    /// HI combo box: list tag.
    kHIComboBoxListTag = 'cbls',
    /// HI combo box: list pixel width tag.
    kHIComboBoxListPixelWidthTag = 'cblw',
    /// HI combo box: list pixel height tag.
    kHIComboBoxListPixelHeightTag = 'cblh',
    /// HI combo box: num visible items tag.
    kHIComboBoxNumVisibleItemsTag = 'cbni'
};

#if !__LP64__

/// Makes a combo box in no window and hidden. The text, style and list can be NULL.
extern OSStatus HIComboBoxCreate(const HIRect *boundsRect, CFStringRef text, const ControlFontStyleRec *style, CFArrayRef list, OptionBits inAttributes, HIViewRef *outComboBox);

/// Answers how many items the list has.
extern ItemCount HIComboBoxGetItemCount(HIViewRef inComboBox);

/// Puts an item in the list before the one at an index, or last if there is none there.
extern OSStatus HIComboBoxInsertTextItemAtIndex(HIViewRef inComboBox, CFIndex inIndex, CFStringRef inText);

/// Puts an item last in the list and gives its index.
extern OSStatus HIComboBoxAppendTextItem(HIViewRef inComboBox, CFStringRef inText, CFIndex *outIndex);

/// Gives a copy of an item's text, which the caller releases.
extern OSStatus HIComboBoxCopyTextItemAtIndex(HIViewRef inComboBox, CFIndex inIndex, CFStringRef *outString);

/// Takes an item out of the list.
extern OSStatus HIComboBoxRemoveItemAtIndex(HIViewRef inComboBox, CFIndex inIndex);

/// Sets some of a combo box's attributes and clears others.
extern OSStatus HIComboBoxChangeAttributes(HIViewRef inComboBox, OptionBits inAttributesToSet, OptionBits inAttributesToClear);

/// Gives a combo box's attributes.
extern OSStatus HIComboBoxGetAttributes(HIViewRef inComboBox, OptionBits *outAttributes);

/// Answers whether the list is shown.
extern Boolean HIComboBoxIsListVisible(HIViewRef inComboBox);

/// Shows or hides the list.
extern OSStatus HIComboBoxSetListVisible(HIViewRef inComboBox, Boolean inVisible);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HICOMBOBOX__ */
