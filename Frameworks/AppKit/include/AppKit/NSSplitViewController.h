#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSUserInterfaceValidation.h>
#import <AppKit/NSViewController.h>
#import <AppKit/NSSplitView.h>

@class NSSplitViewItemAccessoryViewController;

NS_ASSUME_NONNULL_BEGIN

/// How the edge of a scroll view's content fades under a bar over it:
/// chosen automatically, softly or with a hard edge. Each style is one
/// shared object.
API_UNAVAILABLE(macCatalyst)
@interface NSScrollEdgeEffectStyle : NSObject
/// The style the system picks for the place.
@property (class, readonly, strong) NSScrollEdgeEffectStyle *automaticStyle;
/// A soft, gradual fade.
@property (class, readonly, strong) NSScrollEdgeEffectStyle *softStyle;
/// A hard edge.
@property (class, readonly, strong) NSScrollEdgeEffectStyle *hardStyle;
@end

/// One pane of a split view controller: the controller whose view fills it
/// and how it sizes and collapses. Its factories set the values for a
/// sidebar, a content list or an inspector.
NS_SWIFT_UI_ACTOR
@interface NSSplitViewItem : NSObject <NSCoding>

/// Reads a pane from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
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
/// The item itself, as changes here are not animated.
- (instancetype)animator;
/// Whether the pane's safe area insets follow what overlaps it; no by default.
@property BOOL automaticallyAdjustsSafeAreaInsets;
/// The accessories stacked above the pane's content, top first; setting them replaces the old ones.
@property (copy) NSArray<NSSplitViewItemAccessoryViewController *> *topAlignedAccessoryViewControllers;
/// Puts an accessory last above the content; its controller becomes a child of the pane's.
- (void)addTopAlignedAccessoryViewController:(NSSplitViewItemAccessoryViewController *)childViewController;
/// Puts an accessory above the content at the index.
- (void)insertTopAlignedAccessoryViewController:(NSSplitViewItemAccessoryViewController *)childViewController atIndex:(NSInteger)index;
/// Takes out the accessory above the content at the index.
- (void)removeTopAlignedAccessoryViewControllerAtIndex:(NSInteger)index;
/// The accessories stacked below the pane's content, top first; setting them replaces the old ones.
@property (copy) NSArray<NSSplitViewItemAccessoryViewController *> *bottomAlignedAccessoryViewControllers;
/// Puts an accessory last below the content; its controller becomes a child of the pane's.
- (void)addBottomAlignedAccessoryViewController:(NSSplitViewItemAccessoryViewController *)childViewController;
/// Puts an accessory below the content at the index.
- (void)insertBottomAlignedAccessoryViewController:(NSSplitViewItemAccessoryViewController *)childViewController atIndex:(NSInteger)index;
/// Takes out the accessory below the content at the index.
- (void)removeBottomAlignedAccessoryViewControllerAtIndex:(NSInteger)index;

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
/// the panes described by split view items. The panes are those of a split
/// view, which is the controller's view and whose delegate it is.
NS_SWIFT_UI_ACTOR
@interface NSSplitViewController : NSViewController <NSSplitViewDelegate, NSUserInterfaceValidations>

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
/// Lays the panes out once the view, the split view, is loaded.
- (void)viewDidLoad;
/// The split view holding the panes, made side by side when first asked for. One set before the view loads takes the panes; setting one after raises NSInternalInconsistencyException.
@property (strong) NSSplitView *splitView;
/// Whether the pane may collapse: its item's answer.
- (BOOL)splitView:(NSSplitView *)splitView canCollapseSubview:(NSView *)subview;
/// Whether the divider is hidden: never.
- (BOOL)splitView:(NSSplitView *)splitView shouldHideDividerAtIndex:(NSInteger)dividerIndex;
/// Whether the item's action can be done: toggling the sidebar or inspector only when there is one.
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item API_AVAILABLE(macos(10.11));
/// Whether a double click on the divider collapses the pane: never.
- (BOOL)splitView:(NSSplitView *)splitView shouldCollapseSubview:(NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex NS_REQUIRES_SUPER API_DEPRECATED("NSSplitView no longer supports collapsing sections via double-click. This delegate method is never called, and NSSplitViewController's implementation always returns NO.", macos(10.5,10.15));
/// The part of the divider that takes clicks: the rectangle proposed.
- (NSRect)splitView:(NSSplitView *)splitView effectiveRect:(NSRect)proposedEffectiveRect forDrawnRect:(NSRect)drawnRect ofDividerAtIndex:(NSInteger)dividerIndex NS_REQUIRES_SUPER;
/// More of the window that drags the divider: none.
- (NSRect)splitView:(NSSplitView *)splitView additionalEffectiveRectOfDividerAtIndex:(NSInteger)dividerIndex NS_REQUIRES_SUPER;

@end

/// A view controller whose view sits above or below the content of a split
/// view item's pane, as wide as the pane: as tall as its preferred content
/// size, or else its view's fitting height, and none while hidden.
API_UNAVAILABLE(macCatalyst)
@interface NSSplitViewItemAccessoryViewController : NSViewController
/// Whether the accessory is hidden, taking no height.
@property (getter=isHidden) BOOL hidden;
/// Whether the content's insets make room for the accessory; yes by default.
@property BOOL automaticallyAppliesContentInsets;
/// Called before the view goes on screen.
- (void)viewWillAppear;
/// Called after the view went on screen.
- (void)viewDidAppear;
/// Called before the view leaves the screen.
- (void)viewWillDisappear;
/// Called after the view left the screen.
- (void)viewDidDisappear;
/// How the content's edge fades under the accessory; the automatic style unless set.
@property (strong) NSScrollEdgeEffectStyle *preferredScrollEdgeEffectStyle;
/// The controller itself, as changes here are not animated.
- (instancetype)animator;
@end

NS_ASSUME_NONNULL_END
