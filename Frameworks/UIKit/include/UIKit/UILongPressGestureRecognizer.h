#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes fingers held down in place for a while; a continuous gesture
/// that begins when the hold is long enough and goes on as the fingers move.
NS_SWIFT_UI_ACTOR
@interface UILongPressGestureRecognizer : UIGestureRecognizer

/// How long the fingers must stay down, in seconds; half a second by default.
@property (nonatomic) NSTimeInterval minimumPressDuration;
/// How far they may move before the press is given up, in points; ten by default.
@property (nonatomic) CGFloat allowableMovement;
/// Fingers that must be down, one by default.
@property (nonatomic) NSUInteger numberOfTouchesRequired;
/// Taps before the hold, none by default.
@property (nonatomic) NSUInteger numberOfTapsRequired;

@end

NS_ASSUME_NONNULL_END
