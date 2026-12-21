#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCollectionView;

NS_ASSUME_NONNULL_BEGIN

/// Where and how one element of a collection view is shown: an item, a
/// supplementary view such as a section header, or a decoration.
@interface NSCollectionViewLayoutAttributes : NSObject <NSCopying>

/// Makes attributes of an item with no index path and an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The element's frame in the collection view.
@property NSRect frame;
/// The frame's size; setting it keeps the frame's origin.
@property NSSize size;
/// The element's opacity, 1 by default.
@property CGFloat alpha;
/// The element's order front to back, 0 by default.
@property NSInteger zIndex;
/// Whether the element is left out.
@property (getter=isHidden) BOOL hidden;
/// The element's section and index.
@property (strong, nullable) NSIndexPath *indexPath;
/// Whether the element is an item, a supplementary view, a decoration or a gap.
@property (readonly) NSCollectionElementCategory representedElementCategory;
/// The kind of a supplementary or decoration view, or nil for an item.
@property (readonly, nullable) NSString *representedElementKind;

/// Makes attributes for the item at the index path.
+ (instancetype)layoutAttributesForItemWithIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForItem(with:));
/// Makes attributes for the gap before the item at the index path.
+ (instancetype)layoutAttributesForInterItemGapBeforeIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForInterItemGap(before:));
/// Makes attributes for a supplementary view of a kind at the index path.
+ (instancetype)layoutAttributesForSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind withIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForSupplementaryView(ofKind:with:));
/// Makes attributes for a decoration view of a kind at the index path.
+ (instancetype)layoutAttributesForDecorationViewOfKind:(NSCollectionViewDecorationElementKind)decorationViewKind withIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForDecorationView(ofKind:with:));

@end

/// Decides where a collection view's elements go. This base class places
/// nothing; subclasses such as the flow and grid layouts give each element
/// its attributes.
@interface NSCollectionViewLayout : NSObject

/// Makes a layout that belongs to no collection view.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a layout from an archive; the archive's values are not read yet, so it has the defaults.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The collection view the layout belongs to, or nil. Not retained.
@property (nullable, readonly, weak) NSCollectionView *collectionView;
/// Asks for the layout to be worked out again; the collection view lays out its items again.
- (void)invalidateLayout;
/// The class of the attributes the layout makes.
@property (class, readonly) Class layoutAttributesClass;
/// Works out the layout, before the collection view asks for attributes; does nothing here.
- (void)prepareLayout;
/// The attributes of the elements that overlap a rectangle; none here.
- (NSArray<__kindof NSCollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(NSRect)rect;
/// The attributes of an item; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath;
/// The attributes of a supplementary view; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(NSIndexPath *)indexPath;
/// Whether a change of the collection view's bounds needs a new layout: no here.
- (BOOL)shouldInvalidateLayoutForBoundsChange:(NSRect)newBounds;
/// The size of all the content; zero here.
@property (readonly) NSSize collectionViewContentSize;

@end

NS_ASSUME_NONNULL_END
