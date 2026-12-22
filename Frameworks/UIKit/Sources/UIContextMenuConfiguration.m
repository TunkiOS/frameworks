#import <UIKit/UIContextMenuConfiguration.h>

// Swift imports the factory as an initializer, so it is written here.
@implementation UIContextMenuConfiguration (UIContextMenuConfigurationFactories)

+ (instancetype)configurationWithIdentifier:(id<NSCopying>)identifier previewProvider:(UIContextMenuContentPreviewProvider)previewProvider actionProvider:(UIContextMenuActionProvider)actionProvider {
    return [[self alloc] initWithCompatIdentifier:identifier previewProvider:previewProvider actionProvider:actionProvider];
}

@end
