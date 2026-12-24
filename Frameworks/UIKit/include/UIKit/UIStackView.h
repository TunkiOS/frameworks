#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <float.h>
#import <UIKit/UIView.h>
#import <UIKit/NSLayoutConstraint.h>

NS_ASSUME_NONNULL_BEGIN

/// How a stack view shares its length among its arranged views.
typedef NS_ENUM(NSInteger, UIStackViewDistribution) {
    /// The views keep their sizes; the one that hugs least fills the rest.
    UIStackViewDistributionFill = 0,
    /// The views get equal lengths.
    UIStackViewDistributionFillEqually,
    /// The views get lengths in proportion to their intrinsic sizes.
    UIStackViewDistributionFillProportionally,
    /// The gaps between the views are equal.
    UIStackViewDistributionEqualSpacing,
    /// The distances between the views' middles are equal.
    UIStackViewDistributionEqualCentering,
} NS_SWIFT_NAME(UIStackView.Distribution) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// How a stack view places its arranged views across its axis.
typedef NS_ENUM(NSInteger, UIStackViewAlignment) {
    /// Stretched to the stack's thickness.
    UIStackViewAlignmentFill,
    /// At the leading edge, across a vertical stack.
    UIStackViewAlignmentLeading,
    /// At the top, across a horizontal stack.
    UIStackViewAlignmentTop = UIStackViewAlignmentLeading,
    /// Lined up by their first baselines, in a horizontal stack.
    UIStackViewAlignmentFirstBaseline,
    /// Centered.
    UIStackViewAlignmentCenter,
    /// At the trailing edge, across a vertical stack.
    UIStackViewAlignmentTrailing,
    /// At the bottom, across a horizontal stack.
    UIStackViewAlignmentBottom = UIStackViewAlignmentTrailing,
    /// Lined up by their last baselines, in a horizontal stack.
    UIStackViewAlignmentLastBaseline,
} NS_SWIFT_NAME(UIStackView.Alignment) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// A custom spacing that means none is set: the stack's spacing applies.
static const CGFloat UIStackViewSpacingUseDefault NS_SWIFT_NAME(UIStackView.spacingUseDefault) API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = FLT_MAX;
/// A spacing that means the system's standard spacing.
static const CGFloat UIStackViewSpacingUseSystem NS_SWIFT_NAME(UIStackView.spacingUseSystem) API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = FLT_MIN;

/// A view that lines up its arranged subviews in a row or a column, by constraints it keeps for them.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos)
@interface UIStackView : UIView
/// An empty stack at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// A stack read from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A stack of views, each added as a subview.
- (instancetype)initWithArrangedSubviews:(NSArray<__kindof UIView *> *)views;
/// The views the stack lines up, in order.
@property (nonatomic, readonly, copy) NSArray<__kindof UIView *> *arrangedSubviews;
/// Adds a view to the end of the arrangement, and as a subview.
- (void)addArrangedSubview:(UIView *)view;
/// Takes a view out of the arrangement; it stays a subview.
- (void)removeArrangedSubview:(UIView *)view;
/// Puts a view into the arrangement at an index, and adds it as a subview.
- (void)insertArrangedSubview:(UIView *)view atIndex:(NSUInteger)stackIndex;
/// Whether the views run across or down; across by default.
@property (nonatomic) UILayoutConstraintAxis axis;
/// How the stack shares its length; fill by default.
@property (nonatomic) UIStackViewDistribution distribution;
/// How the views are placed across the axis; fill by default.
@property (nonatomic) UIStackViewAlignment alignment;
/// The gap between neighbouring views; zero by default.
@property (nonatomic) CGFloat spacing;
/// Sets the gap after one arranged view.
- (void)setCustomSpacing:(CGFloat)spacing afterView:(UIView *)arrangedSubview API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The gap after one arranged view; `UIStackViewSpacingUseDefault` when none is set.
- (CGFloat)customSpacingAfterView:(UIView *)arrangedSubview API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Whether vertical gaps are measured between baselines; NO by default.
@property (nonatomic, getter=isBaselineRelativeArrangement) BOOL baselineRelativeArrangement;
/// Whether the views are lined up inside the stack's layout margins instead of its edges; NO by default.
@property (nonatomic, getter=isLayoutMarginsRelativeArrangement) BOOL layoutMarginsRelativeArrangement;
@end

NS_ASSUME_NONNULL_END
