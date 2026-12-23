#import <UIKit/UIKit.h>

// The symbol configuration factories that Swift sees as initializers, which
// an @implementation in Swift cannot provide as class methods.

@implementation UIImageSymbolConfiguration (UIImageSymbolConfigurationModes)

+ (instancetype)configurationWithVariableValueMode:(UIImageSymbolVariableValueMode)variableValueMode {
    UIImageSymbolConfiguration *made = [[self alloc] init];
    [made _compatSetVariableValueMode:variableValueMode];
    return made;
}

+ (instancetype)configurationWithColorRenderingMode:(UIImageSymbolColorRenderingMode)mode {
    UIImageSymbolConfiguration *made = [[self alloc] init];
    [made _compatSetColorRenderingMode:mode];
    return made;
}

@end
