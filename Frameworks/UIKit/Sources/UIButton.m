#import <UIKit/UIButton.h>

// Factories returning instancetype are written here, over the Swift initializers.
@implementation UIButton (UIButtonFactories)

- (instancetype)initWithFrame:(CGRect)frame primaryAction:(UIAction *)primaryAction {
    self = [self initWithFrame:frame];
    if (self != nil && primaryAction != nil) {
        [self addAction:primaryAction forControlEvents:UIControlEventPrimaryActionTriggered];
        [self _compatShowAction:primaryAction];
    }
    return self;
}

+ (instancetype)buttonWithType:(UIButtonType)buttonType {
    UIButton *button = [[self alloc] initWithFrame:CGRectZero];
    [button _compatSetButtonType:buttonType == UIButtonTypeRoundedRect ? UIButtonTypeSystem : buttonType];
    return button;
}

+ (instancetype)systemButtonWithImage:(UIImage *)image target:(id)target action:(SEL)action {
    UIButton *button = [self buttonWithType:UIButtonTypeSystem];
    [button setImage:image forState:UIControlStateNormal];
    if (action != NULL) [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

+ (instancetype)systemButtonWithPrimaryAction:(UIAction *)primaryAction {
    return [self buttonWithType:UIButtonTypeSystem primaryAction:primaryAction];
}

+ (instancetype)buttonWithType:(UIButtonType)buttonType primaryAction:(UIAction *)primaryAction {
    UIButton *button = [[self alloc] initWithFrame:CGRectZero primaryAction:primaryAction];
    [button _compatSetButtonType:buttonType == UIButtonTypeRoundedRect ? UIButtonTypeSystem : buttonType];
    return button;
}

+ (instancetype)buttonWithConfiguration:(UIButtonConfiguration *)configuration primaryAction:(UIAction *)primaryAction {
    UIButton *button = [self buttonWithType:UIButtonTypeSystem primaryAction:primaryAction];
    button.configuration = configuration;
    return button;
}

@end

// Swift cannot see these on Mac Catalyst, where they were never available.
@implementation UIButton (UIButtonDeprecated)

- (UIFont *)font { return self._compatTitleFont; }
- (void)setFont:(UIFont *)font { self._compatTitleFont = font; }
- (NSLineBreakMode)lineBreakMode { return self._compatTitleLineBreakMode; }
- (void)setLineBreakMode:(NSLineBreakMode)mode { self._compatTitleLineBreakMode = mode; }
- (CGSize)titleShadowOffset { return self._compatTitleShadowOffset; }
- (void)setTitleShadowOffset:(CGSize)offset { self._compatTitleShadowOffset = offset; }

@end
