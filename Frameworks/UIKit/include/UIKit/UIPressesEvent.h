#import <Foundation/Foundation.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UIPress.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

/// An event of button and key presses.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPressesEvent : UIEvent
/// Every press the event holds.
@property(nonatomic, readonly) NSSet<UIPress *> *allPresses;
/// The presses the recognizer receives.
- (NSSet<UIPress *> *)pressesForGestureRecognizer:(UIGestureRecognizer *)gesture;

/// An event of the presses at the time, as a platform layer makes one.
+ (UIPressesEvent *)_compatEventWithPresses:(NSSet<UIPress *> *)presses timestamp:(NSTimeInterval)timestamp;
@end

/// The press methods of a responder.
@interface UIResponder (UIPresses)
/// Buttons went down; a responder passes them on to the next responder.
- (void)pressesBegan:(NSSet<UIPress *> *)presses withEvent:(nullable UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// The force of presses changed; passed on to the next responder.
- (void)pressesChanged:(NSSet<UIPress *> *)presses withEvent:(nullable UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// Buttons came up; passed on to the next responder.
- (void)pressesEnded:(NSSet<UIPress *> *)presses withEvent:(nullable UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// Presses were cut short; passed on to the next responder.
- (void)pressesCancelled:(NSSet<UIPress *> *)presses withEvent:(nullable UIPressesEvent *)event API_AVAILABLE(ios(9.0));
@end

NS_ASSUME_NONNULL_END
