#import <UIKit/UIKit.h>

// The class factories of the text editing classes, over the designated
// initializers their Swift implementations give.

#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation UIEditMenuConfiguration (UIEditMenuConfigurationFactories)

+ (instancetype)configurationWithIdentifier:(id<NSCopying>)identifier sourcePoint:(CGPoint)sourcePoint {
    return [[self alloc] initWithCompatIdentifier:identifier sourcePoint:sourcePoint];
}

@end

@implementation UITextInputPasswordRules (UITextInputPasswordRulesFactories)

+ (instancetype)passwordRulesWithDescriptor:(NSString *)passwordRulesDescriptor {
    return [[self alloc] initWithCompatDescriptor:passwordRulesDescriptor];
}

@end

@implementation UITextInputMode (UITextInputModeCurrent)

+ (UITextInputMode *)currentInputMode {
    return [self activeInputModes].firstObject;
}

@end

@implementation UISearchToken (UISearchTokenFactories)

+ (UISearchToken *)tokenWithIcon:(UIImage *)icon text:(NSString *)text {
    return [[self alloc] initWithCompatIcon:icon text:text];
}

@end

@implementation NSTextAttachment (NSTextAttachmentFactories)

+ (NSTextAttachment *)textAttachmentWithImage:(UIImage *)image {
    NSTextAttachment *attachment = [[self alloc] initWithData:nil ofType:nil];
    attachment.image = image;
    return attachment;
}

@end

@implementation NSAttributedString (NSAttributedStringAttachmentConveniences)

+ (NSAttributedString *)attributedStringWithAttachment:(NSTextAttachment *)attachment {
    return [[NSAttributedString alloc] initWithString:@"\uFFFC" attributes:@{ @"NSAttachment": attachment }];
}

+ (instancetype)attributedStringWithAttachment:(NSTextAttachment *)attachment attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    NSMutableDictionary<NSAttributedStringKey, id> *all = [attributes mutableCopy];
    all[@"NSAttachment"] = attachment;
    return [[self alloc] initWithString:@"\uFFFC" attributes:all];
}

@end

@implementation UITextInteraction (UITextInteractionFactories)

+ (instancetype)textInteractionForMode:(UITextInteractionMode)mode {
    return [[self alloc] initWithCompatMode:mode];
}

@end

@implementation UITextFormattingCoordinator (UITextFormattingCoordinatorFactories)

+ (instancetype)textFormattingCoordinatorForWindowScene:(UIWindowScene *)windowScene {
    static NSMapTable<UIWindowScene *, UITextFormattingCoordinator *> *coordinators;
    if (coordinators == nil) coordinators = [NSMapTable weakToStrongObjectsMapTable];
    UITextFormattingCoordinator *coordinator = [coordinators objectForKey:windowScene];
    if (coordinator == nil) {
        coordinator = [[self alloc] initWithWindowScene:windowScene];
        [coordinators setObject:coordinator forKey:windowScene];
    }
    return coordinator;
}

@end

@implementation UITextView (UITextViewFindDecorations)

- (void)clearAllDecoratedFoundText {
    SEL clear = NSSelectorFromString(@"_compatClearAllDecoratedFoundText");
    ((void (*)(id, SEL))[self methodForSelector:clear])(self, clear);
}

@end

@interface UITextItemMenuPreview ()
/// The view shown, or nil for the default preview.
@property (nonatomic, strong, nullable) UIView *compatView;
@end

@implementation UITextItemMenuPreview

+ (instancetype)defaultPreview {
    return [[self alloc] initWithCompatView:nil];
}

- (instancetype)initWithView:(UIView *)view {
    return [self initWithCompatView:view];
}

/// Makes a preview of a view, or the default preview for nil.
- (instancetype)initWithCompatView:(nullable UIView *)view {
    if ((self = [super init])) _compatView = view;
    return self;
}

@end

@interface UITextItemMenuConfiguration ()
/// The preview shown with the menu, or nil for none.
@property (nonatomic, strong, nullable) UITextItemMenuPreview *compatPreview;
/// The menu shown.
@property (nonatomic, strong) UIMenu *compatMenu;
@end

@implementation UITextItemMenuConfiguration

+ (instancetype)configurationWithMenu:(UIMenu *)menu {
    return [self configurationWithPreview:[UITextItemMenuPreview defaultPreview] menu:menu];
}

+ (instancetype)configurationWithPreview:(UITextItemMenuPreview *)preview menu:(UIMenu *)menu {
    UITextItemMenuConfiguration *configuration = [[self alloc] initForCompatibility];
    configuration.compatPreview = preview;
    configuration.compatMenu = menu;
    return configuration;
}

/// Makes an empty configuration; -init is unavailable to callers.
- (instancetype)initForCompatibility {
    return [super init];
}

@end

@implementation NSMutableAttributedString (NSAttributedStringAttributeFixing)

- (void)fixAttributesInRange:(NSRange)range {
    NSString *string = self.string;
    NSMutableArray<NSValue *> *stray = [NSMutableArray array];
    [self enumerateAttribute:@"NSAttachment" inRange:range options:0 usingBlock:^(id value, NSRange run, BOOL *stop) {
        if (value == nil) return;
        for (NSUInteger index = run.location; index < NSMaxRange(run); index++) {
            if ([string characterAtIndex:index] != 0xFFFC) [stray addObject:[NSValue valueWithRange:NSMakeRange(index, 1)]];
        }
    }];
    for (NSValue *each in stray) [self removeAttribute:@"NSAttachment" range:each.rangeValue];
    // Helvetica 12 is the documented font of text that names none.
    UIFont *fallback = [UIFont fontWithName:@"Helvetica" size:12];
    if (fallback == nil) return;
    [self enumerateAttribute:@"NSFont" inRange:range options:0 usingBlock:^(id value, NSRange run, BOOL *stop) {
        if (value == nil) [self addAttribute:@"NSFont" value:fallback range:run];
    }];
}

@end
