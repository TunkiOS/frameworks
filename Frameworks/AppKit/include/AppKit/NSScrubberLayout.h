#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSScrubber, NSScrubberFlowLayout, NSIndexSet;
@protocol NSScrubberDelegate;

NS_ASSUME_NONNULL_BEGIN

/// Where a layout puts one of a scrubber's items, and how it shows it.
API_AVAILABLE(macos(10.12.2))
@interface NSScrubberLayoutAttributes : NSObject <NSCopying>
/// The item's index; -1 for attributes made without one.
@property NSInteger itemIndex;
/// The item's frame, in the scrubber's content.
@property NSRect frame;
/// How opaque the item is; 1 unless set.
@property CGFloat alpha;
@end

/// The way of making attributes.
@interface NSScrubberLayoutAttributes (NSScrubberLayoutAttributesFactories)
/// Attributes for the item at an index, with an empty frame.
+ (instancetype)layoutAttributesForItemAtIndex:(NSInteger)index;
@end

/// The object that places a scrubber's items; subclasses do the placing.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubberLayout : NSObject <NSCoding>
/// The class of the attributes the layout makes.
@property (class, readonly) Class layoutAttributesClass;
/// The scrubber the layout places items for; set when the layout is given
/// to one.
@property (weak, nullable, readonly) NSScrubber *scrubber;
/// The part of the scrubber's content that can be seen.
@property (readonly) NSRect visibleRect;
/// A layout for no scrubber yet.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A layout read from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Marks the placing as out of date, to be worked out again.
- (void)invalidateLayout NS_REQUIRES_SUPER;
/// Works the placing out; subclasses override it, and the base class does
/// nothing.
- (void)prepareLayout;
/// The size of the scrubber's content; empty for the base class.
@property (readonly) NSSize scrubberContentSize;
/// Where the item at an index goes; nil for the base class.
- (nullable __kindof NSScrubberLayoutAttributes *)layoutAttributesForItemAtIndex:(NSInteger)index;
/// Where the items that fall in a rectangle go; none for the base class.
- (NSSet<__kindof NSScrubberLayoutAttributes *> *)layoutAttributesForItemsInRect:(NSRect)rect;
/// Whether a new selection makes the placing out of date; no unless a
/// subclass says so.
@property (readonly) BOOL shouldInvalidateLayoutForSelectionChange;
/// Whether a new highlight makes the placing out of date; no unless a
/// subclass says so.
@property (readonly) BOOL shouldInvalidateLayoutForHighlightChange;
/// Whether scrolling from one visible rectangle to another makes the
/// placing out of date; no unless a subclass says so.
- (BOOL)shouldInvalidateLayoutForChangeFromVisibleRect:(NSRect)fromVisibleRect toVisibleRect:(NSRect)toVisibleRect;
/// Whether the placing is mirrored for right-to-left layout; yes unless a
/// subclass says otherwise.
@property (readonly) BOOL automaticallyMirrorsInRightToLeftLayout;
@end

/// What a flow layout asks of a scrubber's delegate.
@protocol NSScrubberFlowLayoutDelegate <NSScrubberDelegate>
@optional
/// The size of one item, in place of the layout's item size.
- (NSSize)scrubber:(NSScrubber *)scrubber layout:(NSScrubberFlowLayout *)layout sizeForItemAtIndex:(NSInteger)itemIndex;
@end

/// A layout that puts items one after another in a row.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubberFlowLayout : NSScrubberLayout
/// The gap between items; none unless set.
@property CGFloat itemSpacing;
/// The size of each item; 50 by 30 unless set.
@property NSSize itemSize;
/// Marks the placing of some items as out of date.
- (void)invalidateLayoutForItemsAtIndexes:(NSIndexSet *)invalidItemIndexes;
@end

/// A layout that gives a set number of items the scrubber's whole width,
/// each an equal share.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubberProportionalLayout : NSScrubberLayout
/// How many items fill the width; 5 unless set.
@property NSInteger numberOfVisibleItems;
/// A layout showing that many items at once.
- (instancetype)initWithNumberOfVisibleItems:(NSInteger)numberOfVisibleItems NS_DESIGNATED_INITIALIZER;
/// A layout read from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
