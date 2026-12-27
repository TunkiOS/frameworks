#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/NSIndexPath+UIKitAdditions.h>
#import <UIKit/UIScrollView.h>
#import <UIKit/UIFocus.h>
#import <UIKit/UIColor.h>
#import <UIKit/UITableViewCell.h>
#import <UIKit/UITableViewHeaderFooterView.h>

NS_ASSUME_NONNULL_BEGIN

/// The looks of a table.
typedef NS_ENUM(NSInteger, UITableViewStyle) {
    /// Rows edge to edge, with headers that stay at the top while their section scrolls.
    UITableViewStylePlain,
    /// Sections set apart by space, with headers that scroll with them.
    UITableViewStyleGrouped,
    /// Grouped sections inset from the sides.
    UITableViewStyleInsetGrouped API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos)
} NS_SWIFT_NAME(UITableView.Style) API_UNAVAILABLE(watchos);

/// Where scrolling to a row puts it.
typedef NS_ENUM(NSInteger, UITableViewScrollPosition) {
    /// As little scrolling as shows it.
    UITableViewScrollPositionNone,
    /// At the top.
    UITableViewScrollPositionTop,
    /// In the middle.
    UITableViewScrollPositionMiddle,
    /// At the bottom.
    UITableViewScrollPositionBottom
} NS_SWIFT_NAME(UITableView.ScrollPosition) API_UNAVAILABLE(watchos);

/// How rows come and go when they are inserted, deleted or reloaded.
typedef NS_ENUM(NSInteger, UITableViewRowAnimation) {
    /// Fading.
    UITableViewRowAnimationFade,
    /// Sliding in from or out to the right.
    UITableViewRowAnimationRight,
    /// Sliding in from or out to the left.
    UITableViewRowAnimationLeft,
    /// Sliding from the top.
    UITableViewRowAnimationTop,
    /// Sliding from the bottom.
    UITableViewRowAnimationBottom,
    /// No animation.
    UITableViewRowAnimationNone,
    /// Growing from or shrinking to the middle.
    UITableViewRowAnimationMiddle,
    /// The table's choice.
    UITableViewRowAnimationAutomatic = 100
} NS_SWIFT_NAME(UITableView.RowAnimation) API_UNAVAILABLE(watchos);

/// Which elements of a table hug their content.
typedef NS_OPTIONS(NSInteger, UITableViewContentHuggingElements) {
    /// None.
    UITableViewContentHuggingElementsNone = 0,
    /// The section headers.
    UITableViewContentHuggingElementsSectionHeaders = 1 << 0
} NS_SWIFT_NAME(UITableView.ContentHuggingElements) API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// What a separator inset is measured from.
typedef NS_ENUM(NSInteger, UITableViewSeparatorInsetReference) {
    /// The cell's edges.
    UITableViewSeparatorInsetFromCellEdges,
    /// The insets the table works out.
    UITableViewSeparatorInsetFromAutomaticInsets
} NS_SWIFT_NAME(UITableView.SeparatorInsetReference) API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

/// Whether cells that change size make the table lay out again.
typedef NS_ENUM(NSInteger, UITableViewSelfSizingInvalidation) {
    /// No.
    UITableViewSelfSizingInvalidationDisabled,
    /// When a cell asks.
    UITableViewSelfSizingInvalidationEnabled,
    /// When a cell asks, or its constraints change.
    UITableViewSelfSizingInvalidationEnabledIncludingConstraints,
} NS_SWIFT_NAME(UITableView.SelfSizingInvalidation) API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

/// The section index title that stands for the search field.
extern NSString *const UITableViewIndexSearch NS_SWIFT_NAME(UITableView.indexSearch) API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos, watchos);
/// The height that leaves a row, header or footer to the table's standard.
extern const CGFloat UITableViewAutomaticDimension NS_SWIFT_NAME(UITableView.automaticDimension) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos);
/// Posted when a table's selection changes.
extern NSNotificationName const UITableViewSelectionDidChangeNotification NS_SWIFT_NAME(UITableView.selectionDidChangeNotification) API_UNAVAILABLE(watchos);

/// Where focus is moving from and to among a table's rows.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewFocusUpdateContext : UIFocusUpdateContext
/// The index path of the row that held focus; nil when focus was elsewhere.
@property (nonatomic, strong, readonly, nullable) NSIndexPath *previouslyFocusedIndexPath;
/// The index path of the row that is to hold focus; nil when focus moves elsewhere.
@property (nonatomic, strong, readonly, nullable) NSIndexPath *nextFocusedIndexPath;
@end

@class UIVisualEffect;
@class UITableView, UISwipeActionsConfiguration, UITableViewFocusUpdateContext, UIFocusAnimationCoordinator;
@class UIContextMenuConfiguration, UIContextMenuInteraction, UITargetedPreview, UITableViewRowAction;
@protocol UITableViewDataSource, UITableViewDataSourcePrefetching, UISpringLoadedInteractionContext;
@protocol UIContextMenuInteractionCommitAnimating, UIContextMenuInteractionAnimating;

/// Messages a table sends about its rows' display, sizes, selection and editing.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITableViewDelegate <NSObject, UIScrollViewDelegate>
@optional
/// A cell is about to be shown.
- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath;
/// A header view is about to be shown.
- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section API_AVAILABLE(ios(6.0));
/// A footer view is about to be shown.
- (void)tableView:(UITableView *)tableView willDisplayFooterView:(UIView *)view forSection:(NSInteger)section API_AVAILABLE(ios(6.0));
/// A cell left the table's visible part.
- (void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0));
/// A header view left the visible part.
- (void)tableView:(UITableView *)tableView didEndDisplayingHeaderView:(UIView *)view forSection:(NSInteger)section API_AVAILABLE(ios(6.0));
/// A footer view left the visible part.
- (void)tableView:(UITableView *)tableView didEndDisplayingFooterView:(UIView *)view forSection:(NSInteger)section API_AVAILABLE(ios(6.0));

/// A row's height.
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath;
/// A section header's height.
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section;
/// A section footer's height.
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section;
/// A row's height, roughly, before it is measured.
- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(7.0));
/// A header's height, roughly.
- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForHeaderInSection:(NSInteger)section API_AVAILABLE(ios(7.0));
/// A footer's height, roughly.
- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForFooterInSection:(NSInteger)section API_AVAILABLE(ios(7.0));

/// A view for a section's header.
- (nullable UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section;
/// A view for a section's footer.
- (nullable UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section;

/// A row's accessory type, in the oldest tables.
- (UITableViewCellAccessoryType)tableView:(UITableView *)tableView accessoryTypeForRowWithIndexPath:(NSIndexPath *)indexPath API_DEPRECATED("", ios(2.0, 3.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The detail button of a row's accessory was tapped.
- (void)tableView:(UITableView *)tableView accessoryButtonTappedForRowWithIndexPath:(NSIndexPath *)indexPath;

/// Whether a row highlights when touched; YES when not implemented.
- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0));
/// A row was highlighted.
- (void)tableView:(UITableView *)tableView didHighlightRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0));
/// A row's highlight went away.
- (void)tableView:(UITableView *)tableView didUnhighlightRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0));

/// The row the user's choice selects instead, or nil for none.
- (nullable NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath;
/// The row the user's choice deselects instead, or nil for none.
- (nullable NSIndexPath *)tableView:(UITableView *)tableView willDeselectRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(3.0));
/// The user selected a row.
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath;
/// The user deselected a row.
- (void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(3.0));
/// Whether choosing a row performs its primary action.
- (BOOL)tableView:(UITableView *)tableView canPerformPrimaryActionForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The primary action of a row.
- (void)tableView:(UITableView *)tableView performPrimaryActionForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

/// The editing control of a row.
- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath;
/// The title of a row's delete button.
- (nullable NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos);
/// The old swipe actions of a row.
- (nullable NSArray<UITableViewRowAction *> *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath API_DEPRECATED_WITH_REPLACEMENT("tableView:trailingSwipeActionsConfigurationForRowAtIndexPath:", ios(8.0, 13.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The actions a swipe from the leading edge shows.
- (nullable UISwipeActionsConfiguration *)tableView:(UITableView *)tableView leadingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// The actions a swipe from the trailing edge shows.
- (nullable UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// Whether a row's content moves in while editing.
- (BOOL)tableView:(UITableView *)tableView shouldIndentWhileEditingRowAtIndexPath:(NSIndexPath *)indexPath;
/// A swipe is about to edit a row.
- (void)tableView:(UITableView *)tableView willBeginEditingRowAtIndexPath:(NSIndexPath *)indexPath API_UNAVAILABLE(tvos);
/// A swipe's editing of a row ended.
- (void)tableView:(UITableView *)tableView didEndEditingRowAtIndexPath:(nullable NSIndexPath *)indexPath API_UNAVAILABLE(tvos);
/// Where a row being moved may go.
- (NSIndexPath *)tableView:(UITableView *)tableView targetIndexPathForMoveFromRowAtIndexPath:(NSIndexPath *)sourceIndexPath toProposedIndexPath:(NSIndexPath *)proposedDestinationIndexPath;
/// How far a row's content is indented.
- (NSInteger)tableView:(UITableView *)tableView indentationLevelForRowAtIndexPath:(NSIndexPath *)indexPath;

/// Whether a row shows the edit menu.
- (BOOL)tableView:(UITableView *)tableView shouldShowMenuForRowAtIndexPath:(NSIndexPath *)indexPath API_DEPRECATED_WITH_REPLACEMENT("tableView:contextMenuConfigurationForRowAtIndexPath:point:", ios(5.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Whether a row's edit menu offers an action.
- (BOOL)tableView:(UITableView *)tableView canPerformAction:(SEL)action forRowAtIndexPath:(NSIndexPath *)indexPath withSender:(nullable id)sender API_DEPRECATED_WITH_REPLACEMENT("tableView:contextMenuConfigurationForRowAtIndexPath:point:", ios(5.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Performs an action of a row's edit menu.
- (void)tableView:(UITableView *)tableView performAction:(SEL)action forRowAtIndexPath:(NSIndexPath *)indexPath withSender:(nullable id)sender API_DEPRECATED_WITH_REPLACEMENT("tableView:contextMenuConfigurationForRowAtIndexPath:", ios(5.0, 13.0)) API_UNAVAILABLE(visionos, watchos);

/// Whether a row can take focus.
- (BOOL)tableView:(UITableView *)tableView canFocusRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(9.0));
/// Whether focus may move as proposed.
- (BOOL)tableView:(UITableView *)tableView shouldUpdateFocusInContext:(UITableViewFocusUpdateContext *)context API_AVAILABLE(ios(9.0));
/// Focus moved.
- (void)tableView:(UITableView *)tableView didUpdateFocusInContext:(UITableViewFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator API_AVAILABLE(ios(9.0));
/// The row that should take focus first.
- (nullable NSIndexPath *)indexPathForPreferredFocusedViewInTableView:(UITableView *)tableView API_AVAILABLE(ios(9.0));
/// Whether focusing a row selects it.
- (BOOL)tableView:(UITableView *)tableView selectionFollowsFocusForRowAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

/// Whether a row opens when a drag hovers over it.
- (BOOL)tableView:(UITableView *)tableView shouldSpringLoadRowAtIndexPath:(NSIndexPath *)indexPath withContext:(id<UISpringLoadedInteractionContext>)context API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether a two-finger pan may start selecting several rows.
- (BOOL)tableView:(UITableView *)tableView shouldBeginMultipleSelectionInteractionAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);
/// Selecting several rows with a two-finger pan began.
- (void)tableView:(UITableView *)tableView didBeginMultipleSelectionInteractionAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);
/// Selecting several rows with a two-finger pan ended.
- (void)tableViewDidEndMultipleSelectionInteraction:(UITableView *)tableView API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);

/// The context menu of a row.
- (nullable UIContextMenuConfiguration *)tableView:(UITableView *)tableView contextMenuConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point NS_SWIFT_NAME(tableView(_:contextMenuConfigurationForRowAt:point:)) API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The preview a context menu lifts.
- (nullable UITargetedPreview *)tableView:(UITableView *)tableView previewForHighlightingContextMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(tableView(_:previewForHighlightingContextMenuWithConfiguration:)) API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The preview a context menu drops back.
- (nullable UITargetedPreview *)tableView:(UITableView *)tableView previewForDismissingContextMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(tableView(_:previewForDismissingContextMenuWithConfiguration:)) API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The user chose a context menu's preview.
- (void)tableView:(UITableView *)tableView willPerformPreviewActionForMenuWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(id<UIContextMenuInteractionCommitAnimating>)animator API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
/// A context menu is about to show.
- (void)tableView:(UITableView *)tableView willDisplayContextMenuWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator NS_SWIFT_NAME(tableView(_:willDisplayContextMenu:animator:)) API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// A context menu is about to go away.
- (void)tableView:(UITableView *)tableView willEndContextMenuInteractionWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator NS_SWIFT_NAME(tableView(_:willEndContextMenuInteraction:animator:)) API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

/// A scroll view of sections of rows. It asks its data source for the rows' cells as they come into
/// view, reusing those that left it, and its delegate for heights and about selection.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITableView : UIScrollView

/// Makes a table of a style.
- (instancetype)initWithFrame:(CGRect)frame style:(UITableViewStyle)style NS_DESIGNATED_INITIALIZER;
/// Reads a table view from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The table's look.
@property (nonatomic, readonly) UITableViewStyle style;
/// The object that gives the sections, rows and cells; not retained.
@property (nonatomic, weak, nullable) id<UITableViewDataSource> dataSource;
/// The object told about display, sizes and selection; not retained.
@property (nonatomic, weak, nullable) id<UITableViewDelegate> delegate;
/// The object told which rows will be needed soon; not retained.
@property (nonatomic, weak, nullable) id<UITableViewDataSourcePrefetching> prefetchDataSource API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Whether rows are prefetched.
@property (nonatomic, getter=isPrefetchingEnabled) BOOL prefetchingEnabled API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

/// The height of rows the delegate does not size; automatic by default.
@property (nonatomic) CGFloat rowHeight;
/// The height of headers the delegate does not size; automatic by default.
@property (nonatomic) CGFloat sectionHeaderHeight;
/// The height of footers the delegate does not size; automatic by default.
@property (nonatomic) CGFloat sectionFooterHeight;
/// A rough row height, for rows not yet measured.
@property (nonatomic) CGFloat estimatedRowHeight API_AVAILABLE(ios(7.0));
/// A rough header height.
@property (nonatomic) CGFloat estimatedSectionHeaderHeight API_AVAILABLE(ios(7.0));
/// A rough footer height.
@property (nonatomic) CGFloat estimatedSectionFooterHeight API_AVAILABLE(ios(7.0));
/// The height of the empty rows a plain table draws below its content.
@property (nonatomic) CGFloat fillerRowHeight API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The space above each section header; automatic by default.
@property (nonatomic) CGFloat sectionHeaderTopPadding API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

/// The standard inset of the lines between rows.
@property (nonatomic) UIEdgeInsets separatorInset API_AVAILABLE(ios(7.0));
/// What the separator inset is measured from.
@property (nonatomic) UITableViewSeparatorInsetReference separatorInsetReference API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Whether cells that change size make the table lay out again.
@property (nonatomic) UITableViewSelfSizingInvalidation selfSizingInvalidation API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// A view behind the rows, the size of the table.
@property (nonatomic, strong, nullable) UIView *backgroundView API_AVAILABLE(ios(3.2));

/// The number of sections.
@property (nonatomic, readonly) NSInteger numberOfSections;
/// The number of rows in a section.
- (NSInteger)numberOfRowsInSection:(NSInteger)section;
/// A section's rectangle, header and footer included.
- (CGRect)rectForSection:(NSInteger)section;
/// A section header's rectangle.
- (CGRect)rectForHeaderInSection:(NSInteger)section;
/// A section footer's rectangle.
- (CGRect)rectForFooterInSection:(NSInteger)section;
/// A row's rectangle.
- (CGRect)rectForRowAtIndexPath:(NSIndexPath *)indexPath;
/// The row under a point, if any.
- (nullable NSIndexPath *)indexPathForRowAtPoint:(CGPoint)point;
/// The row a visible cell shows.
- (nullable NSIndexPath *)indexPathForCell:(UITableViewCell *)cell;
/// The rows that meet a rectangle.
- (nullable NSArray<NSIndexPath *> *)indexPathsForRowsInRect:(CGRect)rect;
/// The cell of a visible row.
- (nullable __kindof UITableViewCell *)cellForRowAtIndexPath:(NSIndexPath *)indexPath;
/// The cells on show, in row order.
@property (nonatomic, readonly) NSArray<__kindof UITableViewCell *> *visibleCells;
/// The rows on show.
@property (nonatomic, readonly, nullable) NSArray<NSIndexPath *> *indexPathsForVisibleRows;
/// The header view of a visible section, if it is a header and footer view.
- (nullable UITableViewHeaderFooterView *)headerViewForSection:(NSInteger)section API_AVAILABLE(ios(6.0));
/// The footer view of a visible section, if it is a header and footer view.
- (nullable UITableViewHeaderFooterView *)footerViewForSection:(NSInteger)section API_AVAILABLE(ios(6.0));

/// Scrolls a row to a position.
- (void)scrollToRowAtIndexPath:(NSIndexPath *)indexPath atScrollPosition:(UITableViewScrollPosition)scrollPosition animated:(BOOL)animated;
/// Scrolls the first selected row to a position.
- (void)scrollToNearestSelectedRowAtScrollPosition:(UITableViewScrollPosition)scrollPosition animated:(BOOL)animated;

/// Applies the changes the block makes as one batch, then calls the completion.
- (void)performBatchUpdates:(void (^ _Nullable)(void))updates completion:(void (^ _Nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Starts gathering changes into one batch.
- (void)beginUpdates;
/// Applies the changes gathered since `beginUpdates`.
- (void)endUpdates;

/// Adds sections.
- (void)insertSections:(NSIndexSet *)sections withRowAnimation:(UITableViewRowAnimation)animation;
/// Removes sections.
- (void)deleteSections:(NSIndexSet *)sections withRowAnimation:(UITableViewRowAnimation)animation;
/// Moves a section.
- (void)moveSection:(NSInteger)section toSection:(NSInteger)newSection API_AVAILABLE(ios(5.0));
/// Asks for the rows of sections again.
- (void)reloadSections:(NSIndexSet *)sections withRowAnimation:(UITableViewRowAnimation)animation API_AVAILABLE(ios(3.0));
/// Adds rows.
- (void)insertRowsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths withRowAnimation:(UITableViewRowAnimation)animation;
/// Removes rows.
- (void)deleteRowsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths withRowAnimation:(UITableViewRowAnimation)animation;
/// Moves a row.
- (void)moveRowAtIndexPath:(NSIndexPath *)indexPath toIndexPath:(NSIndexPath *)newIndexPath API_AVAILABLE(ios(5.0));
/// Asks for the cells of rows again.
- (void)reloadRowsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths withRowAnimation:(UITableViewRowAnimation)animation API_AVAILABLE(ios(3.0));
/// Asks the data source to configure the existing cells of rows again.
- (void)reconfigureRowsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Whether placeholders of dropped items are waiting for their data.
@property (nonatomic, readonly) BOOL hasUncommittedUpdates API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Asks the data source for everything again.
- (void)reloadData;
/// Asks the data source for the section index again.
- (void)reloadSectionIndexTitles API_AVAILABLE(ios(3.0));

/// Whether the rows show their editing controls.
@property (nonatomic, getter=isEditing) BOOL editing;
/// Enters or leaves editing.
- (void)setEditing:(BOOL)editing animated:(BOOL)animated;

/// Whether the user can select rows; YES by default.
@property (nonatomic) BOOL allowsSelection API_AVAILABLE(ios(3.0));
/// Whether the user can select rows while editing.
@property (nonatomic) BOOL allowsSelectionDuringEditing;
/// Whether several rows can be selected at once.
@property (nonatomic) BOOL allowsMultipleSelection API_AVAILABLE(ios(5.0));
/// Whether several rows can be selected at once while editing.
@property (nonatomic) BOOL allowsMultipleSelectionDuringEditing API_AVAILABLE(ios(5.0));
/// The first selected row.
@property (nonatomic, readonly, nullable) NSIndexPath *indexPathForSelectedRow;
/// The selected rows, or nil when there are none.
@property (nonatomic, readonly, nullable) NSArray<NSIndexPath *> *indexPathsForSelectedRows API_AVAILABLE(ios(5.0));
/// Selects a row (nil clears the selection), without telling the delegate.
- (void)selectRowAtIndexPath:(nullable NSIndexPath *)indexPath animated:(BOOL)animated scrollPosition:(UITableViewScrollPosition)scrollPosition;
/// Deselects a row, without telling the delegate.
- (void)deselectRowAtIndexPath:(NSIndexPath *)indexPath animated:(BOOL)animated;

/// The fewest rows that show the section index.
@property (nonatomic) NSInteger sectionIndexMinimumDisplayRowCount;
/// The section index's text color.
@property (nonatomic, strong, nullable) UIColor *sectionIndexColor API_AVAILABLE(ios(6.0));
/// The section index's background color.
@property (nonatomic, strong, nullable) UIColor *sectionIndexBackgroundColor API_AVAILABLE(ios(7.0));
/// The section index's background color while touched.
@property (nonatomic, strong, nullable) UIColor *sectionIndexTrackingBackgroundColor API_AVAILABLE(ios(6.0));

/// Whether lines separate the rows.
@property (nonatomic) UITableViewCellSeparatorStyle separatorStyle API_UNAVAILABLE(tvos);
/// The color of the lines between rows.
@property (nonatomic, strong, nullable) UIColor *separatorColor API_UNAVAILABLE(tvos);
/// An effect the lines between rows are drawn with, or nil for their color alone.
@property (nonatomic, copy, nullable) UIVisualEffect *separatorEffect API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// Whether cells' margins follow the readable width.
@property (nonatomic) BOOL cellLayoutMarginsFollowReadableWidth API_AVAILABLE(ios(9.0));
/// Whether cells' content views stay out of the safe area.
@property (nonatomic) BOOL insetsContentViewsToSafeArea API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

/// A view above the sections, as tall as its frame.
@property (nonatomic, strong, nullable) UIView *tableHeaderView;
/// A view below the sections, as tall as its frame.
@property (nonatomic, strong, nullable) UIView *tableFooterView;

/// A cell waiting to be reused under an identifier, or a new one of the class registered for it, or nil.
- (nullable __kindof UITableViewCell *)dequeueReusableCellWithIdentifier:(NSString *)identifier;
/// A cell for a row, reused or made from the class registered for the identifier.
- (__kindof UITableViewCell *)dequeueReusableCellWithIdentifier:(NSString *)identifier forIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0));
/// A header or footer view waiting to be reused, or a new one of the registered class, or nil.
- (nullable __kindof UITableViewHeaderFooterView *)dequeueReusableHeaderFooterViewWithIdentifier:(NSString *)identifier API_AVAILABLE(ios(6.0));
/// Registers the class cells are made of for an identifier; nil unregisters it.
- (void)registerClass:(nullable Class)cellClass forCellReuseIdentifier:(NSString *)identifier API_AVAILABLE(ios(6.0));
/// Registers the class header and footer views are made of for an identifier.
- (void)registerClass:(nullable Class)aClass forHeaderFooterViewReuseIdentifier:(NSString *)identifier API_AVAILABLE(ios(6.0));

/// Whether focus goes back to the last focused row when it comes back to the table.
@property (nonatomic) BOOL remembersLastFocusedIndexPath API_AVAILABLE(ios(9.0));
/// Whether focusing a row selects it.
@property (nonatomic) BOOL selectionFollowsFocus API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether rows can take focus.
@property (nonatomic) BOOL allowsFocus API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Whether rows can take focus while editing.
@property (nonatomic) BOOL allowsFocusDuringEditing API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Whether rows can be dragged, when there is a drag delegate; YES by default.
@property (nonatomic) BOOL dragInteractionEnabled API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether a drag from elsewhere held over a row highlights and then selects it; NO by default.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// What shows the menus the delegate gives for rows; nil until the delegate is one that does.
@property (nonatomic, readonly, nullable) UIContextMenuInteraction *contextMenuInteraction API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Whether rows of the table are being dragged.
@property (nonatomic, readonly) BOOL hasActiveDrag API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether a drag that the drop delegate takes is over the table, or is being dropped on it.
@property (nonatomic, readonly) BOOL hasActiveDrop API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Which elements hug their content.
@property (nonatomic) UITableViewContentHuggingElements contentHuggingElements API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

@end

@protocol UITableViewDragDelegate, UITableViewDropDelegate;

@interface UITableView (UITableViewDragAndDrop)
/// The object that gives the items to drag; not retained. The table's rows can be dragged while there is one.
@property (nonatomic, weak, nullable) id<UITableViewDragDelegate> dragDelegate API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// The object that takes dropped items; not retained. The table can be dropped on while there is one.
@property (nonatomic, weak, nullable) id<UITableViewDropDelegate> dropDelegate API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// The object that gives a table its sections, rows and cells.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITableViewDataSource <NSObject>
@required
/// The number of rows in a section.
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section;
/// The cell for a row, usually one dequeued from the table.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath;
@optional
/// The number of sections; one when not implemented.
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView;
/// A section header's title.
- (nullable NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section;
/// A section footer's title.
- (nullable NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section;
/// Whether a row can be edited.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath;
/// Whether a row can be moved.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath;
/// The titles of the section index.
- (nullable NSArray<NSString *> *)sectionIndexTitlesForTableView:(UITableView *)tableView;
/// The section a section index title goes to.
- (NSInteger)tableView:(UITableView *)tableView sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)index;
/// The user deleted or inserted a row.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath;
/// The user moved a row.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath *)destinationIndexPath;
@end

/// The object told which rows a table will need soon.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UITableViewDataSourcePrefetching <NSObject>
@required
/// Rows that will be needed soon.
- (void)tableView:(UITableView *)tableView prefetchRowsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
@optional
/// Rows that will not be needed after all.
- (void)tableView:(UITableView *)tableView cancelPrefetchingForRowsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
@end

NS_ASSUME_NONNULL_END
