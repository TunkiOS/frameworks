#import <UIKit/UICollectionViewLayout.h>
#import <UIKit/UICollectionViewFlowLayout.h>

NS_ASSUME_NONNULL_BEGIN

// The factories are written in Objective-C so that they make an instance of the class they are sent to.
// The element's category and kind are set through a method the Swift implementation adds.

@interface UICollectionViewLayoutAttributes ()
- (void)_describeElementOfCategory:(UICollectionElementCategory)category kind:(nullable NSString *)kind;
@end

@implementation UICollectionViewLayoutAttributes (UICollectionViewLayoutAttributesFactories)

+ (instancetype)layoutAttributesForCellWithIndexPath:(NSIndexPath *)indexPath {
    UICollectionViewLayoutAttributes *made = [[self alloc] init];
    made.indexPath = indexPath;
    return made;
}

+ (instancetype)layoutAttributesForSupplementaryViewOfKind:(NSString *)elementKind withIndexPath:(NSIndexPath *)indexPath {
    UICollectionViewLayoutAttributes *made = [[self alloc] init];
    made.indexPath = indexPath;
    [made _describeElementOfCategory:UICollectionElementCategorySupplementaryView kind:elementKind];
    return made;
}

+ (instancetype)layoutAttributesForDecorationViewOfKind:(NSString *)decorationViewKind withIndexPath:(NSIndexPath *)indexPath {
    UICollectionViewLayoutAttributes *made = [[self alloc] init];
    made.indexPath = indexPath;
    [made _describeElementOfCategory:UICollectionElementCategoryDecorationView kind:decorationViewKind];
    return made;
}

@end

NS_ASSUME_NONNULL_END

const CGFloat UICollectionViewLayoutAutomaticDimension = CGFLOAT_MAX;
NSString *const UICollectionElementKindSectionHeader = @"UICollectionElementKindSectionHeader";
NSString *const UICollectionElementKindSectionFooter = @"UICollectionElementKindSectionFooter";
const CGSize UICollectionViewFlowLayoutAutomaticSize = {CGFLOAT_MAX, CGFLOAT_MAX};
