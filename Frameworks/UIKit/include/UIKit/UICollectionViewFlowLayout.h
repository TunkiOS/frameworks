#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UICollectionViewLayout.h>
#import <UIKit/UICollectionView.h>

NS_ASSUME_NONNULL_BEGIN

/// The estimated item size that asks cells for their own size.
extern const CGSize UICollectionViewFlowLayoutAutomaticSize NS_SWIFT_NAME(UICollectionViewFlowLayout.automaticSize) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

/// What a flow layout's section insets are measured from.
typedef NS_ENUM(NSInteger, UICollectionViewFlowLayoutSectionInsetReference) {
    /// The collection view's content inset.
    UICollectionViewFlowLayoutSectionInsetFromContentInset,
    /// The safe area.
    UICollectionViewFlowLayoutSectionInsetFromSafeArea,
    /// The layout margins.
    UICollectionViewFlowLayoutSectionInsetFromLayoutMargins
} NS_SWIFT_NAME(UICollectionViewFlowLayout.SectionInsetReference) API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

/// The collection view delegate's say in a flow layout's sizes and spacing, section by section.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UICollectionViewDelegateFlowLayout <UICollectionViewDelegate>
@optional
/// An item's size.
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath;
/// A section's insets.
- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section;
/// The least space between a section's lines.
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section;
/// The least space between items in a line of a section.
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section;
/// The size of a section's header.
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section;
/// The size of a section's footer.
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section;
@end

/// A layout of items in lines that wrap, with a header and footer for each section.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewFlowLayout : UICollectionViewLayout

/// The least space between lines; 10 points by default.
@property (nonatomic) CGFloat minimumLineSpacing;
/// The least space between items in a line; 10 points by default.
@property (nonatomic) CGFloat minimumInteritemSpacing;
/// The size of items the delegate does not size; 50 by 50 points by default.
@property (nonatomic) CGSize itemSize;
/// A rough item size; zero for none.
@property (nonatomic) CGSize estimatedItemSize API_AVAILABLE(ios(8.0));
/// Which way the layout scrolls; vertically by default.
@property (nonatomic) UICollectionViewScrollDirection scrollDirection;
/// The size of section headers the delegate does not size.
@property (nonatomic) CGSize headerReferenceSize;
/// The size of section footers the delegate does not size.
@property (nonatomic) CGSize footerReferenceSize;
/// The insets of sections the delegate does not give.
@property (nonatomic) UIEdgeInsets sectionInset;
/// What the section insets are measured from.
@property (nonatomic) UICollectionViewFlowLayoutSectionInsetReference sectionInsetReference API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Whether section headers stay in view while their section scrolls.
@property (nonatomic) BOOL sectionHeadersPinToVisibleBounds API_AVAILABLE(ios(9.0));
/// Whether section footers stay in view while their section scrolls.
@property (nonatomic) BOOL sectionFootersPinToVisibleBounds API_AVAILABLE(ios(9.0));

@end

NS_ASSUME_NONNULL_END
