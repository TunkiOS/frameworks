#import <UIKit/UICalendarViewDecoration.h>

// Factories returning instancetype are written here, over the Swift initializers.
@implementation UICalendarViewDecoration (UICalendarViewDecorationFactories)

+ (instancetype)decorationWithColor:(UIColor *)color size:(UICalendarViewDecorationSize)size {
    return [[self alloc] initWithImage:nil color:color size:size];
}

+ (instancetype)decorationWithImage:(UIImage *)image {
    return [[self alloc] initWithImage:image color:nil size:UICalendarViewDecorationSizeMedium];
}

+ (instancetype)decorationWithImage:(UIImage *)image color:(UIColor *)color size:(UICalendarViewDecorationSize)size {
    return [[self alloc] initWithImage:image color:color size:size];
}

+ (instancetype)decorationWithCustomViewProvider:(UIView *(^)(void))customViewProvider {
    return [[self alloc] initWithCustomViewProvider:customViewProvider];
}

@end
