#import <Foundation/Foundation.h>
#import <UIKit/UIInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView;

/// The common base of the haptic feedback generators. Without a haptic
/// engine, preparing and playing feedback do nothing, as on a device that
/// has none.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos, tvos) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFeedbackGenerator : NSObject

/// Makes a generator tied to no view.
- (instancetype)init API_DEPRECATED_WITH_REPLACEMENT("+feedbackGeneratorForView:", ios(10.0, API_TO_BE_DEPRECATED));
/// Gets the haptic engine ready to play feedback soon.
- (void)prepare;

@end

/// A generator is an interaction, added to a view. The conformance is
/// declared in a category so that the protocol's members, its weak view
/// above all, can be written in Objective-C (UnretainedReferences.m).
@interface UIFeedbackGenerator (UIFeedbackGeneratorInteraction) <UIInteraction>
@end

@interface UIFeedbackGenerator (UIFeedbackGeneratorFactories)
/// Makes a generator of the receiving class that plays its feedback for a
/// view, and is added to that view as an interaction.
+ (instancetype)feedbackGeneratorForView:(UIView *)view NS_SWIFT_NAME(init(view:)) API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos);
@end

NS_ASSUME_NONNULL_END
