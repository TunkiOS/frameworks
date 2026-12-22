#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The row action's factory, which Swift imports as an initializer and so
// cannot write as a class method.

@implementation NSTableViewRowAction (NSTableViewRowActionFactory)
+ (instancetype)rowActionWithStyle:(NSTableViewRowActionStyle)style title:(NSString *)title handler:(void (^)(NSTableViewRowAction *, NSInteger))handler {
    NSTableViewRowAction *action = [[self alloc] init];
    [action _compatSetStyle:style title:title handler:handler];
    return action;
}
@end
#endif
