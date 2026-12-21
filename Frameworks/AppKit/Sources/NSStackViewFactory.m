#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSStackView (NSStackViewFactory)
+ (instancetype)stackViewWithViews:(NSArray<NSView *> *)views {
    NSStackView *stack = [[self alloc] initWithFrame:NSZeroRect];
    for (NSView *view in views) [stack addArrangedSubview:view];
    return stack;
}
@end
#endif
