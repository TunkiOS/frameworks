#import <UIKit/UIAction.h>

// The factories are unavailable to Swift, so they are written here.
@implementation UIAction (UIActionFactories)

+ (instancetype)actionWithHandler:(UIActionHandler)handler {
    return [self actionWithTitle:@"" image:nil identifier:nil handler:handler];
}

+ (instancetype)actionWithTitle:(NSString *)title image:(UIImage *)image identifier:(UIActionIdentifier)identifier handler:(UIActionHandler)handler {
    UIAction *action = [[self alloc] init];
    [action _compatConfigureWithTitle:title image:image identifier:identifier handler:handler];
    return action;
}

@end
