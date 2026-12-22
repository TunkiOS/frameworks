#import <UIKit/UIKeyCommand.h>

// The factories are unavailable to Swift, or imported by it as
// initializers, so they are written here.
@implementation UIKeyCommand (UIKeyCommandFactories)

+ (instancetype)commandWithTitle:(NSString *)title image:(UIImage *)image action:(SEL)action input:(NSString *)input modifierFlags:(UIKeyModifierFlags)modifierFlags propertyList:(id)propertyList {
    return [self commandWithTitle:title image:image action:action input:input modifierFlags:modifierFlags propertyList:propertyList alternates:@[]];
}

+ (instancetype)commandWithTitle:(NSString *)title image:(UIImage *)image action:(SEL)action input:(NSString *)input modifierFlags:(UIKeyModifierFlags)modifierFlags propertyList:(id)propertyList alternates:(NSArray<UICommandAlternate *> *)alternates {
    UIKeyCommand *command = [[self alloc] init];
    [command _compatConfigureWithTitle:title image:image action:action input:input modifierFlags:modifierFlags propertyList:propertyList alternates:alternates];
    return command;
}

+ (instancetype)keyCommandWithInput:(NSString *)input modifierFlags:(UIKeyModifierFlags)modifierFlags action:(SEL)action {
    return [self commandWithTitle:@"" image:nil action:action input:input modifierFlags:modifierFlags propertyList:nil alternates:@[]];
}

+ (instancetype)keyCommandWithInput:(NSString *)input modifierFlags:(UIKeyModifierFlags)modifierFlags action:(SEL)action discoverabilityTitle:(NSString *)discoverabilityTitle {
    UIKeyCommand *command = [self keyCommandWithInput:input modifierFlags:modifierFlags action:action];
    command.discoverabilityTitle = discoverabilityTitle;
    return command;
}

@end
