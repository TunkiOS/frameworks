#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes one or more taps with one or more fingers; a discrete gesture.
/// A tap that moves too far, or whose next tap comes too late, fails.
NS_SWIFT_UI_ACTOR
@interface UITapGestureRecognizer : UIGestureRecognizer

/// Taps in a row it takes, one by default.
@property (nonatomic) NSUInteger numberOfTapsRequired;
/// Fingers that must be down together for a tap, one by default.
@property (nonatomic) NSUInteger numberOfTouchesRequired;

@end

NS_ASSUME_NONNULL_END
