/// Views that draw the content of a menu.
#ifndef __HIMENUVIEW__
#define __HIMENUVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>
#include <HIToolbox/Menus.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI menu view.
#define kHIMenuViewClassID CFSTR ("com.apple.HIMenuView")

/// The HIObject class identifier of the HI standard menu view.
#define kHIStandardMenuViewClassID CFSTR ("com.apple.HIStandardMenuView")

/// Control kind HI values.
enum {
    /// Control kind HI: menu view.
    kControlKindHIMenuView = 'menu',
    /// Control kind HI: standard menu view.
    kControlKindHIStandardMenuView = 'smnu'
};

/// HI view menu content ID.
extern const HIViewID kHIViewMenuContentID AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

#ifdef __cplusplus
}
#endif

#endif /* __HIMENUVIEW__ */
