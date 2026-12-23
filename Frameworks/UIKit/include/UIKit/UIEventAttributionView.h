#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// A transparent view laid over an advertisement, through which a tap counts
/// as the user's. It takes no touches itself.
API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIEventAttributionView : UIView
@end

NS_ASSUME_NONNULL_END
