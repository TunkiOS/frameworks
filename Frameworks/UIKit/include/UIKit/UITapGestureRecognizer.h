#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes one or more taps with one or more fingers; a discrete gesture.
/// A tap that moves too far, or whose next tap comes too late, fails.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2), macCatalyst(13.1))
@interface UITapGestureRecognizer : UIGestureRecognizer

/// Taps in a row it takes, one by default.
@property (nonatomic) NSUInteger numberOfTapsRequired API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Fingers that must be down together for a tap, one by default.
@property (nonatomic) NSUInteger numberOfTouchesRequired API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The buttons that must be down for a pointer's click to count as a tap;
/// the primary button by default. Touches of a finger or pen press none and
/// are not held to it.
@property (nonatomic) UIEventButtonMask buttonMaskRequired API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

@end

NS_ASSUME_NONNULL_END
