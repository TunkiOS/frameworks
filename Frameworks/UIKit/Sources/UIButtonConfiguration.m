#import <UIKit/UIButtonConfiguration.h>

// Factories returning instancetype are written here, over the Swift initializer.
@implementation UIButtonConfiguration (UIButtonConfigurationFactories)

static id makeConfiguration(Class cls, NSInteger style) {
    UIButtonConfiguration *configuration = [[cls alloc] init];
    [configuration _compatApplyStyle:style];
    return configuration;
}

+ (instancetype)plainButtonConfiguration { return makeConfiguration(self, 0); }
+ (instancetype)tintedButtonConfiguration { return makeConfiguration(self, 1); }
+ (instancetype)grayButtonConfiguration { return makeConfiguration(self, 2); }
+ (instancetype)filledButtonConfiguration { return makeConfiguration(self, 3); }
+ (instancetype)borderlessButtonConfiguration { return makeConfiguration(self, 4); }
+ (instancetype)borderedButtonConfiguration { return makeConfiguration(self, 5); }
+ (instancetype)borderedTintedButtonConfiguration { return makeConfiguration(self, 6); }
+ (instancetype)borderedProminentButtonConfiguration { return makeConfiguration(self, 7); }
+ (instancetype)glassButtonConfiguration { return makeConfiguration(self, 8); }
+ (instancetype)prominentGlassButtonConfiguration { return makeConfiguration(self, 9); }
+ (instancetype)clearGlassButtonConfiguration { return makeConfiguration(self, 10); }
+ (instancetype)prominentClearGlassButtonConfiguration { return makeConfiguration(self, 11); }

@end
