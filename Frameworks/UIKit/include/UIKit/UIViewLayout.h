#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/NSLayoutConstraint.h>
#import <UIKit/NSLayoutAnchor.h>

NS_ASSUME_NONNULL_BEGIN

/// The value of a dimension a view's intrinsic size leaves free.
extern const CGFloat UIViewNoIntrinsicMetric NS_SWIFT_NAME(UIView.noIntrinsicMetric) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);
/// A target size that asks for the smallest size the constraints allow.
extern const CGSize UILayoutFittingCompressedSize NS_SWIFT_NAME(UIView.layoutFittingCompressedSize) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);
/// A target size that asks for the largest size the constraints allow.
extern const CGSize UILayoutFittingExpandedSize NS_SWIFT_NAME(UIView.layoutFittingExpandedSize) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);

/// Layout margins and the safe area.
@interface UIView (UIViewLayoutMargins)
/// The space the view keeps clear inside its edges for content, 8 points on each side by default.
@property (nonatomic) UIEdgeInsets layoutMargins API_AVAILABLE(ios(8.0));
/// The layout margins, with leading and trailing edges that follow the layout direction.
@property (nonatomic) NSDirectionalEdgeInsets directionalLayoutMargins API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Whether the view takes on the part of its superview's margins it overlaps; NO by default.
@property (nonatomic) BOOL preservesSuperviewLayoutMargins API_AVAILABLE(ios(8.0));
/// Whether the margins are measured from the safe area instead of the edges; YES by default.
@property (nonatomic) BOOL insetsLayoutMarginsFromSafeArea API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Called when the view's layout margins change.
- (void)layoutMarginsDidChange API_AVAILABLE(ios(8.0));
/// How far bars, the window's edges and other views keep content in from each edge.
@property (nonatomic, readonly) UIEdgeInsets safeAreaInsets API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Called when the view's safe area insets change.
- (void)safeAreaInsetsDidChange API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// A guide for the rectangle inside the layout margins.
@property (readonly, strong) UILayoutGuide *layoutMarginsGuide API_AVAILABLE(ios(9.0));
/// A guide for a rectangle whose width suits reading; the layout margins, here.
@property (nonatomic, readonly, strong) UILayoutGuide *readableContentGuide API_AVAILABLE(ios(9.0));
/// A guide for the rectangle inside the safe area insets.
@property (nonatomic, readonly, strong) UILayoutGuide *safeAreaLayoutGuide API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

/// Holding constraints.
@interface UIView (UIConstraintBasedLayoutInstallingConstraints)
/// The constraints the view holds.
@property (nonatomic, readonly) NSArray<__kindof NSLayoutConstraint *> *constraints API_AVAILABLE(ios(6.0));
/// Adds a constraint to the view, which must hold every item it names.
- (void)addConstraint:(NSLayoutConstraint *)constraint API_AVAILABLE(ios(6.0));
/// Adds each constraint.
- (void)addConstraints:(NSArray<__kindof NSLayoutConstraint *> *)constraints API_AVAILABLE(ios(6.0));
/// Takes a constraint out of the view.
- (void)removeConstraint:(NSLayoutConstraint *)constraint API_AVAILABLE(ios(6.0));
/// Takes each constraint out of the view.
- (void)removeConstraints:(NSArray<__kindof NSLayoutConstraint *> *)constraints API_AVAILABLE(ios(6.0));
@end

/// The constraint update pass.
@interface UIView (UIConstraintBasedLayoutCoreMethods)
/// Runs `updateConstraints` on the view and its subviews that need it, subviews first.
- (void)updateConstraintsIfNeeded API_AVAILABLE(ios(6.0));
/// An override point for changing constraints before layout.
- (void)updateConstraints NS_REQUIRES_SUPER API_AVAILABLE(ios(6.0));
/// Whether the view's constraints are waiting for an update.
- (BOOL)needsUpdateConstraints API_AVAILABLE(ios(6.0));
/// Marks the view's constraints for an update.
- (void)setNeedsUpdateConstraints API_AVAILABLE(ios(6.0));
@end

/// Mixing autoresizing and constraints.
@interface UIView (UIConstraintBasedCompatibility)
/// Whether the view's frame and autoresizing mask stand in for constraints; YES by default, NO once a stack view
/// arranges the view.
@property (nonatomic) BOOL translatesAutoresizingMaskIntoConstraints API_AVAILABLE(ios(6.0));
/// Whether the class only works with constraint-based layout; NO.
@property (class, nonatomic, readonly) BOOL requiresConstraintBasedLayout API_AVAILABLE(ios(6.0));
@end

/// Alignment rectangles, baselines, intrinsic size and priorities.
@interface UIView (UIConstraintBasedLayoutLayering)
/// The rectangle constraints align for a frame: the frame inset by `alignmentRectInsets`.
- (CGRect)alignmentRectForFrame:(CGRect)frame API_AVAILABLE(ios(6.0));
/// The frame for an alignment rectangle: the rectangle outset by `alignmentRectInsets`.
- (CGRect)frameForAlignmentRect:(CGRect)alignmentRect API_AVAILABLE(ios(6.0));
/// How far the alignment rectangle sits inside the frame; zero by default.
@property (nonatomic, readonly) UIEdgeInsets alignmentRectInsets API_AVAILABLE(ios(6.0));
/// The view whose baseline is the view's; the view itself by default.
- (UIView *)viewForBaselineLayout API_DEPRECATED("Override -viewForFirstBaselineLayout or -viewForLastBaselineLayout as appropriate, instead", ios(6.0, 9.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The view whose first baseline is the view's.
@property (readonly, strong) UIView *viewForFirstBaselineLayout API_AVAILABLE(ios(9.0));
/// The view whose last baseline is the view's.
@property (readonly, strong) UIView *viewForLastBaselineLayout API_AVAILABLE(ios(9.0));
/// The size the view's content asks for; `UIViewNoIntrinsicMetric` in each dimension by default.
@property (nonatomic, readonly) CGSize intrinsicContentSize API_AVAILABLE(ios(6.0));
/// Tells layout that the intrinsic size changed.
- (void)invalidateIntrinsicContentSize API_AVAILABLE(ios(6.0));
/// How firmly the view keeps from growing past its intrinsic size; 250 by default.
- (UILayoutPriority)contentHuggingPriorityForAxis:(UILayoutConstraintAxis)axis API_AVAILABLE(ios(6.0));
/// Sets how firmly the view keeps from growing past its intrinsic size.
- (void)setContentHuggingPriority:(UILayoutPriority)priority forAxis:(UILayoutConstraintAxis)axis API_AVAILABLE(ios(6.0));
/// How firmly the view keeps from shrinking below its intrinsic size; 750 by default.
- (UILayoutPriority)contentCompressionResistancePriorityForAxis:(UILayoutConstraintAxis)axis API_AVAILABLE(ios(6.0));
/// Sets how firmly the view keeps from shrinking below its intrinsic size.
- (void)setContentCompressionResistancePriority:(UILayoutPriority)priority forAxis:(UILayoutConstraintAxis)axis API_AVAILABLE(ios(6.0));
@end

/// Measuring a view by its constraints.
@interface UIView (UIConstraintBasedLayoutFittingSize)
/// The size closest to a target that the view's constraints allow, pulled towards it at the fitting priority.
- (CGSize)systemLayoutSizeFittingSize:(CGSize)targetSize API_AVAILABLE(ios(6.0));
/// The size closest to a target, pulled towards each dimension at its own priority.
- (CGSize)systemLayoutSizeFittingSize:(CGSize)targetSize withHorizontalFittingPriority:(UILayoutPriority)horizontalFittingPriority verticalFittingPriority:(UILayoutPriority)verticalFittingPriority API_AVAILABLE(ios(8.0));
@end

/// Layout guides.
@interface UIView (UILayoutGuideSupport)
/// The guides the view owns.
@property (nonatomic, readonly, copy) NSArray<__kindof UILayoutGuide *> *layoutGuides API_AVAILABLE(ios(9.0));
/// Makes the view own a guide.
- (void)addLayoutGuide:(UILayoutGuide *)layoutGuide API_AVAILABLE(ios(9.0));
/// Takes a guide from the view, with the constraints that name it.
- (void)removeLayoutGuide:(UILayoutGuide *)layoutGuide API_AVAILABLE(ios(9.0));
@end

/// The view's anchors.
@interface UIView (UIViewLayoutConstraintCreation)
/// The leading edge of the view.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *leadingAnchor API_AVAILABLE(ios(9.0));
/// The trailing edge of the view.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *trailingAnchor API_AVAILABLE(ios(9.0));
/// The left edge of the view.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *leftAnchor API_AVAILABLE(ios(9.0));
/// The right edge of the view.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *rightAnchor API_AVAILABLE(ios(9.0));
/// The top edge of the view.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *topAnchor API_AVAILABLE(ios(9.0));
/// The bottom edge of the view.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *bottomAnchor API_AVAILABLE(ios(9.0));
/// The width of the view.
@property (nonatomic, readonly, strong) NSLayoutDimension *widthAnchor API_AVAILABLE(ios(9.0));
/// The height of the view.
@property (nonatomic, readonly, strong) NSLayoutDimension *heightAnchor API_AVAILABLE(ios(9.0));
/// The middle across of the view.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *centerXAnchor API_AVAILABLE(ios(9.0));
/// The middle down of the view.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *centerYAnchor API_AVAILABLE(ios(9.0));
/// The baseline of the first line of text of the view.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *firstBaselineAnchor API_AVAILABLE(ios(9.0));
/// The baseline of the last line of text of the view.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *lastBaselineAnchor API_AVAILABLE(ios(9.0));
@end

/// Debugging constraint layout.
@interface UIView (UIConstraintBasedLayoutDebugging)
/// The active constraints that place the view along one axis.
- (NSArray<__kindof NSLayoutConstraint *> *)constraintsAffectingLayoutForAxis:(UILayoutConstraintAxis)axis API_AVAILABLE(ios(6.0));
/// Whether the constraints leave the view's place open; never, here, as the solver always settles on one.
@property (nonatomic, readonly) BOOL hasAmbiguousLayout API_AVAILABLE(ios(6.0));
/// Moves an ambiguous view to another valid place; does nothing here.
- (void)exerciseAmbiguityInLayout API_AVAILABLE(ios(6.0));
@end

/// Laying out with constraints, for the framework's own use and the tests.
@interface UIView (UIKitCompatConstraintLayout)
/// Sets the safe area insets that the window or a controller gives the view. For the framework's own use and the
/// tests.
- (void)_compatSetSafeAreaInsets:(UIEdgeInsets)insets;
@end

NS_ASSUME_NONNULL_END
