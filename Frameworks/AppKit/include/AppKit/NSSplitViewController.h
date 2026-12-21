#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSViewController.h>

@class NSSplitView;

NS_ASSUME_NONNULL_BEGIN

/// One pane of a split view controller: the controller whose view fills it
/// and how it sizes and collapses. Its factories set the values for a
/// sidebar, a content list or an inspector.
NS_SWIFT_UI_ACTOR
@interface NSSplitViewItem : NSObject

/// What kind of pane this is.
@property (readonly) NSSplitViewItemBehavior behavior;
/// The controller whose view fills the pane.
@property (strong) NSViewController *viewController;
/// Whether the pane is collapsed.
@property (getter=isCollapsed) BOOL collapsed;
/// Whether the pane may collapse.
@property BOOL canCollapse;
/// How collapsing the pane resizes the window or the other panes.
@property NSSplitViewItemCollapseBehavior collapseBehavior;
/// The least thickness; a negative value means none.
@property CGFloat minimumThickness;
/// The greatest thickness; a negative value means none.
@property CGFloat maximumThickness;
/// The share of the split view the pane prefers; a negative value means none.
@property CGFloat preferredThicknessFraction;
/// How strongly the pane keeps its thickness when the split view resizes.
@property NSLayoutPriority holdingPriority;
/// The greatest thickness the pane takes when sized automatically; a negative value means none.
@property CGFloat automaticMaximumThickness;
/// Whether the collapsed pane opens while something is dragged over its edge.
@property (getter=isSpringLoaded) BOOL springLoaded;
/// Whether the pane collapses when the window becomes too small for it.
@property BOOL canCollapseFromWindowResize;
/// Whether the pane reaches under the title bar.
@property BOOL allowsFullHeightLayout;
/// The line between the title bar and the pane.
@property NSTitlebarSeparatorStyle titlebarSeparatorStyle;

/// Gives a new pane its behavior, that behavior's values, and its controller; the factories use it.
- (void)_compatSetBehavior:(NSSplitViewItemBehavior)behavior viewController:(NSViewController *)viewController;

@end

/// The factory methods of split view items, declared apart because Swift sees them as initializers.
@interface NSSplitViewItem (NSSplitViewItemFactories)
/// Makes a plain pane for the controller.
+ (instancetype)splitViewItemWithViewController:(NSViewController *)viewController;
/// Makes a sidebar pane for the controller: it collapses and springs open.
+ (instancetype)sidebarWithViewController:(NSViewController *)viewController NS_SWIFT_NAME(init(sidebarWithViewController:));
/// Makes a content list pane for the controller.
+ (instancetype)contentListWithViewController:(NSViewController *)viewController NS_SWIFT_NAME(init(contentListWithViewController:));
/// Makes an inspector pane for the controller: it collapses and has a fixed thickness.
+ (instancetype)inspectorWithViewController:(NSViewController *)viewController NS_SWIFT_NAME(init(inspectorWithViewController:));
@end

/// A view controller that shows its children side by side, one in each pane,
/// the panes described by split view items.
NS_SWIFT_UI_ACTOR
@interface NSSplitViewController : NSViewController

/// The panes, in order; setting them replaces the old ones.
@property (copy) NSArray<__kindof NSSplitViewItem *> *splitViewItems;
/// Puts a pane last.
- (void)addSplitViewItem:(NSSplitViewItem *)splitViewItem;
/// Puts a pane at the index.
- (void)insertSplitViewItem:(NSSplitViewItem *)splitViewItem atIndex:(NSInteger)index;
/// Takes a pane out.
- (void)removeSplitViewItem:(NSSplitViewItem *)splitViewItem;
/// The pane showing the controller's view.
- (nullable NSSplitViewItem *)splitViewItemForViewController:(NSViewController *)viewController;
/// The least thickness a sidebar keeps when it overlaps the content; a negative value means the system's choice.
@property CGFloat minimumThicknessForInlineSidebars;
/// Collapses the sidebar, or expands it.
- (void)toggleSidebar:(nullable id)sender;
/// Collapses the inspector, or expands it.
- (void)toggleInspector:(nullable id)sender;
/// Adds the panes' views once the view is loaded.
- (void)viewDidLoad;

@end

NS_ASSUME_NONNULL_END
