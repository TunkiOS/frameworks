#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

NS_ASSUME_NONNULL_BEGIN

/// A view that arranges other views in a row or a column, spaced and aligned
/// by its settings. The views it arranges are its subviews, in order; hiding
/// one can leave it out of the arrangement.
NS_SWIFT_UI_ACTOR
@interface NSStackView : NSView

- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;

/// The object told when views are detached or reattached.
@property (weak, nullable) id<NSStackViewDelegate> delegate;
/// Whether the views run in a row (horizontal) or a column (vertical).
@property NSUserInterfaceLayoutOrientation orientation;
/// How the views line up across the stack: top, bottom or center y for a row; leading, trailing or center x for a column.
@property NSLayoutAttribute alignment;
/// The space between the edge of the stack and its views.
@property NSEdgeInsets edgeInsets;
/// How the views share the length of the stack.
@property NSStackViewDistribution distribution;
/// The space between views; 8 by default.
@property CGFloat spacing;
/// Sets the space after one view in place of the stack's spacing; `NSStackViewSpacingUseDefault` restores it.
- (void)setCustomSpacing:(CGFloat)spacing afterView:(NSView *)view;
/// The space after a view, or `NSStackViewSpacingUseDefault`.
- (CGFloat)customSpacingAfterView:(NSView *)view;
/// Whether a hidden view is left out of the arrangement; yes by default.
@property BOOL detachesHiddenViews;
/// The views the stack arranges, in order.
@property (readonly, copy) NSArray<__kindof NSView *> *arrangedSubviews;
/// Adds a view at the end, making it a subview if it is not.
- (void)addArrangedSubview:(NSView *)view;
/// Adds a view at an index among the arranged views.
- (void)insertArrangedSubview:(NSView *)view atIndex:(NSInteger)index;
/// Stops arranging a view; it stays a subview.
- (void)removeArrangedSubview:(NSView *)view;
/// The arranged views that are left out because they are hidden.
@property (readonly, copy) NSArray<__kindof NSView *> *detachedViews;
/// Sets how strongly a view is kept visible when the stack is too small.
- (void)setVisibilityPriority:(NSStackViewVisibilityPriority)priority forView:(NSView *)view;
/// How strongly a view is kept visible.
- (NSStackViewVisibilityPriority)visibilityPriorityForView:(NSView *)view;
/// How strongly the stack resists being smaller than its views need, in a direction.
- (NSLayoutPriority)clippingResistancePriorityForOrientation:(NSLayoutConstraintOrientation)orientation;
/// Sets how strongly the stack resists being smaller than its views need.
- (void)setClippingResistancePriority:(NSLayoutPriority)clippingResistancePriority forOrientation:(NSLayoutConstraintOrientation)orientation;
/// How strongly the stack resists being larger than its views need, in a direction.
- (NSLayoutPriority)huggingPriorityForOrientation:(NSLayoutConstraintOrientation)orientation;
/// Sets how strongly the stack resists being larger than its views need.
- (void)setHuggingPriority:(NSLayoutPriority)huggingPriority forOrientation:(NSLayoutConstraintOrientation)orientation;

@end

/// The factory method of stacks, declared apart because Swift sees it as an initializer.
@interface NSStackView (NSStackViewFactory)
/// Makes a stack that arranges the views.
+ (instancetype)stackViewWithViews:(NSArray<NSView *> *)views;
@end

/// The older gravity-based interface of stacks: views grouped at the leading, center and trailing ends.
@interface NSStackView (NSStackViewGravityGroups)
/// Adds a view to the end of a gravity group.
- (void)addView:(NSView *)view inGravity:(NSStackViewGravity)gravity;
/// Adds a view at an index within a gravity group.
- (void)insertView:(NSView *)view atIndex:(NSUInteger)index inGravity:(NSStackViewGravity)gravity;
/// Stops arranging a view and removes it from the stack.
- (void)removeView:(NSView *)view;
/// The views in a gravity group.
- (NSArray<__kindof NSView *> *)viewsInGravity:(NSStackViewGravity)gravity;
/// Replaces the views of a gravity group.
- (void)setViews:(NSArray<NSView *> *)views inGravity:(NSStackViewGravity)gravity;
/// All the arranged views, grouped by gravity.
@property (readonly, copy) NSArray<__kindof NSView *> *views;
/// Whether the views are spread with equal spacing; the same as that distribution.
@property BOOL hasEqualSpacing;
@end

NS_ASSUME_NONNULL_END
