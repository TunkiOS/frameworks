#import <UIKit/UIKit.h>

// The generators' factories, in Objective-C so that Swift sees them as
// initializers, as it does the system's, and so that each makes an instance
// of the class it is sent to.

@implementation UIFeedbackGenerator (UIFeedbackGeneratorFactories)

+ (instancetype)feedbackGeneratorForView:(UIView *)view {
    UIFeedbackGenerator *generator = [[self alloc] init];
    [view addInteraction:generator];
    return generator;
}

@end

@implementation UIImpactFeedbackGenerator (UIImpactFeedbackGeneratorFactories)

+ (instancetype)feedbackGeneratorWithStyle:(UIImpactFeedbackStyle)style forView:(UIView *)view {
    UIImpactFeedbackGenerator *generator = [[self alloc] initWithStyle:style];
    [view addInteraction:generator];
    return generator;
}

@end
