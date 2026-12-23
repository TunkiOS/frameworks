#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFeedbackGenerator.h>

NS_ASSUME_NONNULL_BEGIN

/// Feedback for a selection that changes, as a picker's wheel turns.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos, tvos) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISelectionFeedbackGenerator : UIFeedbackGenerator

/// Plays the feedback of a changed selection.
- (void)selectionChanged;
/// Plays the feedback of a changed selection at a point in the generator's
/// view.
- (void)selectionChangedAtLocation:(CGPoint)location API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos) NS_SWIFT_NAME(selectionChanged(at:));

@end

NS_ASSUME_NONNULL_END
