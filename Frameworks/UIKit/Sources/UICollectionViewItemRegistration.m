#import <UIKit/UICollectionViewItemRegistration.h>

// The class factories, which return the receiving class.
@implementation UICollectionViewCellRegistration (UICollectionViewItemRegistrationFactories)

+ (instancetype)registrationWithCellClass:(Class)cellClass configurationHandler:(UICollectionViewCellRegistrationConfigurationHandler)configurationHandler {
    UICollectionViewCellRegistration *made = [[self alloc] init];
    [made _compatSetCellClass:cellClass nib:nil handler:configurationHandler];
    return made;
}

+ (instancetype)registrationWithCellNib:(UINib *)cellNib configurationHandler:(UICollectionViewCellRegistrationConfigurationHandler)configurationHandler {
    UICollectionViewCellRegistration *made = [[self alloc] init];
    [made _compatSetCellClass:nil nib:cellNib handler:configurationHandler];
    return made;
}

@end

@implementation UICollectionViewSupplementaryRegistration (UICollectionViewItemRegistrationFactories)

+ (instancetype)registrationWithSupplementaryClass:(Class)supplementaryClass elementKind:(NSString *)elementKind configurationHandler:(UICollectionViewSupplementaryRegistrationConfigurationHandler)configurationHandler {
    UICollectionViewSupplementaryRegistration *made = [[self alloc] init];
    [made _compatSetSupplementaryClass:supplementaryClass nib:nil elementKind:elementKind handler:configurationHandler];
    return made;
}

+ (instancetype)registrationWithSupplementaryNib:(UINib *)supplementaryNib elementKind:(NSString *)elementKind configurationHandler:(UICollectionViewSupplementaryRegistrationConfigurationHandler)configurationHandler {
    UICollectionViewSupplementaryRegistration *made = [[self alloc] init];
    [made _compatSetSupplementaryClass:nil nib:supplementaryNib elementKind:elementKind handler:configurationHandler];
    return made;
}

@end
