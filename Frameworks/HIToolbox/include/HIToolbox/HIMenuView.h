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

#if !__LP64__
/// The menu a menu view draws, or NULL for a view of another kind.
extern MenuRef HIMenuViewGetMenu(HIViewRef inView);

/// Gives the view that draws a menu's content, or NULL if none does.
extern OSStatus HIMenuGetContentView(MenuRef inMenu, ThemeMenuType inMenuType, HIViewRef *outView);

/// Gives the view of an item, making it if needed, or NULL for an item with no view class. The menu owns it.
extern OSStatus HIMenuGetItemView(MenuRef inMenu, MenuItemIndex inItem, ThemeMenuType inMenuType, HIViewRef *outView);

/// Sets the class of the view made for an item and the event it is initialized with; NULL for none.
extern OSStatus HIMenuSetItemViewClass(MenuRef inMenu, MenuItemIndex inItem, CFStringRef inClassID, EventRef inInitEvent);

/// Gives the class and the initialize event set for an item's view, which the caller releases.
extern OSStatus HIMenuCopyItemViewClass(MenuRef inMenu, MenuItemIndex inItem, CFStringRef *outClassID, EventRef *outInitEvent);

/// Selects an item in an open menu, or for when the menu next opens.
extern OSStatus HIMenuSetSelection(MenuRef inMenu, ThemeMenuType inMenuType, MenuItemIndex inItem);

/// Whether a view is an item's view or in one, and which item's.
extern Boolean HIMenuItemViewGetEnclosingMenuItem(HIViewRef inItemView, MenuRef *outMenu, MenuItemIndex *outItem);

/// Closes the menus being tracked, for a view in one of them.
extern OSStatus HIMenuItemViewCancelMenuTracking(HIViewRef inItemView, Boolean inImmediate, UInt32 inDismissalReason);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HIMENUVIEW__ */
