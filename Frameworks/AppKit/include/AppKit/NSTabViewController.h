#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSViewController.h>

@class NSTabViewItem;

NS_ASSUME_NONNULL_BEGIN

/// A view controller that shows one of its children at a time, each child
/// described by a tab view item. The selected child's view fills the
/// controller's view, and its title can become the window's.
NS_SWIFT_UI_ACTOR
@interface NSTabViewController : NSViewController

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
/// Shows the selected child once the view is loaded.
- (void)viewDidLoad;

@end

NS_ASSUME_NONNULL_END
