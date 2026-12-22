#import <UIKit/UIBackgroundConfiguration.h>

// Factories returning instancetype are written here, over the Swift initializer.
@implementation UIBackgroundConfiguration (UIBackgroundConfigurationFactories)

static id makeBackground(Class cls, NSInteger preset) {
    UIBackgroundConfiguration *configuration = [[cls alloc] init];
    [configuration _compatApplyPreset:preset];
    return configuration;
}

+ (instancetype)clearConfiguration { return makeBackground(self, 0); }
+ (instancetype)listCellConfiguration { return makeBackground(self, 1); }
+ (instancetype)listHeaderConfiguration { return makeBackground(self, 2); }
+ (instancetype)listFooterConfiguration { return makeBackground(self, 2); }
+ (instancetype)listAccompaniedSidebarCellConfiguration { return makeBackground(self, 1); }
+ (instancetype)listPlainCellConfiguration { return makeBackground(self, 1); }
+ (instancetype)listGroupedCellConfiguration { return makeBackground(self, 1); }
+ (instancetype)listSidebarCellConfiguration { return makeBackground(self, 1); }
+ (instancetype)listPlainHeaderFooterConfiguration { return makeBackground(self, 2); }
+ (instancetype)listGroupedHeaderFooterConfiguration { return makeBackground(self, 2); }
+ (instancetype)listSidebarHeaderConfiguration { return makeBackground(self, 2); }

@end
