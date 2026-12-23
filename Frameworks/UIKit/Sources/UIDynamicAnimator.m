#import <UIKit/UIKit.h>

// The collection view additions of the dynamic animator. The animator for a
// layout keeps the layout as its coordinate space; the Swift body behind the
// private selector sets it.

NS_ASSUME_NONNULL_BEGIN

@interface UIDynamicAnimator (LayoutBodies)
- (instancetype)_compatInitWithLayout:(UICollectionViewLayout *)layout;
@end

@implementation UIDynamicAnimator (UICollectionViewAdditions)

- (instancetype)initWithCollectionViewLayout:(UICollectionViewLayout *)layout {
    return [self _compatInitWithLayout:layout];
}

static UICollectionViewLayoutAttributes *_Nullable UIDynamicAnimatorFindAttributes(UIDynamicAnimator *animator, UICollectionElementCategory category, NSString *_Nullable kind, NSIndexPath *indexPath) {
    for (UIDynamicBehavior *behavior in animator.behaviors) {
        NSMutableArray<UIDynamicBehavior *> *pending = [NSMutableArray arrayWithObject:behavior];
        while (pending.count > 0) {
            UIDynamicBehavior *next = pending.lastObject;
            [pending removeLastObject];
            [pending addObjectsFromArray:next.childBehaviors];
            NSArray *items = [next respondsToSelector:@selector(items)] ? [(id)next items] : @[];
            for (id item in items) {
                if (![item isKindOfClass:[UICollectionViewLayoutAttributes class]]) continue;
                UICollectionViewLayoutAttributes *attributes = item;
                if (attributes.representedElementCategory != category || ![attributes.indexPath isEqual:indexPath]) continue;
                if (kind != nil && ![attributes.representedElementKind isEqualToString:kind]) continue;
                return attributes;
            }
        }
    }
    return nil;
}

- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForCellAtIndexPath:(NSIndexPath *)indexPath {
    return UIDynamicAnimatorFindAttributes(self, UICollectionElementCategoryCell, nil, indexPath);
}

- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForSupplementaryViewOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    return UIDynamicAnimatorFindAttributes(self, UICollectionElementCategorySupplementaryView, kind, indexPath);
}

- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForDecorationViewOfKind:(NSString *)decorationViewKind atIndexPath:(NSIndexPath *)indexPath {
    return UIDynamicAnimatorFindAttributes(self, UICollectionElementCategoryDecorationView, decorationViewKind, indexPath);
}

@end

NS_ASSUME_NONNULL_END
