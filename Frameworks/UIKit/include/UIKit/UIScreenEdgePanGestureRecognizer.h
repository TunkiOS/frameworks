#import <UIKit/UIGeometry.h>
#import <UIKit/UIPanGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// A pan that counts only if it starts at an edge of the screen, here the
/// edge of the window the view is in. By default one finger at most.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(7.0), macCatalyst(13.1))
@interface UIScreenEdgePanGestureRecognizer : UIPanGestureRecognizer

/// Makes a recognizer with no target; one finger at most.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a recognizer that sends an action to a target; one finger at most.
- (instancetype)initWithTarget:(nullable id)target action:(nullable SEL)action NS_DESIGNATED_INITIALIZER;

/// The edges a pan may start at; none by default, so nothing is recognized
/// until some are set.
@property (nonatomic, readwrite, assign) UIRectEdge edges API_AVAILABLE(ios(7.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
