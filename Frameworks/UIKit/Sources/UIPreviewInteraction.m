#import <UIKit/UIKit.h>

// The factories return instancetype, which Swift imports as initializers, so
// they are written here.
@implementation UIPreviewAction (UIPreviewActionFactories)

+ (instancetype)actionWithTitle:(NSString *)title style:(UIPreviewActionStyle)style handler:(void (^)(UIPreviewAction *, UIViewController *))handler {
    UIPreviewAction *action = [[self alloc] init];
    [action _compatConfigureWithTitle:title style:style handler:handler];
    return action;
}

@end

@implementation UIPreviewActionGroup (UIPreviewActionGroupFactories)

+ (instancetype)actionGroupWithTitle:(NSString *)title style:(UIPreviewActionStyle)style actions:(NSArray<UIPreviewAction *> *)actions {
    UIPreviewActionGroup *group = [[self alloc] init];
    [group _compatConfigureWithTitle:title style:style actions:actions];
    return group;
}

@end
