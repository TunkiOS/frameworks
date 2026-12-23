#import <UIKit/UIKit.h>

// The font-taking string drawing methods, over the attribute-based ones.
// Expectations were recorded from the system's UIKit on Mac Catalyst 27.0
// and are pinned by Tests/TextInputTests.swift.

#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// The attributes of a font and a paragraph laid out with a line break mode and an alignment.
static NSDictionary<NSAttributedStringKey, id> *UIKitCompatFontAttributes(UIFont *font, NSLineBreakMode mode, NSTextAlignment alignment) {
    NSMutableParagraphStyle *style = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
    style.lineBreakMode = mode;
    style.alignment = alignment;
    return @{ @"NSFont": font, @"NSParagraphStyle": style };
}

/// The size of one line of the string in a width, cut by the line break mode.
static CGSize UIKitCompatLineSize(NSString *string, UIFont *font, CGFloat width, NSLineBreakMode mode) {
    NSDictionary *attributes = UIKitCompatFontAttributes(font, mode, NSTextAlignmentNatural);
    CGSize whole = [string sizeWithAttributes:attributes];
    if (whole.width <= width) return whole;
    CGRect cut = [string boundingRectWithSize:CGSizeMake(width, font.lineHeight)
                                      options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingTruncatesLastVisibleLine
                                   attributes:attributes context:nil];
    return CGSizeMake(MIN(cut.size.width, width), whole.height);
}

/// The largest font from the font's size down to the smallest size whose line fits the width.
static UIFont *UIKitCompatShrunkFont(NSString *string, UIFont *font, CGFloat minFontSize, CGFloat width) {
    UIFont *shrunk = font;
    for (CGFloat size = font.pointSize; size > minFontSize; size -= 1) {
        shrunk = [font fontWithSize:size];
        if ([string sizeWithAttributes:@{ @"NSFont": shrunk }].width <= width) return shrunk;
    }
    return [font fontWithSize:MIN(minFontSize, font.pointSize)];
}

@implementation NSString (UIStringDrawingDeprecated)

/// QUIRK: a string with no font has no size, and the width of one line is rounded up while its height is not;
/// observed on Mac Catalyst 27.0, pinned by TextInputTests.
- (CGSize)sizeWithFont:(UIFont *)font {
    if (font == nil) return CGSizeZero;
    CGSize size = [self sizeWithAttributes:@{ @"NSFont": font }];
    return CGSizeMake(ceil(size.width), size.height);
}

- (CGSize)sizeWithFont:(UIFont *)font forWidth:(CGFloat)width lineBreakMode:(NSLineBreakMode)lineBreakMode {
    if (font == nil) return CGSizeZero;
    CGSize size = UIKitCompatLineSize(self, font, width, lineBreakMode);
    return CGSizeMake(ceil(size.width), size.height);
}

- (CGSize)drawAtPoint:(CGPoint)point withFont:(UIFont *)font {
    if (font == nil) return CGSizeZero;
    NSDictionary *attributes = @{ @"NSFont": font };
    [self drawAtPoint:point withAttributes:attributes];
    return [self sizeWithAttributes:attributes];
}

- (CGSize)drawAtPoint:(CGPoint)point forWidth:(CGFloat)width withFont:(UIFont *)font lineBreakMode:(NSLineBreakMode)lineBreakMode {
    if (font == nil) return CGSizeZero;
    CGSize size = UIKitCompatLineSize(self, font, width, lineBreakMode);
    [self drawInRect:CGRectMake(point.x, point.y, width, size.height) withAttributes:UIKitCompatFontAttributes(font, lineBreakMode, NSTextAlignmentNatural)];
    return size;
}

- (CGSize)sizeWithFont:(UIFont *)font constrainedToSize:(CGSize)size {
    return [self sizeWithFont:font constrainedToSize:size lineBreakMode:NSLineBreakByWordWrapping];
}

- (CGSize)sizeWithFont:(UIFont *)font constrainedToSize:(CGSize)size lineBreakMode:(NSLineBreakMode)lineBreakMode {
    if (font == nil) return CGSizeZero;
    CGRect rect = [self boundingRectWithSize:size
                                     options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingTruncatesLastVisibleLine
                                  attributes:UIKitCompatFontAttributes(font, lineBreakMode, NSTextAlignmentNatural) context:nil];
    return CGSizeMake(MIN(rect.size.width, size.width), MIN(rect.size.height, size.height));
}

- (CGSize)drawInRect:(CGRect)rect withFont:(UIFont *)font {
    return [self drawInRect:rect withFont:font lineBreakMode:NSLineBreakByWordWrapping alignment:NSTextAlignmentNatural];
}

- (CGSize)drawInRect:(CGRect)rect withFont:(UIFont *)font lineBreakMode:(NSLineBreakMode)lineBreakMode {
    return [self drawInRect:rect withFont:font lineBreakMode:lineBreakMode alignment:NSTextAlignmentNatural];
}

- (CGSize)drawInRect:(CGRect)rect withFont:(UIFont *)font lineBreakMode:(NSLineBreakMode)lineBreakMode alignment:(NSTextAlignment)alignment {
    if (font == nil) return CGSizeZero;
    NSDictionary *attributes = UIKitCompatFontAttributes(font, lineBreakMode, alignment);
    [self drawWithRect:rect options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingTruncatesLastVisibleLine attributes:attributes context:nil];
    return [self sizeWithFont:font constrainedToSize:rect.size lineBreakMode:lineBreakMode];
}

- (CGSize)sizeWithFont:(UIFont *)font minFontSize:(CGFloat)minFontSize actualFontSize:(CGFloat *)actualFontSize forWidth:(CGFloat)width lineBreakMode:(NSLineBreakMode)lineBreakMode {
    if (font == nil) return CGSizeZero;
    UIFont *shrunk = UIKitCompatShrunkFont(self, font, minFontSize, width);
    if (actualFontSize != NULL) *actualFontSize = shrunk.pointSize;
    return UIKitCompatLineSize(self, shrunk, width, lineBreakMode);
}

- (CGSize)drawAtPoint:(CGPoint)point forWidth:(CGFloat)width withFont:(UIFont *)font fontSize:(CGFloat)fontSize lineBreakMode:(NSLineBreakMode)lineBreakMode baselineAdjustment:(UIBaselineAdjustment)baselineAdjustment {
    if (font == nil) return CGSizeZero;
    return [self drawAtPoint:point forWidth:width withFont:[font fontWithSize:fontSize] lineBreakMode:lineBreakMode];
}

- (CGSize)drawAtPoint:(CGPoint)point forWidth:(CGFloat)width withFont:(UIFont *)font minFontSize:(CGFloat)minFontSize actualFontSize:(CGFloat *)actualFontSize lineBreakMode:(NSLineBreakMode)lineBreakMode baselineAdjustment:(UIBaselineAdjustment)baselineAdjustment {
    if (font == nil) return CGSizeZero;
    UIFont *shrunk = UIKitCompatShrunkFont(self, font, minFontSize, width);
    if (actualFontSize != NULL) *actualFontSize = shrunk.pointSize;
    return [self drawAtPoint:point forWidth:width withFont:shrunk lineBreakMode:lineBreakMode];
}

@end
