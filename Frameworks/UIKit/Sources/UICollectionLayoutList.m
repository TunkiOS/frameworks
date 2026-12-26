#import <UIKit/UICollectionLayoutList.h>
#import <objc/runtime.h>

// The class factories of list sections and layouts, which return the receiving class.
@implementation NSCollectionLayoutSection (UICollectionLayoutListSectionFactories)

+ (instancetype)sectionWithListConfiguration:(UICollectionLayoutListConfiguration *)configuration layoutEnvironment:(id<NSCollectionLayoutEnvironment>)layoutEnvironment {
    // One full-width row to a group, estimated at 44 points and measured from the cells.
    NSCollectionLayoutSize *row = [NSCollectionLayoutSize sizeWithWidthDimension:[NSCollectionLayoutDimension fractionalWidthDimension:1]
                                                                 heightDimension:[NSCollectionLayoutDimension estimatedDimension:44]];
    NSCollectionLayoutGroup *group = [NSCollectionLayoutGroup verticalGroupWithLayoutSize:row subitems:@[[NSCollectionLayoutItem itemWithLayoutSize:row]]];
    NSCollectionLayoutSection *made = [self sectionWithGroup:group];
    [made _compatApplyListConfiguration:configuration layoutEnvironment:layoutEnvironment];
    return made;
}

@end

@implementation UICollectionViewCompositionalLayout (UICollectionLayoutListSectionFactories)

+ (instancetype)layoutWithListConfiguration:(UICollectionLayoutListConfiguration *)configuration {
    UICollectionLayoutListConfiguration *list = [configuration copy];
    UICollectionViewCompositionalLayout *made = [[self alloc] initWithSectionProvider:^NSCollectionLayoutSection *(NSInteger section, id<NSCollectionLayoutEnvironment> environment) {
        return [NSCollectionLayoutSection sectionWithListConfiguration:list layoutEnvironment:environment];
    }];
    // Kept for the collection view's background (ListLayoutDecorations.swift).
    objc_setAssociatedObject(made, _cmd, list, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return made;
}

@end
