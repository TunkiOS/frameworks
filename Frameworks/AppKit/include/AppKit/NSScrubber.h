#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>
#import <AppKit/NSScrubberLayout.h>
#import <AppKit/NSScrubberItemView.h>

@class NSScrubber, NSScrubberSelectionView, NSNib;

NS_ASSUME_NONNULL_BEGIN

/// What a scrubber asks of the object that supplies its items.
@protocol NSScrubberDataSource <NSObject>
@required
/// How many items there are.
- (NSInteger)numberOfItemsForScrubber:(NSScrubber *)scrubber NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
/// The view for the item at an index.
- (__kindof NSScrubberItemView *)scrubber:(NSScrubber *)scrubber viewForItemAtIndex:(NSInteger)index NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
@end

/// What a scrubber tells its delegate.
@protocol NSScrubberDelegate <NSObject>
@optional
/// The user selected an item.
- (void)scrubber:(NSScrubber *)scrubber didSelectItemAtIndex:(NSInteger)selectedIndex NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
/// The user's finger moved onto an item.
- (void)scrubber:(NSScrubber *)scrubber didHighlightItemAtIndex:(NSInteger)highlightedIndex NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
/// The items that can be seen changed.
- (void)scrubber:(NSScrubber *)scrubber didChangeVisibleRange:(NSRange)visibleRange NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
/// The user touched the scrubber.
- (void)didBeginInteractingWithScrubber:(NSScrubber *)scrubber NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
/// The user let go of the scrubber.
- (void)didFinishInteractingWithScrubber:(NSScrubber *)scrubber NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
/// The touch on the scrubber was cancelled.
- (void)didCancelInteractingWithScrubber:(NSScrubber *)scrubber NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2));
@end

/// How a scrubber responds to a pan.
typedef NS_ENUM(NSInteger, NSScrubberMode) {
    /// The content stays put; the item under the finger is highlighted.
    NSScrubberModeFixed = 0,
    /// The content scrolls with the finger.
    NSScrubberModeFree
} API_AVAILABLE(macos(10.12.2)) NS_SWIFT_NAME(NSScrubber.Mode);

/// Where an item comes to rest in a scrubber's visible area.
typedef NS_ENUM(NSInteger, NSScrubberAlignment) {
    /// Wherever scrolling left it.
    NSScrubberAlignmentNone = 0,
    /// Against the leading edge.
    NSScrubberAlignmentLeading,
    /// Against the trailing edge.
    NSScrubberAlignmentTrailing,
    /// In the middle.
    NSScrubberAlignmentCenter
} API_AVAILABLE(macos(10.12.2)) NS_SWIFT_NAME(NSScrubber.Alignment);

/// A look a scrubber gives its selected item, made into a view for each
/// selection.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubberSelectionStyle : NSObject <NSCoding>
/// An outline drawn over the selected item.
@property (class, strong, readonly) NSScrubberSelectionStyle *outlineOverlayStyle;
/// A rounded shape drawn behind the selected item.
@property (class, strong, readonly) NSScrubberSelectionStyle *roundedBackgroundStyle;
/// A style that subclasses give a view of their own.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A style read from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A new view drawing the style; nil for the base class.
- (nullable __kindof NSScrubberSelectionView *)makeSelectionView;
@end

/// A strip of items for the Touch Bar, supplied by a data source and laid
/// out by a layout object.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubber : NSView
/// The object that says how many items there are and makes their views.
@property (weak, nullable) id<NSScrubberDataSource> dataSource;
/// The object told about selection and interaction.
@property (weak, nullable) id<NSScrubberDelegate> delegate;
/// The object that places the items; a flow layout unless set.
@property (strong) __kindof NSScrubberLayout *scrubberLayout;
/// How many items there are, as the data source said at the last reload.
@property (readonly) NSInteger numberOfItems;
/// The item under the user's finger; -1 for none.
@property (readonly) NSInteger highlightedIndex;
/// The selected item's index; -1 for none.
@property NSInteger selectedIndex;
/// How the scrubber responds to a pan.
@property NSScrubberMode mode;
/// Where a selected item comes to rest.
@property NSScrubberAlignment itemAlignment;
/// Whether the selection follows the finger as it moves.
@property (getter=isContinuous) BOOL continuous;
/// Whether selection views move between items rather than appear in place.
@property BOOL floatsSelectionViews;
/// The look drawn behind the selected item.
@property (strong, nullable) NSScrubberSelectionStyle *selectionBackgroundStyle;
/// The look drawn over the selected item.
@property (strong, nullable) NSScrubberSelectionStyle *selectionOverlayStyle;
/// Whether arrow buttons at the ends page through the items.
@property BOOL showsArrowButtons;
/// Whether shadows at the ends show that there are more items to scroll to.
@property BOOL showsAdditionalContentIndicators;
/// The colour behind the items.
@property (copy, nullable) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// A view drawn behind the items in place of the colour.
@property (strong, nullable) NSView *backgroundView;
/// A scrubber with the frame given.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// A scrubber read from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Asks the data source again how many items there are.
- (void)reloadData;
/// Runs changes made by inserting, removing, moving and reloading items one
/// after another, as one update.
- (void)performSequentialBatchUpdates:(void(NS_NOESCAPE ^)(void))updateBlock;
/// Takes in items the data source added at the indexes.
- (void)insertItemsAtIndexes:(NSIndexSet *)indexes;
/// Takes out the items at the indexes, which the data source removed.
- (void)removeItemsAtIndexes:(NSIndexSet *)indexes;
/// Asks the data source again for the views of the items at the indexes.
- (void)reloadItemsAtIndexes:(NSIndexSet *)indexes;
/// Moves an item from one index to another, as the data source did.
- (void)moveItemAtIndex:(NSInteger)oldIndex toIndex:(NSInteger)newIndex;
/// Scrolls the item at an index to the place given.
- (void)scrollItemAtIndex:(NSInteger)index toAlignment:(NSScrubberAlignment)alignment;
/// The view of the item at an index, when it is shown; nil otherwise.
- (nullable __kindof NSScrubberItemView *)itemViewForItemAtIndex:(NSInteger)index;
/// Says which class to make item views of for an identifier; nil forgets it.
- (void)registerClass:(nullable Class)itemViewClass forItemIdentifier:(NSUserInterfaceItemIdentifier)itemIdentifier;
/// Says which nib to make item views from for an identifier; nil forgets it.
- (void)registerNib:(nullable NSNib *)nib forItemIdentifier:(NSUserInterfaceItemIdentifier)itemIdentifier;
/// A new item view of the class or nib registered for an identifier; nil when
/// none is registered.
- (nullable __kindof NSScrubberItemView *)makeItemWithIdentifier:(NSUserInterfaceItemIdentifier)itemIdentifier owner:(nullable id)owner;
@end

NS_ASSUME_NONNULL_END
