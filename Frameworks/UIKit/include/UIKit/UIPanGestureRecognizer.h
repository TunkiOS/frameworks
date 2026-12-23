#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// How a trackpad or mouse scrolls.
typedef NS_ENUM(NSUInteger, UIScrollType) {
    /// In steps, as a mouse wheel does.
    UIScrollTypeDiscrete,
    /// Smoothly, as a trackpad does.
    UIScrollTypeContinuous,
} API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

/// A set of scroll types.
typedef NS_OPTIONS(NSInteger, UIScrollTypeMask) {
    /// Scrolling in steps.
    UIScrollTypeMaskDiscrete = 1 << UIScrollTypeDiscrete,
    /// Smooth scrolling.
    UIScrollTypeMaskContinuous = 1 << UIScrollTypeContinuous,
    /// Both kinds.
    UIScrollTypeMaskAll = UIScrollTypeMaskDiscrete | UIScrollTypeMaskContinuous,
} API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

/// Recognizes fingers dragging across the screen; a continuous gesture that
/// begins once the fingers have moved a few points, and reports how far
/// and how fast.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2), macCatalyst(13.1))
@interface UIPanGestureRecognizer : UIGestureRecognizer

/// The fewest fingers that count; one by default.
@property (nonatomic) NSUInteger minimumNumberOfTouches API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The most fingers that count; no limit by default.
@property (nonatomic) NSUInteger maximumNumberOfTouches API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// The kinds of scrolling that drive the pan as well as touches; none by
/// default. Kept: scroll events do not reach recognizers here.
@property (nonatomic) UIScrollTypeMask allowedScrollTypesMask API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

/// How far the fingers have moved since the pan began, in a view's
/// coordinates (the window's if nil).
- (CGPoint)translationInView:(nullable UIView *)view API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Changes what `translationInView:` reports from now on.
- (void)setTranslation:(CGPoint)translation inView:(nullable UIView *)view API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How fast the fingers moved at the latest report, in points a second.
- (CGPoint)velocityInView:(nullable UIView *)view API_AVAILABLE(ios(3.2), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
