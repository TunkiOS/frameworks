/// The search field view.
#ifndef __HISEARCHFIELD__
#define __HISEARCHFIELD__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI search field.
#define kHISearchFieldClassID CFSTR ("com.apple.HISearchField")

/// Constants.
enum {
    /// Control kind HI search field.
    kControlKindHISearchField = 'srfd'
};

/// Control search field values.
enum {
    /// Control search field: cancel part.
    kControlSearchFieldCancelPart = 30,
    /// Control search field: menu part.
    kControlSearchFieldMenuPart = 31
};

/// HI search field values.
enum {
    /// HI search field: no attributes.
    kHISearchFieldNoAttributes = 0,
    /// HI search field: attributes cancel.
    kHISearchFieldAttributesCancel = (1 << 0),
    /// HI search field: attributes search icon.
    kHISearchFieldAttributesSearchIcon = (1 << 1)
};

/// Constants.
enum {
    /// Event class search field.
    kEventClassSearchField = 'srfd'
};

/// Constants.
enum {
    /// Event search field cancel clicked.
    kEventSearchFieldCancelClicked = 1
};

/// Constants.
enum {
    /// Event search field search clicked.
    kEventSearchFieldSearchClicked = 2
};

#if !__LP64__

/// Makes a search field in no window and hidden. The bounds, menu and text can be NULL.
extern OSStatus HISearchFieldCreate(const HIRect *inBounds, OptionBits inAttributes, MenuRef inSearchMenu, CFStringRef inDescriptiveText, HIViewRef *outRef);

/// Gives the field a menu, which it retains, and the search icon; NULL takes both away.
extern OSStatus HISearchFieldSetSearchMenu(HIViewRef inSearchField, MenuRef inSearchMenu);

/// Gives the field's menu, not retained for the caller.
extern OSStatus HISearchFieldGetSearchMenu(HIViewRef inSearchField, MenuRef *outSearchMenu);

/// Sets some of a search field's attributes and clears others.
extern OSStatus HISearchFieldChangeAttributes(HIViewRef inSearchField, OptionBits inAttributesToSet, OptionBits inAttributesToClear);

/// Gives a search field's attributes.
extern OSStatus HISearchFieldGetAttributes(HIViewRef inSearchField, OptionBits *outAttributes);

/// Sets the text shown while the field is empty and without the focus, or none.
extern OSStatus HISearchFieldSetDescriptiveText(HIViewRef inSearchField, CFStringRef inDescription);

/// Gives a copy of the descriptive text, which the caller releases, or NULL.
extern OSStatus HISearchFieldCopyDescriptiveText(HIViewRef inSearchField, CFStringRef *outDescription);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HISEARCHFIELD__ */
