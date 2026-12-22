/// The search field view.
#ifndef __HISEARCHFIELD__
#define __HISEARCHFIELD__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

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

#ifdef __cplusplus
}
#endif

#endif /* __HISEARCHFIELD__ */
