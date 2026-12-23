#import <UIKit/UIListContentConfiguration.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation UIListContentConfiguration (UIListContentConfigurationFactories)

+ (instancetype)cellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:0];
    return made;
}

+ (instancetype)subtitleCellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:1];
    return made;
}

+ (instancetype)valueCellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:2];
    return made;
}

+ (instancetype)headerConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:3];
    return made;
}

+ (instancetype)footerConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:4];
    return made;
}

+ (instancetype)prominentInsetGroupedHeaderConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:5];
    return made;
}

+ (instancetype)extraProminentInsetGroupedHeaderConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:6];
    return made;
}

+ (instancetype)accompaniedSidebarCellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:7];
    return made;
}

+ (instancetype)accompaniedSidebarSubtitleCellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:8];
    return made;
}

+ (instancetype)sidebarCellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:9];
    return made;
}

+ (instancetype)sidebarSubtitleCellConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:10];
    return made;
}

+ (instancetype)plainHeaderConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:11];
    return made;
}

+ (instancetype)plainFooterConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:12];
    return made;
}

+ (instancetype)groupedHeaderConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:13];
    return made;
}

+ (instancetype)groupedFooterConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:14];
    return made;
}

+ (instancetype)sidebarHeaderConfiguration {
    UIListContentConfiguration *made = [[self alloc] init];
    [made _compatApplyStyle:15];
    return made;
}

@end

#pragma clang diagnostic pop
