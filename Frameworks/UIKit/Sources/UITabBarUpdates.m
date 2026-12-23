#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static const char UITabBarItemFinishedSelectedKey;
static const char UITabBarItemFinishedUnselectedKey;

// Written here: Swift cannot see members deprecated before iOS 7.
@implementation UITabBarItem (UITabBarItemFinishedImages)

- (void)setFinishedSelectedImage:(UIImage *)selectedImage withFinishedUnselectedImage:(UIImage *)unselectedImage {
    objc_setAssociatedObject(self, &UITabBarItemFinishedSelectedKey, selectedImage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &UITabBarItemFinishedUnselectedKey, unselectedImage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (UIImage *)finishedSelectedImage {
    return objc_getAssociatedObject(self, &UITabBarItemFinishedSelectedKey);
}

- (UIImage *)finishedUnselectedImage {
    return objc_getAssociatedObject(self, &UITabBarItemFinishedUnselectedKey);
}

@end
