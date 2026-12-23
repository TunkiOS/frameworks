#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UICollectionViewLayout.h>
#import <UIKit/UITraitCollection.h>

NS_ASSUME_NONNULL_BEGIN

@class NSCollectionLayoutSection, NSCollectionLayoutGroup, NSCollectionLayoutItem, NSCollectionLayoutSupplementaryItem;
@class NSCollectionLayoutBoundarySupplementaryItem, NSCollectionLayoutDecorationItem, NSCollectionLayoutSize;
@class NSCollectionLayoutDimension, NSCollectionLayoutSpacing, NSCollectionLayoutEdgeSpacing, NSCollectionLayoutAnchor;
@class NSCollectionLayoutGroupCustomItem;
@protocol NSCollectionLayoutEnvironment, NSCollectionLayoutContainer, NSCollectionLayoutVisibleItem;

/// A place on a rectangle: an edge, a corner or none.
typedef NS_ENUM(NSInteger, NSRectAlignment) {
    /// No place.
    NSRectAlignmentNone = 0,
    /// The middle of the top edge.
    NSRectAlignmentTop,
    /// The top leading corner.
    NSRectAlignmentTopLeading,
    /// The middle of the leading edge.
    NSRectAlignmentLeading,
    /// The bottom leading corner.
    NSRectAlignmentBottomLeading,
    /// The middle of the bottom edge.
    NSRectAlignmentBottom,
    /// The bottom trailing corner.
    NSRectAlignmentBottomTrailing,
    /// The middle of the trailing edge.
    NSRectAlignmentTrailing,
    /// The top trailing corner.
    NSRectAlignmentTopTrailing,
} API_AVAILABLE(ios(13.0), watchos(6.0));

/// Which insets of the collection view a section's content insets are measured from.
typedef NS_ENUM(NSInteger, UIContentInsetsReference) {
    /// The system's choice.
    UIContentInsetsReferenceAutomatic,
    /// No insets but the content insets.
    UIContentInsetsReferenceNone,
    /// The safe area.
    UIContentInsetsReferenceSafeArea,
    /// The layout margins.
    UIContentInsetsReferenceLayoutMargins,
    /// The readable content guide.
    UIContentInsetsReferenceReadableContent,
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);

/// The settings of a compositional layout as a whole.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewCompositionalLayoutConfiguration : NSObject <NSCopying>
/// Which way the layout scrolls; vertical by default.
@property (nonatomic) UICollectionViewScrollDirection scrollDirection;
/// The space between sections; 0 by default.
@property (nonatomic) CGFloat interSectionSpacing;
/// Headers and footers of the whole layout.
@property (nonatomic, copy) NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *boundarySupplementaryItems;
/// Which insets sections are measured from; the safe area by default.
@property (nonatomic) UIContentInsetsReference contentInsetsReference API_AVAILABLE(ios(14.0), tvos(14.0));
@end

/// The block a compositional layout asks for each section's description.
typedef NSCollectionLayoutSection * _Nullable (^UICollectionViewCompositionalLayoutSectionProvider)(NSInteger sectionIndex, id<NSCollectionLayoutEnvironment> layoutEnvironment) API_UNAVAILABLE(watchos);

/// A layout made of sections of groups of items, described by the classes below.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewCompositionalLayout : UICollectionViewLayout
/// A layout whose every section has one description.
- (instancetype)initWithSection:(NSCollectionLayoutSection *)section;
/// A layout whose every section has one description, with settings.
- (instancetype)initWithSection:(NSCollectionLayoutSection *)section configuration:(UICollectionViewCompositionalLayoutConfiguration *)configuration;
/// A layout that asks a block for each section's description.
- (instancetype)initWithSectionProvider:(UICollectionViewCompositionalLayoutSectionProvider)sectionProvider;
/// A layout that asks a block for each section's description, with settings.
- (instancetype)initWithSectionProvider:(UICollectionViewCompositionalLayoutSectionProvider)sectionProvider configuration:(UICollectionViewCompositionalLayoutConfiguration *)configuration;
/// The layout's settings; setting them lays the collection view out again.
@property (nonatomic, copy) UICollectionViewCompositionalLayoutConfiguration *configuration;
@end

/// How a section scrolls across the layout's direction.
typedef NS_ENUM(NSInteger, UICollectionLayoutSectionOrthogonalScrollingBehavior) {
    /// It does not: groups follow each other in the layout's direction.
    UICollectionLayoutSectionOrthogonalScrollingBehaviorNone,
    /// Freely.
    UICollectionLayoutSectionOrthogonalScrollingBehaviorContinuous,
    /// Freely, stopping at a group's leading edge.
    UICollectionLayoutSectionOrthogonalScrollingBehaviorContinuousGroupLeadingBoundary,
    /// A page, the section's width, at a time.
    UICollectionLayoutSectionOrthogonalScrollingBehaviorPaging,
    /// A group at a time.
    UICollectionLayoutSectionOrthogonalScrollingBehaviorGroupPaging,
    /// A group at a time, centering the group.
    UICollectionLayoutSectionOrthogonalScrollingBehaviorGroupPagingCentered,
} API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

/// The block a section calls with its visible items each time they are laid out.
typedef void (^NSCollectionLayoutSectionVisibleItemsInvalidationHandler)(NSArray<id<NSCollectionLayoutVisibleItem>> *visibleItems, CGPoint contentOffset, id<NSCollectionLayoutEnvironment> layoutEnvironment) API_UNAVAILABLE(watchos);

/// How fast a section that scrolls across slows down.
typedef CGFloat UICollectionLayoutSectionOrthogonalScrollingDecelerationRate NS_TYPED_ENUM API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UICollectionLayoutSectionOrthogonalScrollingProperties.DecelerationRate);
/// The rate the scrolling behavior implies.
extern const UICollectionLayoutSectionOrthogonalScrollingDecelerationRate UICollectionLayoutSectionOrthogonalScrollingDecelerationRateAutomatic API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// A scroll view's normal rate.
extern const UICollectionLayoutSectionOrthogonalScrollingDecelerationRate UICollectionLayoutSectionOrthogonalScrollingDecelerationRateNormal API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// A scroll view's fast rate.
extern const UICollectionLayoutSectionOrthogonalScrollingDecelerationRate UICollectionLayoutSectionOrthogonalScrollingDecelerationRateFast API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);

/// Whether a section that scrolls across bounces at its ends.
typedef NS_ENUM(NSInteger, UICollectionLayoutSectionOrthogonalScrollingBounce) {
    /// When its content is longer than the section.
    UICollectionLayoutSectionOrthogonalScrollingBounceAutomatic,
    /// Always.
    UICollectionLayoutSectionOrthogonalScrollingBounceAlways,
    /// Never.
    UICollectionLayoutSectionOrthogonalScrollingBounceNever
} API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UICollectionLayoutSectionOrthogonalScrollingProperties.Bounce);

/// How a section that scrolls across the layout's direction scrolls.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionLayoutSectionOrthogonalScrollingProperties : NSObject <NSCopying>
/// How fast it slows down; automatic by default.
@property (nonatomic) UICollectionLayoutSectionOrthogonalScrollingDecelerationRate decelerationRate;
/// Whether it bounces; automatic by default.
@property (nonatomic) UICollectionLayoutSectionOrthogonalScrollingBounce bounce;
@end

/// The description of a section: its group, repeated for its items, with insets, spacing and
/// supplementary views.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutSection : NSObject <NSCopying>
/// The insets around the section's groups.
@property (nonatomic) NSDirectionalEdgeInsets contentInsets;
/// The space between groups; 0 by default.
@property (nonatomic) CGFloat interGroupSpacing;
/// Which insets of the collection view the content insets are measured from.
@property (nonatomic) UIContentInsetsReference contentInsetsReference API_AVAILABLE(ios(14.0), tvos(14.0));
/// Which insets the section's boundary items are measured from.
@property (nonatomic) UIContentInsetsReference supplementaryContentInsetsReference API_AVAILABLE(ios(16.0), tvos(16.0));
/// How the section scrolls across the layout's direction; not at all by default.
@property (nonatomic) UICollectionLayoutSectionOrthogonalScrollingBehavior orthogonalScrollingBehavior;
/// How the section scrolls when it scrolls across.
@property (nonatomic, readonly) UICollectionLayoutSectionOrthogonalScrollingProperties *orthogonalScrollingProperties API_AVAILABLE(ios(17.0), tvos(17.0));
/// The section's headers and footers.
@property (nonatomic, copy) NSArray<NSCollectionLayoutBoundarySupplementaryItem *> *boundarySupplementaryItems;
/// A block called with the visible items as the section is laid out.
@property (nonatomic, copy, nullable) NSCollectionLayoutSectionVisibleItemsInvalidationHandler visibleItemsInvalidationHandler;
/// The views behind the section.
@property (nonatomic, copy) NSArray<NSCollectionLayoutDecorationItem *> *decorationItems;
/// Whether the boundary items follow the content insets; YES by default.
@property (nonatomic) BOOL supplementariesFollowContentInsets API_DEPRECATED_WITH_REPLACEMENT("supplementaryContentInsetsReference", ios(13.0, 16.0), tvos(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Gives a new section its group; the class factory calls it.
- (void)_compatConfigureWithGroup:(NSCollectionLayoutGroup *)group NS_SWIFT_NAME(_compatConfigure(group:));
@end

@interface NSCollectionLayoutSection (NSCollectionLayoutSectionFactories)
/// A section that repeats a group.
+ (instancetype)sectionWithGroup:(NSCollectionLayoutGroup *)group NS_SWIFT_NAME(init(group:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// The description of an item: one cell, of a size, with insets and supplementary views.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutItem : NSObject <NSCopying>
/// The insets of the cell inside the item's space.
@property (nonatomic) NSDirectionalEdgeInsets contentInsets;
/// The spacing around the item in its group.
@property (nonatomic, copy, nullable) NSCollectionLayoutEdgeSpacing *edgeSpacing;
/// The item's size.
@property (nonatomic, readonly) NSCollectionLayoutSize *layoutSize;
/// The supplementary views fastened to the item.
@property (nonatomic, readonly) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems;
/// Gives a new item its size and supplementary items; the class factories call it.
- (void)_compatConfigureWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems NS_SWIFT_NAME(_compatConfigure(layoutSize:supplementaryItems:));
@end

@interface NSCollectionLayoutItem (NSCollectionLayoutItemFactories)
/// An item of a size.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An item of a size with supplementary views.
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// The frame of one item of a custom group.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutGroupCustomItem : NSObject <NSCopying>
/// The frame, in the group's space.
@property (nonatomic, readonly) CGRect frame;
/// The item's place among overlapping elements.
@property (nonatomic, readonly) NSInteger zIndex;
/// Gives a new custom item its frame and depth; the class factories call it.
- (void)_compatConfigureWithFrame:(CGRect)frame zIndex:(NSInteger)zIndex NS_SWIFT_NAME(_compatConfigure(frame:zIndex:));
@end

@interface NSCollectionLayoutGroupCustomItem (NSCollectionLayoutGroupCustomItemFactories)
/// A custom item with a frame.
+ (instancetype)customItemWithFrame:(CGRect)frame API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A custom item with a frame and depth.
+ (instancetype)customItemWithFrame:(CGRect)frame zIndex:(NSInteger)zIndex API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// The block a custom group asks for its items' frames.
typedef NSArray<NSCollectionLayoutGroupCustomItem *> * _Nonnull (^NSCollectionLayoutGroupCustomItemProvider)(id<NSCollectionLayoutEnvironment> layoutEnvironment) API_UNAVAILABLE(watchos);

/// The description of a group: items or groups in a row, a column, or at frames a block gives.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutGroup : NSCollectionLayoutItem <NSCopying>
/// The supplementary views fastened to the group.
@property (nonatomic, copy) NSArray<NSCollectionLayoutSupplementaryItem *> *supplementaryItems;
/// The space between the group's children.
@property (nonatomic, copy, nullable) NSCollectionLayoutSpacing *interItemSpacing;
/// The group's children.
@property (nonatomic, readonly) NSArray<NSCollectionLayoutItem *> *subitems;
/// A text picture of the group's layout, for debugging.
- (NSString *)visualDescription;
/// Gives a new group its arrangement (0 row, 1 column, 2 custom), children, a count and the way the
/// count is used (0 none, 1 equal division, 2 repetition), and a custom group's block; the class
/// factories call it.
- (void)_compatConfigureWithArrangement:(NSInteger)arrangement subitems:(NSArray<NSCollectionLayoutItem *> *)subitems count:(NSInteger)count countKind:(NSInteger)countKind itemProvider:(nullable NSCollectionLayoutGroupCustomItemProvider)itemProvider NS_SWIFT_NAME(_compatConfigure(arrangement:subitems:count:countKind:itemProvider:));
@end

@interface NSCollectionLayoutGroup (NSCollectionLayoutGroupFactories)
/// A row that repeats a child a number of times.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(horizontal(layoutSize:repeatingSubitem:count:)) API_AVAILABLE(ios(16.0), tvos(16.0));
/// A row of children, repeated as many times as fit.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems NS_SWIFT_NAME(horizontal(layoutSize:subitems:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A column that repeats a child a number of times.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(vertical(layoutSize:repeatingSubitem:count:)) API_AVAILABLE(ios(16.0), tvos(16.0));
/// A column of children, repeated as many times as fit.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems NS_SWIFT_NAME(vertical(layoutSize:subitems:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A group whose items' frames a block gives.
+ (instancetype)customGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize itemProvider:(NSCollectionLayoutGroupCustomItemProvider)itemProvider NS_SWIFT_NAME(custom(layoutSize:itemProvider:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A row divided equally among a number of copies of a child.
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(horizontal(layoutSize:subitem:count:)) API_DEPRECATED_WITH_REPLACEMENT("+horizontalGroupWithLayoutSize:repeatingSubitem:count:", ios(13.0, 16.0), tvos(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// A column divided equally among a number of copies of a child.
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count NS_SWIFT_NAME(vertical(layoutSize:subitem:count:)) API_DEPRECATED_WITH_REPLACEMENT("+verticalGroupWithLayoutSize:repeatingSubitem:count:", ios(13.0, 16.0), tvos(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
@end

/// A length: absolute, a fraction of the container's width or height, or an estimate.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutDimension : NSObject <NSCopying>
/// Whether the length is a fraction of the container's width.
@property (nonatomic, readonly) BOOL isFractionalWidth;
/// Whether the length is a fraction of the container's height.
@property (nonatomic, readonly) BOOL isFractionalHeight;
/// Whether the length is in points.
@property (nonatomic, readonly) BOOL isAbsolute;
/// Whether the length is an estimate the measured size replaces.
@property (nonatomic, readonly) BOOL isEstimated;
/// Whether the length is an estimate that siblings share, the largest of them.
@property (nonatomic, readonly) BOOL isUniformAcrossSiblings API_AVAILABLE(ios(17.0), tvos(17.0));
/// The fraction or the points.
@property (nonatomic, readonly) CGFloat dimension;
/// Gives a new dimension its kind (0 fractional width, 1 fractional height, 2 absolute, 3 estimated,
/// 4 uniform) and value; the class factories call it.
- (void)_compatConfigureWithKind:(NSInteger)kind value:(CGFloat)value NS_SWIFT_NAME(_compatConfigure(kind:value:));
@end

@interface NSCollectionLayoutDimension (NSCollectionLayoutDimensionFactories)
/// A fraction of the container's width.
+ (instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth NS_SWIFT_NAME(fractionalWidth(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A fraction of the container's height.
+ (instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight NS_SWIFT_NAME(fractionalHeight(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A length in points.
+ (instancetype)absoluteDimension:(CGFloat)absoluteDimension NS_SWIFT_NAME(absolute(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An estimate the measured size replaces.
+ (instancetype)estimatedDimension:(CGFloat)estimatedDimension NS_SWIFT_NAME(estimated(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An estimate siblings share.
+ (instancetype)uniformAcrossSiblingsWithEstimate:(CGFloat)estimatedDimension NS_SWIFT_NAME(uniformAcrossSiblings(estimate:)) API_AVAILABLE(ios(17.0), tvos(17.0));
@end

/// A width and a height.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutSize : NSObject <NSCopying>
/// The width.
@property (nonatomic, readonly) NSCollectionLayoutDimension *widthDimension;
/// The height.
@property (nonatomic, readonly) NSCollectionLayoutDimension *heightDimension;
/// Gives a new size its dimensions; the class factory calls it.
- (void)_compatConfigureWithWidth:(NSCollectionLayoutDimension *)width height:(NSCollectionLayoutDimension *)height NS_SWIFT_NAME(_compatConfigure(width:height:));
@end

@interface NSCollectionLayoutSize (NSCollectionLayoutSizeFactories)
/// A size of two dimensions.
+ (instancetype)sizeWithWidthDimension:(NSCollectionLayoutDimension *)width heightDimension:(NSCollectionLayoutDimension *)height API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// Spacing of so many points, or at least so many.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutSpacing : NSObject <NSCopying>
/// The points.
@property (nonatomic, readonly) CGFloat spacing;
/// Whether the spacing is a least, sharing what is left over.
@property (nonatomic, readonly) BOOL isFlexibleSpacing NS_SWIFT_NAME(isFlexible);
/// Whether the spacing is exact.
@property (nonatomic, readonly) BOOL isFixedSpacing NS_SWIFT_NAME(isFixed);
/// Gives a new spacing its points and kind; the class factories call it.
- (void)_compatConfigureWithSpacing:(CGFloat)spacing flexible:(BOOL)flexible NS_SWIFT_NAME(_compatConfigure(spacing:flexible:));
@end

@interface NSCollectionLayoutSpacing (NSCollectionLayoutSpacingFactories)
/// At least so many points.
+ (instancetype)flexibleSpacing:(CGFloat)flexibleSpacing NS_SWIFT_NAME(flexible(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Exactly so many points.
+ (instancetype)fixedSpacing:(CGFloat)fixedSpacing NS_SWIFT_NAME(fixed(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// Spacing on an item's four sides.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutEdgeSpacing : NSObject <NSCopying>
/// Before the item along a row.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *leading;
/// Above the item.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *top;
/// After the item along a row.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *trailing;
/// Below the item.
@property (nonatomic, readonly, nullable) NSCollectionLayoutSpacing *bottom;
/// Gives new edge spacing its sides; the class factory calls it.
- (void)_compatConfigureWithLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom NS_SWIFT_NAME(_compatConfigure(leading:top:trailing:bottom:));
@end

@interface NSCollectionLayoutEdgeSpacing (NSCollectionLayoutEdgeSpacingFactories)
/// Spacing on four sides, any of them nil.
+ (instancetype)spacingForLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom NS_SWIFT_NAME(init(leading:top:trailing:bottom:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// A supplementary view fastened to an item or a group by an anchor.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutSupplementaryItem : NSCollectionLayoutItem <NSCopying>
/// The view's place among overlapping elements; 1 by default.
@property (nonatomic) NSInteger zIndex;
/// The view's kind.
@property (nonatomic, readonly) NSString *elementKind;
/// The point of the item the view is fastened to.
@property (nonatomic, readonly) NSCollectionLayoutAnchor *containerAnchor;
/// The point of the view that is fastened; the container anchor's edges when nil.
@property (nonatomic, readonly, nullable) NSCollectionLayoutAnchor *itemAnchor;
/// Gives a new supplementary item its kind and anchors; the class factories call it.
- (void)_compatConfigureWithElementKind:(NSString *)elementKind containerAnchor:(nullable NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(nullable NSCollectionLayoutAnchor *)itemAnchor NS_SWIFT_NAME(_compatConfigure(elementKind:containerAnchor:itemAnchor:));
@end

@interface NSCollectionLayoutSupplementaryItem (NSCollectionLayoutSupplementaryItemFactories)
/// A view of a size and kind at an anchor.
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A view of a size and kind, with its own anchor point at the container's.
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(NSCollectionLayoutAnchor *)itemAnchor API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// A header, footer or other view along an edge of a section or the layout.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutBoundarySupplementaryItem : NSCollectionLayoutSupplementaryItem <NSCopying>
/// Whether the view moves the content after it; YES by default.
@property (nonatomic) BOOL extendsBoundary;
/// Whether the view stays in sight while its section is; NO by default.
@property (nonatomic) BOOL pinToVisibleBounds;
/// The edge or corner the view is on.
@property (nonatomic, readonly) NSRectAlignment alignment;
/// The view's offset from its place.
@property (nonatomic, readonly) CGPoint offset;
/// Gives a new boundary item its alignment and offset; the class factories call it.
- (void)_compatConfigureWithAlignment:(NSRectAlignment)alignment offset:(CGPoint)offset NS_SWIFT_NAME(_compatConfigure(alignment:offset:));
@end

@interface NSCollectionLayoutBoundarySupplementaryItem (NSCollectionLayoutBoundarySupplementaryItemFactories)
/// A view of a size and kind on an edge or corner.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A view of a size and kind on an edge or corner, moved by an offset.
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment absoluteOffset:(CGPoint)absoluteOffset API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// A view behind a section.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutDecorationItem : NSCollectionLayoutItem <NSCopying>
/// The view's place among overlapping elements; 0 by default, with the section's cells raised to 1.
@property (nonatomic) NSInteger zIndex;
/// The view's kind.
@property (nonatomic, readonly) NSString *elementKind;
/// Gives a new decoration item its kind; the class factory calls it.
- (void)_compatConfigureWithElementKind:(NSString *)elementKind NS_SWIFT_NAME(_compatConfigure(elementKind:));
@end

@interface NSCollectionLayoutDecorationItem (NSCollectionLayoutDecorationItemFactories)
/// A view that fills the section's frame.
+ (instancetype)backgroundDecorationItemWithElementKind:(NSString *)elementKind NS_SWIFT_NAME(background(elementKind:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// A point of a rectangle: edges, with an offset in points or as a fraction of the fastened view.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface NSCollectionLayoutAnchor : NSObject <NSCopying>
/// The edges; an axis whose edges are both or neither named is its middle.
@property (nonatomic, readonly) NSDirectionalRectEdge edges;
/// The offset.
@property (nonatomic, readonly) CGPoint offset;
/// Whether the offset is in points.
@property (nonatomic, readonly) BOOL isAbsoluteOffset;
/// Whether the offset is a fraction of the fastened view's size.
@property (nonatomic, readonly) BOOL isFractionalOffset;
/// Gives a new anchor its edges and offset; the class factories call it.
- (void)_compatConfigureWithEdges:(NSDirectionalRectEdge)edges offset:(CGPoint)offset fractional:(BOOL)fractional NS_SWIFT_NAME(_compatConfigure(edges:offset:fractional:));
@end

@interface NSCollectionLayoutAnchor (NSCollectionLayoutAnchorFactories)
/// An anchor at edges.
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An anchor at edges, moved by points.
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges absoluteOffset:(CGPoint)absoluteOffset API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An anchor at edges, moved by a fraction of the fastened view's size.
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges fractionalOffset:(CGPoint)fractionalOffset API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// The space a section or group is laid out in.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol NSCollectionLayoutContainer <NSObject>
/// The container's size, before its insets.
@property (nonatomic, readonly) CGSize contentSize;
/// The container's size inside its insets.
@property (nonatomic, readonly) CGSize effectiveContentSize;
/// The container's insets.
@property (nonatomic, readonly) NSDirectionalEdgeInsets contentInsets;
/// The container's insets as points.
@property (nonatomic, readonly) NSDirectionalEdgeInsets effectiveContentInsets;
@end

/// What a section provider or custom group is told about where it is laid out.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol NSCollectionLayoutEnvironment <NSObject>
/// The space being laid out.
@property (nonatomic, readonly) id<NSCollectionLayoutContainer> container;
/// The collection view's traits.
@property (nonatomic, readonly) UITraitCollection *traitCollection;
@end

NS_ASSUME_NONNULL_END
