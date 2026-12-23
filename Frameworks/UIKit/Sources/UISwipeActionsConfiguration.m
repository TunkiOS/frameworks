#import <UIKit/UISwipeActionsConfiguration.h>
#import <UIKit/UITableViewRowAction.h>

// The class factories make an instance of the class they are sent to, so they are written here.

@implementation UIContextualAction (UIContextualActionFactories)

+ (instancetype)contextualActionWithStyle:(UIContextualActionStyle)style title:(NSString *)title handler:(UIContextualActionHandler)handler {
    UIContextualAction *action = [[self alloc] init];
    [action _compatConfigureWithStyle:style title:title handler:handler];
    return action;
}

@end

@implementation UISwipeActionsConfiguration (UISwipeActionsConfigurationFactories)

+ (instancetype)configurationWithActions:(NSArray<UIContextualAction *> *)actions {
    UISwipeActionsConfiguration *configuration = [[self alloc] init];
    [configuration _compatConfigureWithActions:[actions copy]];
    return configuration;
}

@end

@implementation UITableViewRowAction (UITableViewRowActionFactories)

+ (instancetype)rowActionWithStyle:(UITableViewRowActionStyle)style title:(NSString *)title handler:(void (^)(UITableViewRowAction *, NSIndexPath *))handler {
    UITableViewRowAction *action = [[self alloc] init];
    [action _compatConfigureWithStyle:style title:title handler:handler];
    return action;
}

@end
