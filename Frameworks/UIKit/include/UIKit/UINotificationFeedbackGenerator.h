#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFeedbackGenerator.h>

NS_ASSUME_NONNULL_BEGIN

/// The outcome a notification's feedback tells of.
typedef NS_ENUM(NSInteger, UINotificationFeedbackType) {
    /// A task finished.
    UINotificationFeedbackTypeSuccess,
    /// A task gave a warning.
    UINotificationFeedbackTypeWarning,
    /// A task failed.
    UINotificationFeedbackTypeError
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos, tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UINotificationFeedbackGenerator.FeedbackType);

/// Feedback telling that a task succeeded, failed or warned.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos, tvos) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UINotificationFeedbackGenerator : UIFeedbackGenerator

/// Plays the feedback of an outcome.
- (void)notificationOccurred:(UINotificationFeedbackType)notificationType;
/// Plays the feedback of an outcome at a point in the generator's view.
- (void)notificationOccurred:(UINotificationFeedbackType)notificationType atLocation:(CGPoint)location API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos) NS_SWIFT_NAME(notificationOccurred(_:at:));

@end

NS_ASSUME_NONNULL_END
