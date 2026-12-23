#import <UIKit/UIKit.h>

// Written here: an initializer added by a category cannot be written in Swift.
@implementation UIBarButtonItemBadge (UIBarItemCodingInit)

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self init];
    if (self) [self _compatReadFromCoder:coder];
    return self;
}

@end

// Written here: the bar item's method, which Swift implements, writes every
// subclass's values.
@implementation UIBarButtonItem (UIBarButtonItemCoding)

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
}

@end

// Written here: overriding a method of a superclass's category is not
// possible in Swift.
@implementation UITabBarController (UITabBarControllerCoding)

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:self.viewControllers forKey:@"UIViewControllers"];
    if (self.customizableViewControllers != nil) {
        [coder encodeObject:self.customizableViewControllers forKey:@"UICustomizableViewControllers"];
    }
}

@end
