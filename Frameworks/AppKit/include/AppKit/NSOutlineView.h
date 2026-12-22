#import <Foundation/Foundation.h>
#import <AppKit/NSTableView.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A table that shows a tree: its data source gives each item's children,
/// and the rows are the top items with each expanded item's children under
/// it, one level further in. A disclosure triangle beside each item that can
/// be expanded opens and closes it.
NS_SWIFT_UI_ACTOR
@interface NSOutlineView : NSTableView

/// Makes an outline with no columns.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an outline with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The column that is indented and shows the triangles: the one set, or else the first shown column.
@property (nullable, assign) NSTableColumn *outlineTableColumn;

/// Whether an item can be expanded, as the data source says; nil, the top of the tree, can.
- (BOOL)isExpandable:(nullable id)item;
/// The number of children of an item, or of the top for nil, as the data source says.
- (NSInteger)numberOfChildrenOfItem:(nullable id)item;
/// A child of an item, or of the top for nil, as the data source gives it.
- (nullable id)child:(NSInteger)index ofItem:(nullable id)item;
/// Expands an item, and with `expandChildren` its children too; nil stands for every top item, and expands them only with `expandChildren`.
- (void)expandItem:(nullable id)item expandChildren:(BOOL)expandChildren;
/// Expands an item.
- (void)expandItem:(nullable id)item;
/// Collapses an item, and with `collapseChildren` the items under it too; nil stands for every top item, and collapses them only with `collapseChildren`.
- (void)collapseItem:(nullable id)item collapseChildren:(BOOL)collapseChildren;
/// Collapses an item.
- (void)collapseItem:(nullable id)item;
/// Reads an item's row again, and with `reloadChildren` (or for nil) the whole tree.
- (void)reloadItem:(nullable id)item reloadChildren:(BOOL)reloadChildren;
/// Reads an item's row again.
- (void)reloadItem:(nullable id)item;
/// The item a shown item is a child of, or nil.
- (nullable id)parentForItem:(nullable id)item;
/// Where a shown item is among its parent's children, or -1.
- (NSInteger)childIndexForItem:(id)item;
/// The item at a row, or nil.
- (nullable id)itemAtRow:(NSInteger)row;
/// The row of an item, or -1 when it is not shown.
- (NSInteger)rowForItem:(nullable id)item;
/// How deep a shown item is, 0 at the top, or -1.
- (NSInteger)levelForItem:(nullable id)item;
/// How deep a row's item is, or -1.
- (NSInteger)levelForRow:(NSInteger)row;
/// Whether an item is expanded; nil, the top of the tree, always is.
- (BOOL)isItemExpanded:(nullable id)item;
/// How far each level is indented.
@property CGFloat indentationPerLevel;
/// Whether the indentation marker moves with the cell; kept only.
@property BOOL indentationMarkerFollowsCell;
/// Whether the outline column widens as items are expanded; kept only.
@property BOOL autoresizesOutlineColumn;
/// The frame of a row's disclosure triangle: empty for an item that cannot be expanded.
- (NSRect)frameOfOutlineCellAtRow:(NSInteger)row;
/// Retargets a drop; not kept.
- (void)setDropItem:(nullable id)item dropChildIndex:(NSInteger)index;
/// Whether items expanded while dragging over them collapse again: yes.
- (BOOL)shouldCollapseAutoExpandedItemsForDeposited:(BOOL)deposited;
/// Whether the expanded items are saved; kept only.
@property BOOL autosaveExpandedItems;
/// Items were added under a parent: the tree is read again, keeping the selected items.
- (void)insertItemsAtIndexes:(NSIndexSet *)indexes inParent:(nullable id)parent withAnimation:(NSTableViewAnimationOptions)animationOptions;
/// Items were taken out of a parent: the tree is read again, keeping the selected items still shown.
- (void)removeItemsAtIndexes:(NSIndexSet *)indexes inParent:(nullable id)parent withAnimation:(NSTableViewAnimationOptions)animationOptions;
/// An item moved: the tree is read again.
- (void)moveItemAtIndex:(NSInteger)fromIndex inParent:(nullable id)oldParent toIndex:(NSInteger)toIndex inParent:(nullable id)newParent;
/// Whether the outline keeps its items alive; kept only.
@property BOOL stronglyReferencesItems;

@end

/// The outline's data source and delegate, typed by the outline's own
/// protocols, and its layout direction. The table's accessors serve them.
@interface NSOutlineView (NSOutlineViewTypedProperties)
/// The object that hears of expansion and selection and lays out rows.
@property(weak, nullable) id<NSOutlineViewDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// The object that gives the items and their children.
@property(weak, nullable) id<NSOutlineViewDataSource> dataSource API_UNAVAILABLE(macCatalyst);
/// Which side the triangles and indentation start from.
@property NSUserInterfaceLayoutDirection userInterfaceLayoutDirection API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
