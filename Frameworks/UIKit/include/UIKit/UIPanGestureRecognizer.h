#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes fingers dragging across the screen; a continuous gesture that
/// begins once the fingers have moved a few points, and reports how far
/// and how fast.
NS_SWIFT_UI_ACTOR
@interface UIPanGestureRecognizer : UIGestureRecognizer

/// The fewest fingers that count; one by default.
@property (nonatomic) NSUInteger minimumNumberOfTouches;
/// The most fingers that count; no limit by default.
@property (nonatomic) NSUInteger maximumNumberOfTouches;

/// How far the fingers have moved since the pan began, in a view's
/// coordinates (the window's if nil).
- (CGPoint)translationInView:(nullable UIView *)view;
/// Changes what `translationInView:` reports from now on.
- (void)setTranslation:(CGPoint)translation inView:(nullable UIView *)view;
/// How fast the fingers moved at the latest report, in points a second.
- (CGPoint)velocityInView:(nullable UIView *)view;

@end

NS_ASSUME_NONNULL_END
