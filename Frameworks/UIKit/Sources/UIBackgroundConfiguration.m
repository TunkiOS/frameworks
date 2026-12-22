#import <UIKit/UIBackgroundConfiguration.h>

// Factories returning instancetype are written here, over the Swift initializer.
// Each passes its place in the UIKitPrivate BackgroundPreset table.
@implementation UIBackgroundConfiguration (UIBackgroundConfigurationFactories)

static id makeBackground(Class cls, NSInteger preset) {
    UIBackgroundConfiguration *configuration = [[cls alloc] init];
    [configuration _compatApplyPreset:preset];
    return configuration;
}

+ (instancetype)clearConfiguration { return makeBackground(self, 0); }
+ (instancetype)listCellConfiguration { return makeBackground(self, 1); }
+ (instancetype)listHeaderConfiguration { return makeBackground(self, 2); }
+ (instancetype)listFooterConfiguration { return makeBackground(self, 3); }
+ (instancetype)listAccompaniedSidebarCellConfiguration { return makeBackground(self, 4); }
+ (instancetype)listPlainCellConfiguration { return makeBackground(self, 5); }
+ (instancetype)listGroupedCellConfiguration { return makeBackground(self, 6); }
+ (instancetype)listSidebarCellConfiguration { return makeBackground(self, 7); }
+ (instancetype)listPlainHeaderFooterConfiguration { return makeBackground(self, 8); }
+ (instancetype)listGroupedHeaderFooterConfiguration { return makeBackground(self, 9); }
+ (instancetype)listSidebarHeaderConfiguration { return makeBackground(self, 10); }

@end
