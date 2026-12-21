#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSToolbar.h>
#import <AppKit/NSViewController.h>
#import <AppKit/NSTabView.h>

@class NSTabViewItem;

NS_ASSUME_NONNULL_BEGIN

/// A view controller that shows one of its children at a time, each child
/// described by a tab view item. The items are the pages of a tab view,
/// which is the controller's view and whose delegate it is. The selected
/// child's title can become the controller's, and a window showing the
/// controller takes the selected page's size.
NS_SWIFT_UI_ACTOR
@interface NSTabViewController : NSViewController <NSTabViewDelegate, NSToolbarDelegate>

/// How the tabs are shown: a segmented control on top or at the bottom, a toolbar, or not at all.
@property NSTabViewControllerTabStyle tabStyle;
/// How changing the selection is animated.
@property NSViewControllerTransitionOptions transitionOptions;
/// Whether the selected child's title becomes the controller's.
@property BOOL canPropagateSelectedChildViewControllerTitle;
/// The items, in order; setting them replaces the old ones.
@property (copy) NSArray<__kindof NSTabViewItem *> *tabViewItems;
/// The index of the selected item, or -1 when there are none.
@property NSInteger selectedTabViewItemIndex;
/// Puts an item last; its controller becomes a child.
- (void)addTabViewItem:(NSTabViewItem *)tabViewItem;
/// Puts an item at the index; its controller becomes a child.
- (void)insertTabViewItem:(NSTabViewItem *)tabViewItem atIndex:(NSInteger)index;
/// Takes an item out, and its controller from the children.
- (void)removeTabViewItem:(NSTabViewItem *)tabViewItem;
/// The item for the controller.
- (nullable NSTabViewItem *)tabViewItemForViewController:(NSViewController *)viewController;
/// Called once the view, the tab view, is loaded.
- (void)viewDidLoad;
/// The tab view holding the items, made when first asked for; a new one takes the items of the old.
@property (strong) NSTabView *tabView;
/// Whether the item may be selected: any may.
- (BOOL)tabView:(NSTabView *)tabView shouldSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// Called before an item is selected; does nothing.
- (void)tabView:(NSTabView *)tabView willSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// Called after an item is selected: the child's title becomes the controller's, and a window showing it takes its size.
- (void)tabView:(NSTabView *)tabView didSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// An item for the tab with the identifier, in the toolbar of a controller with the toolbar style.
- (nullable NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier willBeInsertedIntoToolbar:(BOOL)flag NS_REQUIRES_SUPER;
/// The identifiers of the tabs, for the toolbar of a controller with the toolbar style; none for another toolbar.
- (NSArray<NSToolbarItemIdentifier> *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar NS_REQUIRES_SUPER;
/// The identifiers of the tabs, as for the default items.
- (NSArray<NSToolbarItemIdentifier> *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar NS_REQUIRES_SUPER;
/// The identifiers of the tabs, as for the default items: every tab can be selected.
- (NSArray<NSToolbarItemIdentifier> *)toolbarSelectableItemIdentifiers:(NSToolbar *)toolbar NS_REQUIRES_SUPER;

@end

NS_ASSUME_NONNULL_END
