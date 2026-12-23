#import <UIKit/UIContentUnavailableConfiguration.h>

// The class factories, which return the receiving class: each makes a configuration of one style.
@implementation UIContentUnavailableConfiguration (UIContentUnavailableConfigurationFactories)

+ (instancetype)emptyConfiguration {
    return [[self alloc] initWithCompatStyle:0];
}

+ (instancetype)loadingConfiguration {
    return [[self alloc] initWithCompatStyle:1];
}

+ (instancetype)searchConfiguration {
    return [[self alloc] initWithCompatStyle:2];
}

@end
