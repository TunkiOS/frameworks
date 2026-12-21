#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>
#import <AppKit/NSScrubberLayout.h>
#import <AppKit/NSScrubberItemView.h>

@class NSScrubberSelectionStyle;
@protocol NSScrubberDataSource, NSScrubberDelegate;

NS_ASSUME_NONNULL_BEGIN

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
/// The colour behind the items.
@property (copy, nullable) NSColor *backgroundColor;
/// A scrubber with the frame given.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// A scrubber read from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Asks the data source again how many items there are.
- (void)reloadData;
/// Scrolls the item at an index to the place given.
- (void)scrollItemAtIndex:(NSInteger)index toAlignment:(NSScrubberAlignment)alignment;
/// Says which class to make item views of for an identifier; nil forgets it.
- (void)registerClass:(nullable Class)itemViewClass forItemIdentifier:(NSUserInterfaceItemIdentifier)itemIdentifier;
/// A new item view of the class registered for an identifier; nil when
/// none is registered.
- (nullable __kindof NSScrubberItemView *)makeItemWithIdentifier:(NSUserInterfaceItemIdentifier)itemIdentifier owner:(nullable id)owner;
@end

NS_ASSUME_NONNULL_END
