#import <Foundation/Foundation.h>
#import <UIKit/UICollectionView.h>

NS_ASSUME_NONNULL_BEGIN

@class UINib, UICollectionViewCell, UICollectionReusableView;

/// A block that configures a cell for an item.
typedef void (^UICollectionViewCellRegistrationConfigurationHandler)(__kindof UICollectionViewCell *cell, NSIndexPath *indexPath, id item) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A block that configures a supplementary view.
typedef void (^UICollectionViewSupplementaryRegistrationConfigurationHandler)(__kindof UICollectionReusableView *supplementaryView, NSString *elementKind, NSIndexPath *indexPath) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A cell class or nib and the block that configures its cells, which a collection view
/// registers the first time a cell is dequeued with it.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICollectionViewCellRegistration : NSObject
/// The cell class, or nil for a nib.
@property (nonatomic, readonly, nullable) Class cellClass;
/// The nib, or nil for a class.
@property (nonatomic, readonly, nullable) UINib *cellNib;
/// The block that configures each cell.
@property (nonatomic, readonly) UICollectionViewCellRegistrationConfigurationHandler configurationHandler;
/// Fills in a registration made by the class factories.
- (void)_compatSetCellClass:(nullable Class)cellClass nib:(nullable UINib *)nib handler:(UICollectionViewCellRegistrationConfigurationHandler)handler NS_SWIFT_NAME(_compatSet(cellClass:nib:handler:));
@end

/// A supplementary view class or nib, its kind and the block that configures its views.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICollectionViewSupplementaryRegistration : NSObject
/// The view class, or nil for a nib.
@property (nonatomic, readonly, nullable) Class supplementaryClass;
/// The nib, or nil for a class.
@property (nonatomic, readonly, nullable) UINib *supplementaryNib;
/// The kind of supplementary view.
@property (nonatomic, readonly) NSString *elementKind;
/// The block that configures each view.
@property (nonatomic, readonly) UICollectionViewSupplementaryRegistrationConfigurationHandler configurationHandler;
/// Fills in a registration made by the class factories.
- (void)_compatSetSupplementaryClass:(nullable Class)supplementaryClass nib:(nullable UINib *)nib elementKind:(NSString *)elementKind handler:(UICollectionViewSupplementaryRegistrationConfigurationHandler)handler NS_SWIFT_NAME(_compatSet(supplementaryClass:nib:elementKind:handler:));
@end

/// Registrations as the class factories make them.
@interface UICollectionViewCellRegistration (UICollectionViewItemRegistrationFactories)
/// A registration of a cell class.
+ (instancetype)registrationWithCellClass:(Class)cellClass configurationHandler:(UICollectionViewCellRegistrationConfigurationHandler)configurationHandler API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A registration of a nib holding a cell.
+ (instancetype)registrationWithCellNib:(UINib *)cellNib configurationHandler:(UICollectionViewCellRegistrationConfigurationHandler)configurationHandler API_AVAILABLE(ios(14.0), macCatalyst(14.0));
@end

/// Registrations as the class factories make them.
@interface UICollectionViewSupplementaryRegistration (UICollectionViewItemRegistrationFactories)
/// A registration of a supplementary view class.
+ (instancetype)registrationWithSupplementaryClass:(Class)supplementaryClass elementKind:(NSString *)elementKind configurationHandler:(UICollectionViewSupplementaryRegistrationConfigurationHandler)configurationHandler API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A registration of a nib holding a supplementary view.
+ (instancetype)registrationWithSupplementaryNib:(UINib *)supplementaryNib elementKind:(NSString *)elementKind configurationHandler:(UICollectionViewSupplementaryRegistrationConfigurationHandler)configurationHandler API_AVAILABLE(ios(14.0), macCatalyst(14.0));
@end

/// Dequeuing views by registration.
@interface UICollectionView (UICollectionViewItemRegistration)
/// A cell of the registration, registered the first time, configured for an item.
- (__kindof UICollectionViewCell *)dequeueConfiguredReusableCellWithRegistration:(UICollectionViewCellRegistration *)registration forIndexPath:(NSIndexPath *)indexPath item:(id)item API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// A supplementary view of the registration, registered the first time, configured.
- (__kindof UICollectionReusableView *)dequeueConfiguredReusableSupplementaryViewWithRegistration:(UICollectionViewSupplementaryRegistration *)registration forIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
