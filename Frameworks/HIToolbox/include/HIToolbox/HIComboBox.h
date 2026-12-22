/// The combo box view: an editable text field with a list of choices.
#ifndef __HICOMBOBOX__
#define __HICOMBOBOX__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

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

#ifdef __cplusplus
}
#endif

#endif /* __HICOMBOBOX__ */
