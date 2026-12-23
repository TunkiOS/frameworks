#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes two fingers moving toward or away from each other; a
/// continuous gesture that begins once the gap between the fingers has
/// changed a little, and reports it as a factor of the gap it started with.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(3.2), macCatalyst(13.1))
@interface UIPinchGestureRecognizer : UIGestureRecognizer

/// The gap between the fingers as a factor of the start, one at the start.
/// Setting it makes the current gap count as that factor from then on.
@property (nonatomic) CGFloat scale API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How fast the factor changed at the latest report, per second.
@property (nonatomic, readonly) CGFloat velocity API_AVAILABLE(ios(3.2), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
