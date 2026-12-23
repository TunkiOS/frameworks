#import <UIKit/UICollectionViewCompositionalLayout.h>

// The class factories make an instance of the class they are sent to, so they are written here; each
// gives the new object its values through a method the Swift implementation adds.

@implementation NSCollectionLayoutSection (NSCollectionLayoutSectionFactories)
+ (instancetype)sectionWithGroup:(NSCollectionLayoutGroup *)group {
    NSCollectionLayoutSection *made = [[self alloc] init];
    [made _compatConfigureWithGroup:group];
    return made;
}
@end

@implementation NSCollectionLayoutItem (NSCollectionLayoutItemFactories)
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize {
    return [self itemWithLayoutSize:layoutSize supplementaryItems:@[]];
}
+ (instancetype)itemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize supplementaryItems:(NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems {
    NSCollectionLayoutItem *made = [[self alloc] init];
    [made _compatConfigureWithLayoutSize:layoutSize supplementaryItems:[supplementaryItems copy]];
    return made;
}
@end

@implementation NSCollectionLayoutGroupCustomItem (NSCollectionLayoutGroupCustomItemFactories)
+ (instancetype)customItemWithFrame:(CGRect)frame {
    return [self customItemWithFrame:frame zIndex:0];
}
+ (instancetype)customItemWithFrame:(CGRect)frame zIndex:(NSInteger)zIndex {
    NSCollectionLayoutGroupCustomItem *made = [[self alloc] init];
    [made _compatConfigureWithFrame:frame zIndex:zIndex];
    return made;
}
@end

static id UIKitMakeGroup(Class cls, NSInteger arrangement, NSCollectionLayoutSize *size, NSArray *subitems, NSInteger count,
                         NSInteger countKind, NSCollectionLayoutGroupCustomItemProvider provider) {
    NSCollectionLayoutGroup *made = [[cls alloc] init];
    [made _compatConfigureWithLayoutSize:size supplementaryItems:@[]];
    [made _compatConfigureWithArrangement:arrangement subitems:[subitems copy] count:count countKind:countKind itemProvider:provider];
    return made;
}

@implementation NSCollectionLayoutGroup (NSCollectionLayoutGroupFactories)
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return UIKitMakeGroup(self, 0, layoutSize, @[subitem], count, 2, nil);
}
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems {
    return UIKitMakeGroup(self, 0, layoutSize, subitems, 0, 0, nil);
}
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize repeatingSubitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return UIKitMakeGroup(self, 1, layoutSize, @[subitem], count, 2, nil);
}
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitems:(NSArray<NSCollectionLayoutItem *> *)subitems {
    return UIKitMakeGroup(self, 1, layoutSize, subitems, 0, 0, nil);
}
+ (instancetype)customGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize itemProvider:(NSCollectionLayoutGroupCustomItemProvider)itemProvider {
    return UIKitMakeGroup(self, 2, layoutSize, @[], 0, 0, itemProvider);
}
+ (instancetype)horizontalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return UIKitMakeGroup(self, 0, layoutSize, @[subitem], count, 1, nil);
}
+ (instancetype)verticalGroupWithLayoutSize:(NSCollectionLayoutSize *)layoutSize subitem:(NSCollectionLayoutItem *)subitem count:(NSInteger)count {
    return UIKitMakeGroup(self, 1, layoutSize, @[subitem], count, 1, nil);
}
@end

static id UIKitMakeDimension(Class cls, NSInteger kind, CGFloat value) {
    NSCollectionLayoutDimension *made = [[cls alloc] init];
    [made _compatConfigureWithKind:kind value:value];
    return made;
}

@implementation NSCollectionLayoutDimension (NSCollectionLayoutDimensionFactories)
+ (instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth { return UIKitMakeDimension(self, 0, fractionalWidth); }
+ (instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight { return UIKitMakeDimension(self, 1, fractionalHeight); }
+ (instancetype)absoluteDimension:(CGFloat)absoluteDimension { return UIKitMakeDimension(self, 2, absoluteDimension); }
+ (instancetype)estimatedDimension:(CGFloat)estimatedDimension { return UIKitMakeDimension(self, 3, estimatedDimension); }
+ (instancetype)uniformAcrossSiblingsWithEstimate:(CGFloat)estimatedDimension { return UIKitMakeDimension(self, 4, estimatedDimension); }
@end

@implementation NSCollectionLayoutSize (NSCollectionLayoutSizeFactories)
+ (instancetype)sizeWithWidthDimension:(NSCollectionLayoutDimension *)width heightDimension:(NSCollectionLayoutDimension *)height {
    NSCollectionLayoutSize *made = [[self alloc] init];
    [made _compatConfigureWithWidth:width height:height];
    return made;
}
@end

@implementation NSCollectionLayoutSpacing (NSCollectionLayoutSpacingFactories)
+ (instancetype)flexibleSpacing:(CGFloat)flexibleSpacing {
    NSCollectionLayoutSpacing *made = [[self alloc] init];
    [made _compatConfigureWithSpacing:flexibleSpacing flexible:YES];
    return made;
}
+ (instancetype)fixedSpacing:(CGFloat)fixedSpacing {
    NSCollectionLayoutSpacing *made = [[self alloc] init];
    [made _compatConfigureWithSpacing:fixedSpacing flexible:NO];
    return made;
}
@end

@implementation NSCollectionLayoutEdgeSpacing (NSCollectionLayoutEdgeSpacingFactories)
+ (instancetype)spacingForLeading:(NSCollectionLayoutSpacing *)leading top:(NSCollectionLayoutSpacing *)top trailing:(NSCollectionLayoutSpacing *)trailing bottom:(NSCollectionLayoutSpacing *)bottom {
    NSCollectionLayoutEdgeSpacing *made = [[self alloc] init];
    [made _compatConfigureWithLeading:leading top:top trailing:trailing bottom:bottom];
    return made;
}
@end

@implementation NSCollectionLayoutSupplementaryItem (NSCollectionLayoutSupplementaryItemFactories)
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor {
    NSCollectionLayoutSupplementaryItem *made = [[self alloc] init];
    [made _compatConfigureWithLayoutSize:layoutSize supplementaryItems:@[]];
    [made _compatConfigureWithElementKind:elementKind containerAnchor:containerAnchor itemAnchor:nil];
    return made;
}
+ (instancetype)supplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind containerAnchor:(NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(NSCollectionLayoutAnchor *)itemAnchor {
    NSCollectionLayoutSupplementaryItem *made = [[self alloc] init];
    [made _compatConfigureWithLayoutSize:layoutSize supplementaryItems:@[]];
    [made _compatConfigureWithElementKind:elementKind containerAnchor:containerAnchor itemAnchor:itemAnchor];
    return made;
}
@end

@implementation NSCollectionLayoutBoundarySupplementaryItem (NSCollectionLayoutBoundarySupplementaryItemFactories)
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment {
    return [self boundarySupplementaryItemWithLayoutSize:layoutSize elementKind:elementKind alignment:alignment absoluteOffset:CGPointZero];
}
+ (instancetype)boundarySupplementaryItemWithLayoutSize:(NSCollectionLayoutSize *)layoutSize elementKind:(NSString *)elementKind alignment:(NSRectAlignment)alignment absoluteOffset:(CGPoint)absoluteOffset {
    NSCollectionLayoutBoundarySupplementaryItem *made = [[self alloc] init];
    [made _compatConfigureWithLayoutSize:layoutSize supplementaryItems:@[]];
    [made _compatConfigureWithElementKind:elementKind containerAnchor:nil itemAnchor:nil];
    [made _compatConfigureWithAlignment:alignment offset:absoluteOffset];
    return made;
}
@end

@implementation NSCollectionLayoutDecorationItem (NSCollectionLayoutDecorationItemFactories)
+ (instancetype)backgroundDecorationItemWithElementKind:(NSString *)elementKind {
    NSCollectionLayoutDecorationItem *made = [[self alloc] init];
    NSCollectionLayoutSize *size = [NSCollectionLayoutSize sizeWithWidthDimension:[NSCollectionLayoutDimension fractionalWidthDimension:1]
                                                                  heightDimension:[NSCollectionLayoutDimension fractionalHeightDimension:1]];
    [made _compatConfigureWithLayoutSize:size supplementaryItems:@[]];
    [made _compatConfigureWithElementKind:elementKind];
    return made;
}
@end

static id UIKitMakeAnchor(Class cls, NSDirectionalRectEdge edges, CGPoint offset, BOOL fractional) {
    NSCollectionLayoutAnchor *made = [[cls alloc] init];
    [made _compatConfigureWithEdges:edges offset:offset fractional:fractional];
    return made;
}

@implementation NSCollectionLayoutAnchor (NSCollectionLayoutAnchorFactories)
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges { return UIKitMakeAnchor(self, edges, CGPointZero, NO); }
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges absoluteOffset:(CGPoint)absoluteOffset { return UIKitMakeAnchor(self, edges, absoluteOffset, NO); }
+ (instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges fractionalOffset:(CGPoint)fractionalOffset { return UIKitMakeAnchor(self, edges, fractionalOffset, YES); }
@end

const UICollectionLayoutSectionOrthogonalScrollingDecelerationRate UICollectionLayoutSectionOrthogonalScrollingDecelerationRateAutomatic = -1;
const UICollectionLayoutSectionOrthogonalScrollingDecelerationRate UICollectionLayoutSectionOrthogonalScrollingDecelerationRateNormal = 0.998;
const UICollectionLayoutSectionOrthogonalScrollingDecelerationRate UICollectionLayoutSectionOrthogonalScrollingDecelerationRateFast = 0.99;
