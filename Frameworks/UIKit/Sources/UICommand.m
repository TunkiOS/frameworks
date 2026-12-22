#import <UIKit/UICommand.h>

NSString *const UICommandTagShare = @"com.apple.command-tag.share";

// The factories are unavailable to Swift, or imported by it as
// initializers, so they are written here.
@implementation UICommandAlternate (UICommandAlternateFactories)

+ (instancetype)alternateWithTitle:(NSString *)title action:(SEL)action modifierFlags:(UIKeyModifierFlags)modifierFlags {
    return [[self alloc] initWithCompatTitle:title action:action modifierFlags:modifierFlags];
}

@end

@implementation UICommand (UICommandFactories)

+ (instancetype)commandWithTitle:(NSString *)title image:(UIImage *)image action:(SEL)action propertyList:(id)propertyList {
    return [self commandWithTitle:title image:image action:action propertyList:propertyList alternates:@[]];
}

+ (instancetype)commandWithTitle:(NSString *)title image:(UIImage *)image action:(SEL)action propertyList:(id)propertyList alternates:(NSArray<UICommandAlternate *> *)alternates {
    return [[self alloc] initWithCompatTitle:title image:image action:action propertyList:propertyList alternates:alternates];
}

@end
