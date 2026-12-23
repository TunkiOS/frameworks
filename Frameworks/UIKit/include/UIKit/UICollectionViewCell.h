#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UICollectionViewLayout.h>

@class UICollectionViewCell, UICellConfigurationState;

NS_ASSUME_NONNULL_BEGIN

/// A block that configures a collection view cell for a state.
typedef void (^UICollectionViewCellConfigurationUpdateHandler)(__kindof UICollectionViewCell *cell, UICellConfigurationState *state) API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Where a cell is in a drag.
typedef NS_ENUM(NSInteger, UICollectionViewCellDragState) {
    /// Not being dragged.
    UICollectionViewCellDragStateNone,
    /// Lifting at the start of a drag.
    UICollectionViewCellDragStateLifting,
    /// Being dragged.
    UICollectionViewCellDragStateDragging
} NS_SWIFT_NAME(UICollectionViewCell.DragState) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);

/// A view a collection view reuses: a cell, header, footer or decoration.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionReusableView : UIView

/// The identifier the view is reused under.
@property (nonatomic, readonly, copy, nullable) NSString *reuseIdentifier;
/// Called before the collection view hands the view out again. Subclasses call super.
- (void)prepareForReuse NS_REQUIRES_SUPER;
/// Takes on the frame, transform, opacity, depth and hidden state of layout attributes.
- (void)applyLayoutAttributes:(UICollectionViewLayoutAttributes *)layoutAttributes;
/// Does nothing itself; subclasses override it to hear of a coming change of layout.
- (void)willTransitionFromLayout:(UICollectionViewLayout *)oldLayout toLayout:(UICollectionViewLayout *)newLayout;
/// Does nothing itself; subclasses override it to hear of a change of layout.
- (void)didTransitionFromLayout:(UICollectionViewLayout *)oldLayout toLayout:(UICollectionViewLayout *)newLayout;
/// The attributes the view would like; those given, here.
- (UICollectionViewLayoutAttributes *)preferredLayoutAttributesFittingAttributes:(UICollectionViewLayoutAttributes *)layoutAttributes API_AVAILABLE(ios(8.0));

@end

/// A view that shows one item of a collection view: its content goes in `contentView`, with
/// background views behind.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewCell : UICollectionReusableView

/// The view the cell's content goes in; it fills the cell.
@property (nonatomic, readonly) UIView *contentView;
/// Whether the cell is selected.
@property (nonatomic, getter=isSelected) BOOL selected;
/// Whether the cell is highlighted, as while a finger is on it.
@property (nonatomic, getter=isHighlighted) BOOL highlighted;
/// Does nothing itself; subclasses override it to follow a drag.
- (void)dragStateDidChange:(UICollectionViewCellDragState)dragState API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// A view behind the content.
@property (nonatomic, strong, nullable) UIView *backgroundView;
/// A view behind the content while the cell is selected or highlighted.
@property (nonatomic, strong, nullable) UIView *selectedBackgroundView;

@end

NS_ASSUME_NONNULL_END
