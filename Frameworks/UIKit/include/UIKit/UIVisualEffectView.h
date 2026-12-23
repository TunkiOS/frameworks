#import <UIKit/UIView.h>
#import <UIKit/UIVisualEffect.h>

NS_ASSUME_NONNULL_BEGIN

/// A view that shows a visual effect over what is behind it, with a content
/// view for what goes inside.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIVisualEffectView : UIView <NSSecureCoding>
/// The view to add subviews to; it always fills the effect view.
@property (nonatomic, strong, readonly) UIView *contentView;
/// The effect shown; nil for none.
@property (nonatomic, copy, nullable) UIVisualEffect *effect;
/// An effect view of zero size with the effect.
- (instancetype)initWithEffect:(nullable UIVisualEffect *)effect NS_DESIGNATED_INITIALIZER;
/// An effect view read from an archive: its effect and content view.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
