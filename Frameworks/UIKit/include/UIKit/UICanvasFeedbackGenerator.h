#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFeedbackGenerator.h>

NS_ASSUME_NONNULL_BEGIN

/// Feedback for drawing and moving things on a canvas.
API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UICanvasFeedbackGenerator : UIFeedbackGenerator

/// Plays the feedback of something lining up with a guide, at a point in
/// the generator's view.
- (void)alignmentOccurredAtLocation:(CGPoint)location NS_SWIFT_NAME(alignmentOccurred(at:));
/// Plays the feedback of a finished stroke or shape, at a point in the
/// generator's view.
- (void)pathCompletedAtLocation:(CGPoint)location NS_SWIFT_NAME(pathCompleted(at:));

@end

NS_ASSUME_NONNULL_END
