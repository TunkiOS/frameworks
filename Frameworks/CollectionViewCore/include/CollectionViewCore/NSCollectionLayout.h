#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSCollectionLayoutSection, NSCollectionLayoutGroup, NSCollectionLayoutItem, NSCollectionLayoutSupplementaryItem;
@class NSCollectionLayoutBoundarySupplementaryItem, NSCollectionLayoutDecorationItem, NSCollectionLayoutSize;
@class NSCollectionLayoutDimension, NSCollectionLayoutSpacing, NSCollectionLayoutEdgeSpacing, NSCollectionLayoutAnchor;
@class NSCollectionLayoutGroupCustomItem, UICollectionLayoutSectionOrthogonalScrollingProperties;

/// Insets from the four sides of a rectangle, the leading and trailing ones
/// following the reading direction. AppKit and UIKit each declare the same
/// structure under this name.
typedef struct NSDirectionalEdgeInsets {
    CGFloat top;
    CGFloat leading;
    CGFloat bottom;
    CGFloat trailing;
} NSDirectionalEdgeInsets;

/// The block a section calls with its visible items each time they are laid
/// out: the items, the scrolling offset and the layout's environment.
typedef void (^NSCollectionLayoutSectionVisibleItemsInvalidationHandler)(NSArray *visibleItems, CGPoint contentOffset, id layoutEnvironment);
/// The block a custom group asks for the frames of its items, given the
/// layout's environment.
typedef NSArray<NSCollectionLayoutGroupCustomItem *> * _Nonnull (^NSCollectionLayoutGroupCustomItemProvider)(id layoutEnvironment);

/// How a section that scrolls across the layout's direction slows down and
/// bounces.
@interface UICollectionLayoutSectionOrthogonalScrollingProperties : NSObject <NSCopying>
/// How fast the scrolling slows down; -1, the rate the scrolling behavior
/// implies, by default.
@property (nonatomic) CGFloat decelerationRate;
/// Whether the section bounces at its ends: 0 when its content is longer
/// than it, 1 always, 2 never.
@property (nonatomic) NSInteger bounce;
@end

/// One section of a compositional layout: a group repeated until the
/// section's items are placed.
@interface NSCollectionLayoutSection : NSObject <NSCopying>
/// A section that repeats a group.
+ (instancetype)sectionWithGroup:(NSCollectionLayoutGroup *)group NS_SWIFT_NAME(init(group:));
/// Space inside the section's edges; none by default.
@property (nonatomic) NSDirectionalEdgeInsets contentInsets;
/// The space between one group and the next; 0 by default.
@property (nonatomic) CGFloat interGroupSpacing;
/// Which insets of the collection view the content insets are measured
/// from, by UIKit's numbering; 0, the system's choice, by default.
@property (nonatomic) NSInteger contentInsetsReference;
/// Which insets the boundary items are measured from, by the same numbering.
@property (nonatomic) NSInteger supplementaryContentInsetsReference;
/// Whether, and how, the groups run across the scrolling direction; 0, not
/// at all, by default.
@property (nonatomic) NSInteger orthogonalScrollingBehavior;
/// How the section scrolls when it scrolls across.
@property (nonatomic, readonly) UICollectionLayoutSectionOrthogonalScrollingProperties *orthogonalScrollingProperties;
/// Headers, footers and other views along the section's edges.
@property (nonatomic, copy) NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *boundarySupplementaryItems;
/// Whether the boundary items keep inside the content insets; YES by default.
@property (nonatomic) BOOL supplementariesFollowContentInsets;
/// A block called with the visible items as the section is laid out.
@property (nonatomic, copy, nullable) NSCollectionLayoutSectionVisibleItemsInvalidationHandler visibleItemsInvalidationHandler;
/// Views drawn behind the section.
@property (nonatomic, copy) NSArray<NSCollectionLayoutDecorationItem *> *decorationItems;
/// The group the section repeats, for the layouts of AppKit and UIKit.
@property (nonatomic, readonly) NSCollectionLayoutGroup *_compatGroup;
@end

/// One item of a compositional layout: its size, and the space inside and
/// around it.
@interface NSCollectionLayoutItem : NSObject <NSCopying>
/// An item of a size.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize;
/// An item of a size with views fastened to it.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems;
/// Space inside the item's slot that the item does not cover.
@property (nonatomic) NSDirectionalEdgeInsets contentInsets;
/// Space kept around the item's slot; fixed spacing of 0 on every side by
/// default.
@property (nonatomic, copy, nullable) NSCollectionLayoutEdgeSpacing *edgeSpacing;
/// The item's size.
@property (nonatomic, readonly) NSCollectionLayoutSize *layoutSize;
/// The views fastened to the item.
@property (nonatomic, readonly) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems;
@end

/// The frame of one item of a custom group.
@interface NSCollectionLayoutGroupCustomItem : NSObject <NSCopying>
/// An item at a frame in the group.
+ (instancetype)customItemWithFrame:(CGRect)frame;
/// An item at a frame in the group, ordered front to back by the index.
+ (instancetype)customItemWithFrame:(CGRect)frame zIndex:(NSInteger)zIndex;
/// The frame, in the group's space.
@property (nonatomic, readonly) CGRect frame;
/// The order front to back.
@property (nonatomic, readonly) NSInteger zIndex;
@end

/// Items, or smaller groups, placed across, down, or where a block says.
@interface NSCollectionLayoutGroup : NSCollectionLayoutItem <NSCopying>
/// A row that repeats a child a number of times.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(horizontal(layoutSize:repeatingSubitem:count:));
/// A row of children, placed in turn while they fit.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems NS_SWIFT_NAME(horizontal(layoutSize:subitems:));
/// A column that repeats a child a number of times.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(vertical(layoutSize:repeatingSubitem:count:));
/// A column of children, placed in turn while they fit.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems NS_SWIFT_NAME(vertical(layoutSize:subitems:));
/// A group whose items go where a block says.
+ (instancetype)customGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize itemProvider:(NSCollectionLayoutGroupCustomItemProvider)itemProvider NS_SWIFT_NAME(custom(layoutSize:itemProvider:));
/// A row divided equally among a number of copies of a child.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(horizontal(layoutSize:subitem:count:));
/// A column divided equally among a number of copies of a child.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(vertical(layoutSize:subitem:count:));
/// Views fastened to the group.
@property (nonatomic, copy) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems;
/// The space between one child and the next; fixed spacing of 0 by default.
@property (nonatomic, copy, nullable) NSCollectionLayoutSpacing *interItemSpacing;
/// What the group places: copies of the items it was made with.
@property (nonatomic, readonly) NSArray<NSCollectionLayoutItem *> *subitems;
/// A picture of the group in text, for looking at in a debugger.
- (NSString *)visualDescription;
/// How the group places its children, for the layouts of AppKit and UIKit:
/// 0 in a row, 1 in a column, 2 where its block says.
@property (nonatomic, readonly) NSInteger _compatArrangement;
/// The count the group was made with, or 0.
@property (nonatomic, readonly) NSInteger _compatCount;
/// What the count means: 0 nothing, 1 the group's length is divided equally
/// among that many children, 2 the child is repeated that many times.
@property (nonatomic, readonly) NSInteger _compatCountKind;
/// The block of a custom group, or nil.
@property (nonatomic, readonly, nullable) NSCollectionLayoutGroupCustomItemProvider _compatItemProvider;
@end

/// A length: in points, as a share of the container's width or height, or
/// an estimate.
@interface NSCollectionLayoutDimension : NSObject <NSCopying>
/// A share of the container's width.
+ (instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth NS_SWIFT_NAME(fractionalWidth(_:));
/// A share of the container's height.
+ (instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight NS_SWIFT_NAME(fractionalHeight(_:));
/// A number of points.
+ (instancetype)absoluteDimension:(CGFloat)absoluteDimension NS_SWIFT_NAME(absolute(_:));
/// A number of points the content may change.
+ (instancetype)estimatedDimension:(CGFloat)estimatedDimension NS_SWIFT_NAME(estimated(_:));
/// An estimate that siblings share, taking the largest of them.
+ (instancetype)uniformAcrossSiblingsWithEstimate:(CGFloat)estimatedDimension NS_SWIFT_NAME(uniformAcrossSiblings(estimate:));
/// Whether the length is a share of the width.
@property (nonatomic, readonly) BOOL isFractionalWidth;
/// Whether the length is a share of the height.
@property (nonatomic, readonly) BOOL isFractionalHeight;
/// Whether the length is in points.
@property (nonatomic, readonly) BOOL isAbsolute;
/// Whether the length is an estimate; one that siblings share is too.
@property (nonatomic, readonly) BOOL isEstimated;
/// Whether the length is an estimate that siblings share.
@property (nonatomic, readonly) BOOL isUniformAcrossSiblings;
/// The number the length was made with.
@property (nonatomic, readonly) CGFloat dimension;
@end

/// A width and a height, each a dimension.
@interface NSCollectionLayoutSize : NSObject <NSCopying>
/// A size of two dimensions.
+ (instancetype)sizeWithWidthDimension:(NSCollectionLayoutDimension *)width heightDimension:(NSCollectionLayoutDimension *)height;
/// The width.
@property (nonatomic, readonly) NSCollectionLayoutDimension *widthDimension;
/// The height.
@property (nonatomic, readonly) NSCollectionLayoutDimension *heightDimension;
@end

/// Space between items: exact, or at least so much and more when there is
/// room.
@interface NSCollectionLayoutSpacing : NSObject <NSCopying>
/// At least this much, sharing out the room left over.
+ (instancetype)flexibleSpacing:(CGFloat)flexibleSpacing NS_SWIFT_NAME(flexible(_:));
/// Exactly this much.
+ (instancetype)fixedSpacing:(CGFloat)fixedSpacing NS_SWIFT_NAME(fixed(_:));
/// The amount given.
@property (nonatomic, readonly) CGFloat spacing;
/// Whether the spacing may grow.
@property (nonatomic, readonly) BOOL isFlexibleSpacing NS_SWIFT_NAME(isFlexible);
/// Whether the spacing is exact.
@property (nonatomic, readonly) BOOL isFixedSpacing NS_SWIFT_NAME(isFixed);
@end

/// The space kept on each side of an item.
@interface NSCollectionLayoutEdgeSpacing : NSObject <NSCopying>
/// Spacing on four sides; a nil side keeps none.
+ (instancetype)spacingForLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom NS_SWIFT_NAME(init(leading:top:trailing:bottom:));
/// Before the leading edge.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *leading;
/// Above.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *top;
/// After the trailing edge.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *trailing;
/// Below.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *bottom;
@end

/// A view fastened to an item or group, such as a badge.
@interface NSCollectionLayoutSupplementaryItem : NSCollectionLayoutItem <NSCopying>
/// A view of a kind fastened to a point of its container.
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor;
/// A view of a kind whose own point meets a point of its container.
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(NSCollectionLayoutAnchor *)itemAnchor;
/// The order front to back; 1 by default, above the item.
@property (nonatomic) NSInteger zIndex;
/// The kind of view.
@property (nonatomic, readonly) NSString *elementKind;
/// The point of the container the view is fastened to; a boundary item has
/// none.
@property (nonatomic, readonly, nullable) NSCollectionLayoutAnchor *containerAnchor;
/// The point of the view that meets the container's, or nil.
@property (nonatomic, readonly, nullable) NSCollectionLayoutAnchor *itemAnchor;
@end

/// A header, footer or other view along an edge of a section or of the
/// whole layout.
@interface NSCollectionLayoutBoundarySupplementaryItem : NSCollectionLayoutSupplementaryItem <NSCopying>
/// A view of a kind at a place on the boundary, by the numbering of
/// NSRectAlignment.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSInteger)alignment;
/// A view of a kind at a place on the boundary, moved by an offset.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSInteger)alignment absoluteOffset:(CGPoint)absoluteOffset;
/// Whether the view makes its section longer instead of lying over it; YES
/// by default.
@property (nonatomic) BOOL extendsBoundary;
/// Whether the view stays in sight while its section scrolls; NO by default.
@property (nonatomic) BOOL pinToVisibleBounds;
/// The place on the boundary.
@property (nonatomic, readonly) NSInteger alignment;
/// How far the view is moved from its place.
@property (nonatomic, readonly) CGPoint offset;
@end

/// A view drawn behind a section.
@interface NSCollectionLayoutDecorationItem : NSCollectionLayoutItem <NSCopying>
/// A view of a kind that covers the whole section from behind.
+ (instancetype)backgroundDecorationItemWithElementKind:(NSString *)elementKind NS_SWIFT_NAME(background(elementKind:));
/// The order front to back; 0 by default.
@property (nonatomic) NSInteger zIndex;
/// The kind of view.
@property (nonatomic, readonly) NSString *elementKind;
@end

/// A point on a rectangle, named by edges and moved by an offset.
@interface NSCollectionLayoutAnchor : NSObject <NSCopying>
/// An anchor on edges, by the bits of NSDirectionalRectEdge.
+ (instancetype)layoutAnchorWithEdges:(NSUInteger)edges;
/// An anchor on edges, moved by points.
+ (instancetype)layoutAnchorWithEdges:(NSUInteger)edges absoluteOffset:(CGPoint)absoluteOffset;
/// An anchor on edges, moved by shares of the fastened view's size.
+ (instancetype)layoutAnchorWithEdges:(NSUInteger)edges fractionalOffset:(CGPoint)fractionalOffset;
/// The edges the point lies on.
@property (nonatomic, readonly) NSUInteger edges;
/// How far the point is moved.
@property (nonatomic, readonly) CGPoint offset;
/// Whether the offset is in points.
@property (nonatomic, readonly) BOOL isAbsoluteOffset;
/// Whether the offset is a share of the view's size.
@property (nonatomic, readonly) BOOL isFractionalOffset;
@end

NS_ASSUME_NONNULL_END
