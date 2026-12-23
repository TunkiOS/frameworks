#import <UIKit/UICollectionLayoutList.h>

// The class factories of list sections and layouts, which return the receiving class.
@implementation NSCollectionLayoutSection (UICollectionLayoutListSectionFactories)

+ (instancetype)sectionWithListConfiguration:(UICollectionLayoutListConfiguration *)configuration layoutEnvironment:(id<NSCollectionLayoutEnvironment>)layoutEnvironment {
    NSCollectionLayoutSection *made = [[self alloc] init];
    [made _compatApplyListConfiguration:configuration layoutEnvironment:layoutEnvironment];
    return made;
}

@end

@implementation UICollectionViewCompositionalLayout (UICollectionLayoutListSectionFactories)

+ (instancetype)layoutWithListConfiguration:(UICollectionLayoutListConfiguration *)configuration {
    UICollectionLayoutListConfiguration *list = [configuration copy];
    return [[self alloc] initWithSectionProvider:^NSCollectionLayoutSection *(NSInteger section, id<NSCollectionLayoutEnvironment> environment) {
        return [NSCollectionLayoutSection sectionWithListConfiguration:list layoutEnvironment:environment];
    }];
}

@end
