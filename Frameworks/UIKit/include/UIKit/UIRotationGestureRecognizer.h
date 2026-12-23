#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes two fingers turning around each other; a continuous gesture
/// that begins once the line between the fingers has turned a little.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2), macCatalyst(13.1))
@interface UIRotationGestureRecognizer : UIGestureRecognizer

/// How far the fingers have turned since the start, in radians, clockwise
/// on screen being positive. Setting it makes the current turn count as that
/// angle from then on.
@property (nonatomic) CGFloat rotation API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How fast the angle changed at the latest report, in radians a second.
@property (nonatomic, readonly) CGFloat velocity API_AVAILABLE(ios(3.2), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
