#import <TargetConditionals.h>
#import <UIKit/UIKit.h>

// Factories written in Objective-C, so that Swift sees them as initializers,
// as it does the system's, and so that each makes an instance of the class it
// is sent to. The font factories hand on to the Swift bodies behind the private
// selectors declared here.

NS_ASSUME_NONNULL_BEGIN

@interface UIFont (FactoryBodies)
+ (UIFont *)_compatFontWithDescriptor:(UIFontDescriptor *)descriptor size:(CGFloat)pointSize;
+ (nullable UIFont *)_compatFontWithName:(NSString *)fontName size:(CGFloat)fontSize;
@end

@implementation UIFont (UIFontDescriptorFactories)

+ (nullable UIFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize {
    return [UIFont _compatFontWithName:fontName size:fontSize];
}

+ (UIFont *)fontWithDescriptor:(UIFontDescriptor *)descriptor size:(CGFloat)pointSize {
    return [UIFont _compatFontWithDescriptor:descriptor size:pointSize];
}

@end

@implementation UIFontDescriptor (UIFontDescriptorFactories)

+ (UIFontDescriptor *)fontDescriptorWithFontAttributes:(NSDictionary<UIFontDescriptorAttributeName, id> *)attributes {
    return [[self alloc] initWithFontAttributes:attributes];
}

+ (UIFontDescriptor *)fontDescriptorWithName:(NSString *)fontName size:(CGFloat)size {
    return [[self alloc] initWithFontAttributes:@{ @"NSFontNameAttribute": fontName, @"NSFontSizeAttribute": @(size) }];
}

+ (UIFontDescriptor *)fontDescriptorWithName:(NSString *)fontName matrix:(CGAffineTransform)matrix {
    NSValue *value = [NSValue valueWithBytes:&matrix objCType:@encode(CGAffineTransform)];
    return [[self alloc] initWithFontAttributes:@{ @"NSFontNameAttribute": fontName, @"NSFontMatrixAttribute": value }];
}

@end

@implementation UIFontMetrics (UIFontMetricsFactories)

+ (instancetype)metricsForTextStyle:(UIFontTextStyle)textStyle {
    return [[self alloc] initForTextStyle:textStyle];
}

@end

NS_ASSUME_NONNULL_END

// UILabel's sizing properties that iOS 6 and 7 replaced. Swift does not see
// them, so they are written here, kept with the label; the label reads the
// smallest font size back through `_compatMinimumFontSize` when it shrinks
// its text. Mac Catalyst never had them.
#if !TARGET_OS_MACCATALYST
#import <objc/runtime.h>

static char UILabelMinimumFontSizeKey, UILabelLetterSpacingKey;

@implementation UILabel (UIKitTextDeprecatedSizing)

- (CGFloat)minimumFontSize {
    return [objc_getAssociatedObject(self, &UILabelMinimumFontSizeKey) doubleValue];
}

- (void)setMinimumFontSize:(CGFloat)minimumFontSize {
    objc_setAssociatedObject(self, &UILabelMinimumFontSizeKey, @(minimumFontSize), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)adjustsLetterSpacingToFitWidth {
    return [objc_getAssociatedObject(self, &UILabelLetterSpacingKey) boolValue];
}

- (void)setAdjustsLetterSpacingToFitWidth:(BOOL)adjusts {
    objc_setAssociatedObject(self, &UILabelLetterSpacingKey, @(adjusts), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (id)_compatMinimumFontSize {
    return @([self minimumFontSize]);
}

@end
#endif

@implementation NSTextListElement (NSTextListElementFactories)

// QUIRK: empty contents are as none here, though not in the initializer. With no marker attributes and no children
// either, the system answers nil, though that is declared as never nil; here it is an item that stands for nothing.
// Observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
+ (instancetype)textListElementWithContents:(NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)markerAttributes textList:(NSTextList *)textList childElements:(nullable NSArray<NSTextListElement *> *)children {
    return [[self alloc] initWithParentElement:nil textList:textList contents:contents.length > 0 ? contents : nil markerAttributes:markerAttributes childElements:children];
}

// An item holding the children; at a nesting level past zero, that many items
// with no contents go between, each holding the next, so the children sit one
// level further down for each.
+ (nullable instancetype)textListElementWithChildElements:(NSArray<NSTextListElement *> *)children textList:(NSTextList *)textList nestingLevel:(NSInteger)nestingLevel {
    if (children.count == 0 || nestingLevel < 0) return nil;
    NSArray<NSTextListElement *> *inner = children;
    for (NSInteger level = 0; level < nestingLevel; level++) {
        inner = @[[[NSTextListElement alloc] initWithParentElement:nil textList:textList contents:nil markerAttributes:nil childElements:inner]];
    }
    return [[self alloc] initWithParentElement:nil textList:textList contents:nil markerAttributes:nil childElements:inner];
}

@end

// A text view's delegate is its scroll view's delegate, of the text view's type.
@implementation UITextView (UITextViewDelegateProperty)

- (nullable id<UITextViewDelegate>)delegate {
    return (id<UITextViewDelegate>)[super delegate];
}

- (void)setDelegate:(nullable id<UITextViewDelegate>)delegate {
    [super setDelegate:delegate];
}

@end

// A text view on TextKit 1 is made with a container that already has a
// layout manager and text storage; with nil the view makes TextKit 2's.
@implementation UITextView (UITextViewFactories)

+ (instancetype)textViewUsingTextLayoutManager:(BOOL)usingTextLayoutManager {
    if (usingTextLayoutManager) return [[self alloc] initWithFrame:CGRectZero textContainer:nil];
    NSTextContainer *container = [[NSTextContainer alloc] initWithSize:CGSizeMake(0, CGFLOAT_MAX)];
    // The container follows the width of a view that is given its frame later, as one the view makes does.
    container.widthTracksTextView = YES;
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];
    [layoutManager addTextContainer:container];
    NSTextStorage *storage = [[NSTextStorage alloc] init];
    [storage addLayoutManager:layoutManager];
    return [[self alloc] initWithFrame:CGRectZero textContainer:container];
}

@end
