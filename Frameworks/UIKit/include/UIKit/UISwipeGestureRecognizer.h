#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// The directions a swipe may go in, as a set.
typedef NS_OPTIONS(NSUInteger, UISwipeGestureRecognizerDirection) {
    /// Toward the right.
    UISwipeGestureRecognizerDirectionRight = 1 << 0,
    /// Toward the left.
    UISwipeGestureRecognizerDirectionLeft = 1 << 1,
    /// Toward the top.
    UISwipeGestureRecognizerDirectionUp = 1 << 2,
    /// Toward the bottom.
    UISwipeGestureRecognizerDirectionDown = 1 << 3,
} NS_SWIFT_NAME(UISwipeGestureRecognizer.Direction);

/// Recognizes a quick stroke of fingers in one of a set of directions; a
/// discrete gesture, recognized as soon as the fingers have gone far enough.
NS_SWIFT_UI_ACTOR
@interface UISwipeGestureRecognizer : UIGestureRecognizer

/// The directions that count; right by default.
@property (nonatomic) UISwipeGestureRecognizerDirection direction;
/// Fingers that must swipe together, one by default.
@property (nonatomic) NSUInteger numberOfTouchesRequired;

@end

NS_ASSUME_NONNULL_END
