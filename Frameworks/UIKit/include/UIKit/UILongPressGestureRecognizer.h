#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes fingers held down in place for a while; a continuous gesture
/// that begins when the hold is long enough and goes on as the fingers move.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2), macCatalyst(13.1))
@interface UILongPressGestureRecognizer : UIGestureRecognizer

/// How long the fingers must stay down, in seconds; half a second by default.
@property (nonatomic) NSTimeInterval minimumPressDuration API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How far they may move before the press is given up, in points; ten by default.
@property (nonatomic) CGFloat allowableMovement API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Fingers that must be down, one by default.
@property (nonatomic) NSUInteger numberOfTouchesRequired API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Taps that must come before the hold, none by default; the hold is the
/// touch that follows them.
@property (nonatomic) NSUInteger numberOfTapsRequired API_AVAILABLE(ios(3.2), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
