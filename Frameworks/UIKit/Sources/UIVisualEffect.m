#import <UIKit/UIBlurEffect.h>
#import <UIKit/UIVibrancyEffect.h>
#import <UIKit/UIGlassEffect.h>

// The effects' factories make an effect and set its values; Swift cannot
// write a class method that its importer sees as an initializer.

@implementation UIBlurEffect (UIBlurEffectFactories)
+ (UIBlurEffect *)effectWithStyle:(UIBlurEffectStyle)style {
    UIBlurEffect *effect = [[self alloc] init];
    [effect _compatSetBlurStyle:style];
    return effect;
}
@end

@implementation UIVibrancyEffect (UIVibrancyEffectFactories)
+ (UIVibrancyEffect *)effectForBlurEffect:(UIBlurEffect *)blurEffect {
    return [self effectForBlurEffect:blurEffect style:UIVibrancyEffectStyleLabel];
}
@end

@implementation UIVibrancyEffect (AdditionalStyles)
+ (UIVibrancyEffect *)effectForBlurEffect:(UIBlurEffect *)blurEffect style:(UIVibrancyEffectStyle)style {
    UIVibrancyEffect *effect = [[self alloc] init];
    [effect _compatSetBlurEffect:blurEffect vibrancyStyle:style];
    return effect;
}
@end

@implementation UIColorEffect (UIColorEffectFactories)
+ (instancetype)effectWithColor:(UIColor *)color {
    UIColorEffect *effect = [[self alloc] init];
    [effect _compatSetColor:color];
    return effect;
}
@end

@implementation UIGlassEffect (UIGlassEffectFactories)
+ (UIGlassEffect *)effectWithStyle:(UIGlassEffectStyle)style {
    UIGlassEffect *effect = [[self alloc] init];
    [effect _compatSetGlassStyle:style];
    return effect;
}
@end
