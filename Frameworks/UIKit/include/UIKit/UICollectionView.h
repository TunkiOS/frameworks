#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/NSIndexPath+UIKitAdditions.h>
#import <UIKit/UIScrollView.h>
#import <UIKit/UIFocus.h>
#import <UIKit/UICollectionViewLayout.h>
#import <UIKit/UICollectionViewCell.h>

NS_ASSUME_NONNULL_BEGIN

/// The block a collection view calls when an interactive change of layout ends.
typedef void (^UICollectionViewLayoutInteractiveTransitionCompletion)(BOOL completed, BOOL finished) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UICollectionView.LayoutInteractiveTransitionCompletion);

/// Where scrolling to an item puts it, across and along.
typedef NS_OPTIONS(NSUInteger, UICollectionViewScrollPosition) {
    /// As little scrolling as shows it.
    UICollectionViewScrollPositionNone = 0,
    /// At the top.
    UICollectionViewScrollPositionTop = 1 << 0,
    /// In the vertical middle.
    UICollectionViewScrollPositionCenteredVertically = 1 << 1,
    /// At the bottom.
    UICollectionViewScrollPositionBottom = 1 << 2,
    /// At the left.
    UICollectionViewScrollPositionLeft = 1 << 3,
    /// In the horizontal middle.
    UICollectionViewScrollPositionCenteredHorizontally = 1 << 4,
    /// At the right.
    UICollectionViewScrollPositionRight = 1 << 5
} NS_SWIFT_NAME(UICollectionView.ScrollPosition) API_UNAVAILABLE(watchos);

/// How quickly items move out of the way while one is dragged over them.
typedef NS_ENUM(NSInteger, UICollectionViewReorderingCadence) {
    /// At once.
    UICollectionViewReorderingCadenceImmediate,
    /// After a short pause.
    UICollectionViewReorderingCadenceFast,
    /// After a longer pause.
    UICollectionViewReorderingCadenceSlow
} NS_SWIFT_NAME(UICollectionView.ReorderingCadence) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);

/// Whether cells that change size make the collection view lay out again.
typedef NS_ENUM(NSInteger, UICollectionViewSelfSizingInvalidation) {
    /// No.
    UICollectionViewSelfSizingInvalidationDisabled,
    /// When a cell asks.
    UICollectionViewSelfSizingInvalidationEnabled,
    /// When a cell asks, or its constraints change.
    UICollectionViewSelfSizingInvalidationEnabledIncludingConstraints,
} NS_SWIFT_NAME(UICollectionView.SelfSizingInvalidation) API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

/// Where focus is moving from and to among a collection view's items.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewFocusUpdateContext : UIFocusUpdateContext
/// The index path of the item that held focus; nil when focus was elsewhere.
@property (nonatomic, strong, readonly, nullable) NSIndexPath *previouslyFocusedIndexPath;
/// The index path of the item that is to hold focus; nil when focus moves elsewhere.
@property (nonatomic, strong, readonly, nullable) NSIndexPath *nextFocusedIndexPath;
@end

@class UICollectionView, UICollectionViewTransitionLayout, UICollectionViewFocusUpdateContext, UIFocusAnimationCoordinator;
@class UIContextMenuConfiguration, UIContextMenuInteraction, UITargetedPreview, UIWindowSceneActivationConfiguration;
@protocol UISpringLoadedInteractionContext, UIContextMenuInteractionCommitAnimating, UIContextMenuInteractionAnimating;

/// The object that gives a collection view its sections, items and views.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UICollectionViewDataSource <NSObject>
@required
/// The number of items in a section.
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section;
/// The cell for an item, dequeued from the collection view.
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath;
@optional
/// The number of sections; one when not implemented.
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView;
/// The view for a supplementary element, such as a header, dequeued from the collection view.
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath;
/// Whether an item can be moved.
- (BOOL)collectionView:(UICollectionView *)collectionView canMoveItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(9.0));
/// The user moved an item.
- (void)collectionView:(UICollectionView *)collectionView moveItemAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath *)destinationIndexPath API_AVAILABLE(ios(9.0));
/// The titles of an index.
- (nullable NSArray<NSString *> *)indexTitlesForCollectionView:(UICollectionView *)collectionView API_AVAILABLE(ios(14.0), tvos(10.2)) API_UNAVAILABLE(watchos);
/// The item an index title goes to.
- (NSIndexPath *)collectionView:(UICollectionView *)collectionView indexPathForIndexTitle:(NSString *)title atIndex:(NSInteger)index API_AVAILABLE(ios(14.0), tvos(10.2)) API_UNAVAILABLE(watchos);
@end

/// The object told which items a collection view will need soon.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UICollectionViewDataSourcePrefetching <NSObject>
@required
/// Items that will be needed soon.
- (void)collectionView:(UICollectionView *)collectionView prefetchItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(10.0));
@optional
/// Items that will not be needed after all.
- (void)collectionView:(UICollectionView *)collectionView cancelPrefetchingForItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(10.0));
@end

/// Messages a collection view sends about selection, display and editing of its items.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UICollectionViewDelegate <UIScrollViewDelegate>
@optional
/// Whether an item highlights when touched; YES when not implemented.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldHighlightItemAtIndexPath:(NSIndexPath *)indexPath;
/// An item was highlighted.
- (void)collectionView:(UICollectionView *)collectionView didHighlightItemAtIndexPath:(NSIndexPath *)indexPath;
/// An item's highlight went away.
- (void)collectionView:(UICollectionView *)collectionView didUnhighlightItemAtIndexPath:(NSIndexPath *)indexPath;
/// Whether the user may select an item; YES when not implemented.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath;
/// Whether the user may deselect an item; YES when not implemented.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldDeselectItemAtIndexPath:(NSIndexPath *)indexPath;
/// The user selected an item.
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath;
/// The user deselected an item.
- (void)collectionView:(UICollectionView *)collectionView didDeselectItemAtIndexPath:(NSIndexPath *)indexPath;
/// Whether choosing an item performs its primary action.
- (BOOL)collectionView:(UICollectionView *)collectionView canPerformPrimaryActionForItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The primary action of an item.
- (void)collectionView:(UICollectionView *)collectionView performPrimaryActionForItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// A cell is about to be shown.
- (void)collectionView:(UICollectionView *)collectionView willDisplayCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(8.0));
/// A supplementary view is about to be shown.
- (void)collectionView:(UICollectionView *)collectionView willDisplaySupplementaryView:(UICollectionReusableView *)view forElementKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(8.0));
/// A cell left the visible part.
- (void)collectionView:(UICollectionView *)collectionView didEndDisplayingCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath;
/// A supplementary view left the visible part.
- (void)collectionView:(UICollectionView *)collectionView didEndDisplayingSupplementaryView:(UICollectionReusableView *)view forElementOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)indexPath;
/// Whether an item shows the edit menu.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldShowMenuForItemAtIndexPath:(NSIndexPath *)indexPath API_DEPRECATED_WITH_REPLACEMENT("collectionView:contextMenuConfigurationForItemsAtIndexPaths:point:", ios(6.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Whether an item's edit menu offers an action.
- (BOOL)collectionView:(UICollectionView *)collectionView canPerformAction:(SEL)action forItemAtIndexPath:(NSIndexPath *)indexPath withSender:(nullable id)sender API_DEPRECATED_WITH_REPLACEMENT("collectionView:contextMenuConfigurationForItemsAtIndexPaths:point:", ios(6.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Performs an action of an item's edit menu.
- (void)collectionView:(UICollectionView *)collectionView performAction:(SEL)action forItemAtIndexPath:(NSIndexPath *)indexPath withSender:(nullable id)sender API_DEPRECATED_WITH_REPLACEMENT("collectionView:contextMenuConfigurationForItemsAtIndexPaths:point:", ios(6.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The layout that moves between two layouts.
- (nonnull UICollectionViewTransitionLayout *)collectionView:(UICollectionView *)collectionView transitionLayoutForOldLayout:(UICollectionViewLayout *)fromLayout newLayout:(UICollectionViewLayout *)toLayout;
/// Whether an item can take focus.
- (BOOL)collectionView:(UICollectionView *)collectionView canFocusItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(9.0));
/// Whether focus may move as proposed.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldUpdateFocusInContext:(UICollectionViewFocusUpdateContext *)context API_AVAILABLE(ios(9.0));
/// Focus moved.
- (void)collectionView:(UICollectionView *)collectionView didUpdateFocusInContext:(UICollectionViewFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator API_AVAILABLE(ios(9.0));
/// The item that should take focus first.
- (nullable NSIndexPath *)indexPathForPreferredFocusedViewInCollectionView:(UICollectionView *)collectionView API_AVAILABLE(ios(9.0));
/// Whether focusing an item selects it.
- (BOOL)collectionView:(UICollectionView *)collectionView selectionFollowsFocusForItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);
/// Where an item being moved may go.
- (NSIndexPath *)collectionView:(UICollectionView *)collectionView targetIndexPathForMoveOfItemFromOriginalIndexPath:(NSIndexPath *)originalIndexPath atCurrentIndexPath:(NSIndexPath *)currentIndexPath toProposedIndexPath:(NSIndexPath *)proposedIndexPath API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Where an item being moved may go, in older programs.
- (NSIndexPath *)collectionView:(UICollectionView *)collectionView targetIndexPathForMoveFromItemAtIndexPath:(NSIndexPath *)currentIndexPath toProposedIndexPath:(NSIndexPath *)proposedIndexPath API_DEPRECATED_WITH_REPLACEMENT("collectionView:targetIndexPathForMoveOfItemFromOriginalIndexPath:atCurrentIndexPath:toProposedIndexPath:", ios(9.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// The offset to keep after an update or a change of layout.
- (CGPoint)collectionView:(UICollectionView *)collectionView targetContentOffsetForProposedContentOffset:(CGPoint)proposedContentOffset API_AVAILABLE(ios(9.0));
/// Whether an item can be edited.
- (BOOL)collectionView:(UICollectionView *)collectionView canEditItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Whether an item opens when a drag hovers over it.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldSpringLoadItemAtIndexPath:(NSIndexPath *)indexPath withContext:(id<UISpringLoadedInteractionContext>)context API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether a two-finger pan may start selecting several items.
- (BOOL)collectionView:(UICollectionView *)collectionView shouldBeginMultipleSelectionInteractionAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);
/// Selecting several items with a two-finger pan began.
- (void)collectionView:(UICollectionView *)collectionView didBeginMultipleSelectionInteractionAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);
/// Selecting several items with a two-finger pan ended.
- (void)collectionViewDidEndMultipleSelectionInteraction:(UICollectionView *)collectionView API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);
/// The context menu of items.
- (nullable UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView contextMenuConfigurationForItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths point:(CGPoint)point API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The preview a context menu lifts.
- (nullable UITargetedPreview *)collectionView:(UICollectionView *)collectionView contextMenuConfiguration:(UIContextMenuConfiguration *)configuration highlightPreviewForItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The preview a context menu drops back.
- (nullable UITargetedPreview *)collectionView:(UICollectionView *)collectionView contextMenuConfiguration:(UIContextMenuConfiguration *)configuration dismissalPreviewForItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The user chose a context menu's preview.
- (void)collectionView:(UICollectionView *)collectionView willPerformPreviewActionForMenuWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(id<UIContextMenuInteractionCommitAnimating>)animator API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
/// A context menu is about to show.
- (void)collectionView:(UICollectionView *)collectionView willDisplayContextMenuWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator NS_SWIFT_NAME(collectionView(_:willDisplayContextMenu:animator:)) API_AVAILABLE(ios(13.2), tvos(17.0)) API_UNAVAILABLE(watchos);
/// A context menu is about to go away.
- (void)collectionView:(UICollectionView *)collectionView willEndContextMenuInteractionWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator NS_SWIFT_NAME(collectionView(_:willEndContextMenuInteraction:animator:)) API_AVAILABLE(ios(13.2), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The scene an item opens when dragged out.
- (nullable UIWindowSceneActivationConfiguration *)collectionView:(UICollectionView *)collectionView sceneActivationConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);
/// The context menu of an item, in older programs.
- (nullable UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point NS_SWIFT_NAME(collectionView(_:contextMenuConfigurationForItemAt:point:)) API_DEPRECATED_WITH_REPLACEMENT("collectionView:contextMenuConfigurationForItemsAtIndexPaths:point:", ios(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos, tvos);
/// The preview a context menu lifts, in older programs.
- (nullable UITargetedPreview *)collectionView:(UICollectionView *)collectionView previewForHighlightingContextMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(collectionView(_:previewForHighlightingContextMenuWithConfiguration:)) API_DEPRECATED_WITH_REPLACEMENT("collectionView:contextMenuConfiguration:highlightPreviewForItemAtIndexPath:", ios(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos, tvos);
/// The preview a context menu drops back, in older programs.
- (nullable UITargetedPreview *)collectionView:(UICollectionView *)collectionView previewForDismissingContextMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(collectionView(_:previewForDismissingContextMenuWithConfiguration:)) API_DEPRECATED_WITH_REPLACEMENT("collectionView:contextMenuConfiguration:dismissalPreviewForItemAtIndexPath:", ios(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos, tvos);
@end

/// A scroll view that shows items in sections, placed by a layout object. It asks its data source
/// for cells and supplementary views as they come into view, reusing those that left it.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionView : UIScrollView

/// Makes a collection view placed by a layout.
- (instancetype)initWithFrame:(CGRect)frame collectionViewLayout:(UICollectionViewLayout *)layout NS_DESIGNATED_INITIALIZER;
/// Reads a collection view from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The layout; setting it lays the views out again.
@property (nonatomic, strong) UICollectionViewLayout *collectionViewLayout;
/// The object told about selection and display; not retained.
@property (nonatomic, weak, nullable) id <UICollectionViewDelegate> delegate;
/// The object that gives the sections, items and views; not retained.
@property (nonatomic, weak, nullable) id <UICollectionViewDataSource> dataSource;
/// The object told which items will be needed soon, as the view scrolls.
@property (nonatomic, weak, nullable) id<UICollectionViewDataSourcePrefetching> prefetchDataSource API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Whether items are prefetched; YES by default.
@property (nonatomic, getter=isPrefetchingEnabled) BOOL prefetchingEnabled API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Whether items can be dragged, when there is a drag delegate; YES by default.
@property (nonatomic) BOOL dragInteractionEnabled API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether a drag from elsewhere held over an item highlights and then selects it; NO by default.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// What shows the menus the delegate gives for items; nil until the delegate is one that does.
@property (nonatomic, readonly, nullable) UIContextMenuInteraction *contextMenuInteraction API_AVAILABLE(ios(13.2), tvos(17.0)) API_UNAVAILABLE(watchos);
/// How quickly items move aside during a drag; kept.
@property (nonatomic) UICollectionViewReorderingCadence reorderingCadence API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether self-sizing cells lay the view out again; kept.
@property (nonatomic) UICollectionViewSelfSizingInvalidation selfSizingInvalidation API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// A view behind the items, the size of the collection view.
@property (nonatomic, strong, nullable) UIView *backgroundView;

/// Registers the class cells are made of for an identifier.
- (void)registerClass:(nullable Class)cellClass forCellWithReuseIdentifier:(NSString *)identifier;
/// Registers the class supplementary views of a kind are made of for an identifier.
- (void)registerClass:(nullable Class)viewClass forSupplementaryViewOfKind:(NSString *)elementKind withReuseIdentifier:(NSString *)identifier;
/// A cell for an item, reused or made from the registered class; raises when nothing is registered.
- (__kindof UICollectionViewCell *)dequeueReusableCellWithReuseIdentifier:(NSString *)identifier forIndexPath:(NSIndexPath *)indexPath;
/// A supplementary view, reused or made from the registered class; raises when nothing is registered.
- (__kindof UICollectionReusableView *)dequeueReusableSupplementaryViewOfKind:(NSString *)elementKind withReuseIdentifier:(NSString *)identifier forIndexPath:(NSIndexPath *)indexPath;

/// Whether the user can select items; YES by default.
@property (nonatomic) BOOL allowsSelection;
/// Whether several items can be selected; NO by default.
@property (nonatomic) BOOL allowsMultipleSelection;
/// The selected items.
@property (nonatomic, readonly, nullable) NSArray<NSIndexPath *> *indexPathsForSelectedItems;
/// Selects an item, or clears the selection for nil, and scrolls to it; the delegate is not told.
- (void)selectItemAtIndexPath:(nullable NSIndexPath *)indexPath animated:(BOOL)animated scrollPosition:(UICollectionViewScrollPosition)scrollPosition;
/// Deselects an item; the delegate is not told.
- (void)deselectItemAtIndexPath:(NSIndexPath *)indexPath animated:(BOOL)animated;

/// Whether placeholders of dropped items are waiting for their data.
@property (nonatomic, readonly) BOOL hasUncommittedUpdates API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Asks the data source for everything again.
- (void)reloadData;
/// Changes the layout, without animation here.
- (void)setCollectionViewLayout:(UICollectionViewLayout *)layout animated:(BOOL)animated;
/// Changes the layout, then calls the completion with YES.
- (void)setCollectionViewLayout:(UICollectionViewLayout *)layout animated:(BOOL)animated completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(7.0));

/// The number of sections.
@property (nonatomic, readonly) NSInteger numberOfSections;
/// The number of items in a section.
- (NSInteger)numberOfItemsInSection:(NSInteger)section;
/// The layout's attributes for an item.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath;
/// The layout's attributes for a supplementary element.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath;
/// The item under a point.
- (nullable NSIndexPath *)indexPathForItemAtPoint:(CGPoint)point;
/// The item a visible cell shows.
- (nullable NSIndexPath *)indexPathForCell:(UICollectionViewCell *)cell;
/// The place of a visible supplementary view.
- (nullable NSIndexPath *)indexPathForSupplementaryView:(UICollectionReusableView *)supplementaryView;
/// The cell of a visible item.
- (nullable __kindof UICollectionViewCell *)cellForItemAtIndexPath:(NSIndexPath *)indexPath;
/// The cells on show.
@property (nonatomic, readonly) NSArray<__kindof UICollectionViewCell *> *visibleCells;
/// The items on show.
@property (nonatomic, readonly) NSArray<NSIndexPath *> *indexPathsForVisibleItems;
/// A visible supplementary view.
- (nullable UICollectionReusableView *)supplementaryViewForElementKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(9.0));
/// The visible supplementary views of a kind.
- (NSArray<UICollectionReusableView *> *)visibleSupplementaryViewsOfKind:(NSString *)elementKind API_AVAILABLE(ios(9.0));
/// The places of the visible supplementary views of a kind.
- (NSArray<NSIndexPath *> *)indexPathsForVisibleSupplementaryElementsOfKind:(NSString *)elementKind API_AVAILABLE(ios(9.0));
/// Scrolls an item to a position.
- (void)scrollToItemAtIndexPath:(NSIndexPath *)indexPath atScrollPosition:(UICollectionViewScrollPosition)scrollPosition animated:(BOOL)animated;

/// Adds sections.
- (void)insertSections:(NSIndexSet *)sections;
/// Removes sections.
- (void)deleteSections:(NSIndexSet *)sections;
/// Moves a section.
- (void)moveSection:(NSInteger)section toSection:(NSInteger)newSection;
/// Asks for the items of sections again.
- (void)reloadSections:(NSIndexSet *)sections;
/// Adds items.
- (void)insertItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// Removes items.
- (void)deleteItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// Moves an item.
- (void)moveItemAtIndexPath:(NSIndexPath *)indexPath toIndexPath:(NSIndexPath *)newIndexPath;
/// Asks for the cells of items again.
- (void)reloadItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// Asks the data source to configure the existing cells of items again.
- (void)reconfigureItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Applies the changes the block makes as one batch, then calls the completion with YES.
- (void)performBatchUpdates:(void (^ _Nullable)(void))updates completion:(void (^ _Nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC;

/// Whether focus goes back to the last focused item when it comes back to the view.
@property (nonatomic) BOOL remembersLastFocusedIndexPath API_AVAILABLE(ios(9.0));
/// Whether focusing an item selects it, where the delegate does not say.
@property (nonatomic) BOOL selectionFollowsFocus API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether items can take focus, where the delegate does not say.
@property (nonatomic) BOOL allowsFocus API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Whether items can take focus while editing, where the delegate does not say.
@property (nonatomic) BOOL allowsFocusDuringEditing API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Whether items of the view are being dragged.
@property (nonatomic, readonly) BOOL hasActiveDrag API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether a drag that the drop delegate takes is over the view, or is being dropped on it.
@property (nonatomic, readonly) BOOL hasActiveDrop API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the collection view is editing.
@property (nonatomic, getter=isEditing) BOOL editing API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Whether the user can select items while editing.
@property (nonatomic) BOOL allowsSelectionDuringEditing API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Whether several items can be selected while editing.
@property (nonatomic) BOOL allowsMultipleSelectionDuringEditing API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);

@end

@protocol UICollectionViewDragDelegate, UICollectionViewDropDelegate;

@interface UICollectionView (UICollectionViewDragAndDrop)
/// The object that gives the items to drag; not retained. The view's items can be dragged while there is one.
@property (nonatomic, weak, nullable) id<UICollectionViewDragDelegate> dragDelegate API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// The object that takes dropped items; not retained. The view can be dropped on while there is one.
@property (nonatomic, weak, nullable) id<UICollectionViewDropDelegate> dropDelegate API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
