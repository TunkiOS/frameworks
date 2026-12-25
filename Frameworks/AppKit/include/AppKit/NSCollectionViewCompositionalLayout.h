#import <Foundation/Foundation.h>
#import <AppKit/NSCollectionViewLayout.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCollectionLayoutSection;
@class NSCollectionLayoutGroupCustomItem;
@protocol NSCollectionLayoutEnvironment;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// The block a compositional layout asks for the description of each section.
typedef NSCollectionLayoutSection * _Nullable (^NSCollectionViewCompositionalLayoutSectionProvider)(NSInteger section, id<NSCollectionLayoutEnvironment>);
/// The block a custom group asks for the frames of its items.
typedef NSArray<NSCollectionLayoutGroupCustomItem *> * _Nonnull (^NSCollectionLayoutGroupCustomItemProvider)(id<NSCollectionLayoutEnvironment> layoutEnvironment);

/// Settings that apply to the whole of a compositional layout.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionViewCompositionalLayoutConfiguration : NSObject <NSCopying>
/// Whether the sections follow one another down or across; down by default.
@property NSCollectionViewScrollDirection scrollDirection API_UNAVAILABLE(macCatalyst);
/// The space left between one section and the next.
@property CGFloat interSectionSpacing API_UNAVAILABLE(macCatalyst);
/// Views along the edges of the whole layout, such as a global header.
@property (copy) NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *boundarySupplementaryItems API_UNAVAILABLE(macCatalyst);
@end

/// A layout assembled from sections, groups and items, each sized against the space it sits in.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionViewCompositionalLayout : NSCollectionViewLayout
/// Makes a layout in which every section looks like the one given.
- (instancetype)initWithSection:(NSCollectionLayoutSection *)section API_UNAVAILABLE(macCatalyst);
/// Makes a layout in which every section looks like the one given, with the settings given.
- (instancetype)initWithSection:(NSCollectionLayoutSection *)section configuration:(NSCollectionViewCompositionalLayoutConfiguration *)configuration API_UNAVAILABLE(macCatalyst);
/// Makes a layout that asks the block for each section's description.
- (instancetype)initWithSectionProvider:(NSCollectionViewCompositionalLayoutSectionProvider)sectionProvider API_UNAVAILABLE(macCatalyst);
/// Makes a layout that asks the block for each section's description, with the settings given.
- (instancetype)initWithSectionProvider:(NSCollectionViewCompositionalLayoutSectionProvider)sectionProvider configuration:(NSCollectionViewCompositionalLayoutConfiguration *)configuration API_UNAVAILABLE(macCatalyst);
/// The settings; setting them lays the content out again.
@property (copy) NSCollectionViewCompositionalLayoutConfiguration *configuration API_UNAVAILABLE(macCatalyst);
@end

/// One section of a compositional layout: a group repeated until the section's items are placed.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutSection : NSObject <NSCopying>
/// Makes a section that repeats the group.
+ (instancetype)sectionWithGroup:(NSCollectionLayoutGroup *)group NS_SWIFT_NAME(init(group:)) API_UNAVAILABLE(macCatalyst);
/// Space inside the section's edges.
@property NSDirectionalEdgeInsets contentInsets API_UNAVAILABLE(macCatalyst);
/// The space between one group and the next.
@property CGFloat interGroupSpacing API_UNAVAILABLE(macCatalyst);
/// Whether, and how, the groups run across the scrolling direction instead.
@property NSCollectionLayoutSectionOrthogonalScrollingBehavior orthogonalScrollingBehavior API_UNAVAILABLE(macCatalyst);
/// Headers, footers and other views along the section's edges.
@property (copy) NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *boundarySupplementaryItems API_UNAVAILABLE(macCatalyst);
/// Whether the edge views keep inside the content insets; yes by default.
@property BOOL supplementariesFollowContentInsets API_UNAVAILABLE(macCatalyst);
/// A block told which items show before they are drawn.
@property (copy, nullable) NSCollectionLayoutSectionVisibleItemsInvalidationHandler visibleItemsInvalidationHandler API_UNAVAILABLE(macCatalyst);
/// Views drawn behind the section.
@property (copy) NSArray<NSCollectionLayoutDecorationItem *> *decorationItems API_UNAVAILABLE(macCatalyst);
@end

/// One item of a compositional layout: its size, and the space inside and around it.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutItem : NSObject <NSCopying>
/// Makes an item of a size.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize API_UNAVAILABLE(macCatalyst);
/// Makes an item of a size with views fastened to it.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems API_UNAVAILABLE(macCatalyst);
/// Space inside the item's slot that the item does not cover.
@property NSDirectionalEdgeInsets contentInsets API_UNAVAILABLE(macCatalyst);
/// Space kept around the item's slot.
@property (copy, nullable) NSCollectionLayoutEdgeSpacing *edgeSpacing API_UNAVAILABLE(macCatalyst);
/// The item's size.
@property (readonly) NSCollectionLayoutSize *layoutSize API_UNAVAILABLE(macCatalyst);
/// The views fastened to the item.
@property (readonly) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems API_UNAVAILABLE(macCatalyst);
@end

/// The frame of one item of a custom group.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutGroupCustomItem : NSObject <NSCopying>
/// Makes an item at a frame in the group.
+ (instancetype)customItemWithFrame:(NSRect)frame API_UNAVAILABLE(macCatalyst);
/// Makes an item at a frame in the group, ordered front to back by the index.
+ (instancetype)customItemWithFrame:(NSRect)frame zIndex:(NSInteger)zIndex API_UNAVAILABLE(macCatalyst);
/// The frame in the group.
@property (readonly) NSRect frame API_UNAVAILABLE(macCatalyst);
/// The order front to back.
@property (readonly) NSInteger zIndex API_UNAVAILABLE(macCatalyst);
@end

/// Items, or smaller groups, placed across, down, or where a block says.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutGroup : NSCollectionLayoutItem <NSCopying>
/// Makes a group that puts the item side by side the number of times given.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(horizontal(layoutSize:subitem:count:)) API_UNAVAILABLE(macCatalyst);
/// Makes a group that puts the items side by side, in turn, while they fit.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems NS_SWIFT_NAME(horizontal(layoutSize:subitems:)) API_UNAVAILABLE(macCatalyst);
/// Makes a group that puts the item one below the other the number of times given.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(vertical(layoutSize:subitem:count:)) API_UNAVAILABLE(macCatalyst);
/// Makes a group that puts the items one below the other, in turn, while they fit.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems NS_SWIFT_NAME(vertical(layoutSize:subitems:)) API_UNAVAILABLE(macCatalyst);
/// Makes a group whose items go where the block says.
+ (instancetype)customGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize itemProvider:(NSCollectionLayoutGroupCustomItemProvider)itemProvider NS_SWIFT_NAME(custom(layoutSize:itemProvider:)) API_UNAVAILABLE(macCatalyst);
/// Views fastened to the group.
@property (copy) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems API_UNAVAILABLE(macCatalyst);
/// The space between one item of the group and the next.
@property (copy, nullable) NSCollectionLayoutSpacing *interItemSpacing API_UNAVAILABLE(macCatalyst);
/// What the group places.
@property (readonly) NSArray<NSCollectionLayoutItem *> *subitems API_UNAVAILABLE(macCatalyst);
/// A drawing of the group in text, for looking at in a debugger.
- (NSString *)visualDescription API_UNAVAILABLE(macCatalyst);
@end

/// A length: in points, as a share of the container's width or height, or an estimate.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutDimension : NSObject <NSCopying>
/// A share of the container's width.
+ (instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth NS_SWIFT_NAME(fractionalWidth(_:)) API_UNAVAILABLE(macCatalyst);
/// A share of the container's height.
+ (instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight NS_SWIFT_NAME(fractionalHeight(_:)) API_UNAVAILABLE(macCatalyst);
/// A number of points.
+ (instancetype)absoluteDimension:(CGFloat)absoluteDimension NS_SWIFT_NAME(absolute(_:)) API_UNAVAILABLE(macCatalyst);
/// A number of points the content may change.
+ (instancetype)estimatedDimension:(CGFloat)estimatedDimension NS_SWIFT_NAME(estimated(_:)) API_UNAVAILABLE(macCatalyst);
/// Whether the length is a share of the width.
@property (readonly) BOOL isFractionalWidth API_UNAVAILABLE(macCatalyst);
/// Whether the length is a share of the height.
@property (readonly) BOOL isFractionalHeight API_UNAVAILABLE(macCatalyst);
/// Whether the length is in points.
@property (readonly) BOOL isAbsolute API_UNAVAILABLE(macCatalyst);
/// Whether the length is an estimate.
@property (readonly) BOOL isEstimated API_UNAVAILABLE(macCatalyst);
/// The number the length was made with.
@property (readonly) CGFloat dimension API_UNAVAILABLE(macCatalyst);
@end

/// A width and a height, each a dimension.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutSize : NSObject <NSCopying>
/// Makes a size.
+ (instancetype)sizeWithWidthDimension:(NSCollectionLayoutDimension *)width heightDimension:(NSCollectionLayoutDimension *)height API_UNAVAILABLE(macCatalyst);
/// The width.
@property (readonly) NSCollectionLayoutDimension *widthDimension API_UNAVAILABLE(macCatalyst);
/// The height.
@property (readonly) NSCollectionLayoutDimension *heightDimension API_UNAVAILABLE(macCatalyst);
@end

/// Space between items: exact, or at least so much and more when there is room.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutSpacing : NSObject <NSCopying>
/// At least this much, sharing out the room left over.
+ (instancetype)flexibleSpacing:(CGFloat)flexibleSpacing NS_SWIFT_NAME(flexible(_:)) API_UNAVAILABLE(macCatalyst);
/// Exactly this much.
+ (instancetype)fixedSpacing:(CGFloat)fixedSpacing NS_SWIFT_NAME(fixed(_:)) API_UNAVAILABLE(macCatalyst);
/// The amount given.
@property (readonly) CGFloat spacing API_UNAVAILABLE(macCatalyst);
/// Whether the spacing may grow.
@property (readonly) BOOL isFlexibleSpacing NS_SWIFT_NAME(isFlexible) API_UNAVAILABLE(macCatalyst);
/// Whether the spacing is exact.
@property (readonly) BOOL isFixedSpacing NS_SWIFT_NAME(isFixed) API_UNAVAILABLE(macCatalyst);
@end

/// The space kept on each side of an item.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutEdgeSpacing : NSObject <NSCopying>
/// Makes edge spacing; a nil side keeps none.
+ (instancetype)spacingForLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom NS_SWIFT_NAME(init(leading:top:trailing:bottom:)) API_UNAVAILABLE(macCatalyst);
/// Before the leading edge.
@property (readonly, nullable) NSCollectionLayoutSpacing *leading API_UNAVAILABLE(macCatalyst);
/// Above.
@property (readonly, nullable) NSCollectionLayoutSpacing *top API_UNAVAILABLE(macCatalyst);
/// After the trailing edge.
@property (readonly, nullable) NSCollectionLayoutSpacing *trailing API_UNAVAILABLE(macCatalyst);
/// Below.
@property (readonly, nullable) NSCollectionLayoutSpacing *bottom API_UNAVAILABLE(macCatalyst);
@end

/// A view fastened to an item or group, such as a badge.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutSupplementaryItem : NSCollectionLayoutItem <NSCopying>
/// Makes a view of a kind fastened to a point of its container, inside the container's corner.
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor API_UNAVAILABLE(macCatalyst);
/// Makes a view of a kind whose own point meets a point of its container.
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(NSCollectionLayoutAnchor *)itemAnchor API_UNAVAILABLE(macCatalyst);
/// The order front to back; 1 by default, above the item.
@property NSInteger zIndex API_UNAVAILABLE(macCatalyst);
/// The kind of view.
@property (readonly) NSString *elementKind API_UNAVAILABLE(macCatalyst);
/// The point of the container the view is fastened to.
@property (readonly) NSCollectionLayoutAnchor *containerAnchor API_UNAVAILABLE(macCatalyst);
/// The point of the view that meets the container's.
@property (readonly, nullable) NSCollectionLayoutAnchor *itemAnchor API_UNAVAILABLE(macCatalyst);
@end

/// A header, footer or other view along an edge of a section or the whole layout.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutBoundarySupplementaryItem : NSCollectionLayoutSupplementaryItem <NSCopying>
/// Makes a view of a kind along the edges the alignment names.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment API_UNAVAILABLE(macCatalyst);
/// Makes a view of a kind along the edges the alignment names, moved by an offset.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment absoluteOffset:(NSPoint)absoluteOffset API_UNAVAILABLE(macCatalyst);
/// Whether the view makes its section longer instead of lying over it; yes by default.
@property BOOL extendsBoundary API_UNAVAILABLE(macCatalyst);
/// Whether the view stays in sight while its section scrolls.
@property BOOL pinToVisibleBounds API_UNAVAILABLE(macCatalyst);
/// The edges the view sits along.
@property (readonly) NSRectAlignment alignment API_UNAVAILABLE(macCatalyst);
/// How far the view is moved.
@property (readonly) NSPoint offset API_UNAVAILABLE(macCatalyst);
@end

/// A view drawn behind a section.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutDecorationItem : NSCollectionLayoutItem <NSCopying>
/// Makes a view of a kind that covers the whole section from behind.
+ (instancetype)backgroundDecorationItemWithElementKind:(NSString *)elementKind NS_SWIFT_NAME(background(elementKind:)) API_UNAVAILABLE(macCatalyst);
/// The order front to back; 0 by default.
@property NSInteger zIndex API_UNAVAILABLE(macCatalyst);
/// The kind of view.
@property (readonly) NSString *elementKind API_UNAVAILABLE(macCatalyst);
@end

/// A point on a rectangle, named by edges, moved by an offset.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionLayoutAnchor : NSObject <NSCopying>
/// Makes an anchor on the edges given.
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges API_UNAVAILABLE(macCatalyst);
/// Makes an anchor on the edges given, moved by points.
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges absoluteOffset:(NSPoint)absoluteOffset API_UNAVAILABLE(macCatalyst);
/// Makes an anchor on the edges given, moved by shares of the anchored view's size.
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges fractionalOffset:(NSPoint)fractionalOffset API_UNAVAILABLE(macCatalyst);
/// The edges the point lies on.
@property (readonly) NSDirectionalRectEdge edges API_UNAVAILABLE(macCatalyst);
/// How far the point is moved.
@property (readonly) NSPoint offset API_UNAVAILABLE(macCatalyst);
/// Whether the offset is in points.
@property (readonly) BOOL isAbsoluteOffset API_UNAVAILABLE(macCatalyst);
/// Whether the offset is a share of the view's size.
@property (readonly) BOOL isFractionalOffset API_UNAVAILABLE(macCatalyst);
@end

/// What the layout reads of a group, which CollectionViewCore implements.
@interface NSCollectionLayoutGroup (CollectionViewCoreArrangement)
/// How the group places its children: 0 in a row, 1 in a column, 2 where its block says.
@property (readonly) NSInteger _compatArrangement;
/// The count the group was made with, or 0.
@property (readonly) NSInteger _compatCount;
/// What the count means: 0 nothing, 1 an equal division among that many children, 2 that many repetitions.
@property (readonly) NSInteger _compatCountKind;
/// The block of a custom group, or nil.
@property (readonly, nullable) NSCollectionLayoutGroupCustomItemProvider _compatItemProvider;
@end

/// What the layout reads of a section, which CollectionViewCore implements.
@interface NSCollectionLayoutSection (CollectionViewCoreGroup)
/// The group the section repeats.
@property (readonly) NSCollectionLayoutGroup *_compatGroup;
@end

#endif

NS_ASSUME_NONNULL_END
