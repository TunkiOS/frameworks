#import <UIKit/UIEdgeInsets.h>
#import <math.h>

const UIEdgeInsets UIEdgeInsetsZero = {0, 0, 0, 0};
const NSDirectionalEdgeInsets NSDirectionalEdgeInsetsZero = {0, 0, 0, 0};
const UIOffset UIOffsetZero = {0, 0};
const UIFloatRange UIFloatRangeZero = {0, 0};
const UIFloatRange UIFloatRangeInfinite = {-INFINITY, INFINITY};

BOOL UIFloatRangeIsInfinite(UIFloatRange range) {
    return range.minimum == -INFINITY && range.maximum == INFINITY;
}

// One number in a text form: 17 significant digits, so it reads back as the same value.
static NSString *UIKitNumber(CGFloat value) {
    return [NSString stringWithFormat:@"%.17g", (double)value];
}

static NSString *UIKitList(const CGFloat *values, int count, NSString *open, NSString *close) {
    NSMutableString *text = [NSMutableString stringWithString:open];
    for (int i = 0; i < count; i++) {
        if (i > 0) [text appendString:@", "];
        [text appendString:UIKitNumber(values[i])];
    }
    [text appendString:close];
    return text;
}

NSString *NSStringFromCGPoint(CGPoint point) {
    CGFloat v[] = {point.x, point.y};
    return UIKitList(v, 2, @"{", @"}");
}

NSString *NSStringFromCGSize(CGSize size) {
    CGFloat v[] = {size.width, size.height};
    return UIKitList(v, 2, @"{", @"}");
}

NSString *NSStringFromCGRect(CGRect rect) {
    return [NSString stringWithFormat:@"{%@, %@}", NSStringFromCGPoint(rect.origin), NSStringFromCGSize(rect.size)];
}

NSString *NSStringFromCGVector(CGVector vector) {
    CGFloat v[] = {vector.dx, vector.dy};
    return UIKitList(v, 2, @"{", @"}");
}

NSString *NSStringFromCGAffineTransform(CGAffineTransform t) {
    CGFloat v[] = {t.a, t.b, t.c, t.d, t.tx, t.ty};
    return UIKitList(v, 6, @"[", @"]");
}

NSString *NSStringFromUIEdgeInsets(UIEdgeInsets insets) {
    CGFloat v[] = {insets.top, insets.left, insets.bottom, insets.right};
    return UIKitList(v, 4, @"{", @"}");
}

NSString *NSStringFromDirectionalEdgeInsets(NSDirectionalEdgeInsets insets) {
    CGFloat v[] = {insets.top, insets.leading, insets.bottom, insets.trailing};
    return UIKitList(v, 4, @"{", @"}");
}

NSString *NSStringFromUIOffset(UIOffset offset) {
    CGFloat v[] = {offset.horizontal, offset.vertical};
    return UIKitList(v, 2, @"{", @"}");
}

// Reads a flat group: optional whitespace, an opening brace or bracket, then
// comma separated numbers up to the first closing brace or bracket. At least
// `count` numbers are needed; later ones are ignored. `next` receives the
// index after the closing character.
static BOOL UIKitReadGroup(NSString *string, NSUInteger from, int count, CGFloat *out, NSUInteger *next) {
    NSUInteger length = string.length;
    NSUInteger i = from;
    while (i < length && [[NSCharacterSet whitespaceAndNewlineCharacterSet] characterIsMember:[string characterAtIndex:i]]) i++;
    if (i >= length) return NO;
    unichar open = [string characterAtIndex:i];
    if (open != '{' && open != '[') return NO;
    NSRange close = [string rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@"}]"]
                                            options:0
                                              range:NSMakeRange(i + 1, length - i - 1)];
    if (close.location == NSNotFound) return NO;
    NSString *inside = [string substringWithRange:NSMakeRange(i + 1, close.location - i - 1)];
    NSArray<NSString *> *parts = [inside componentsSeparatedByString:@","];
    if ((int)parts.count < count) return NO;
    for (int n = 0; n < count; n++) out[n] = [parts[n] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]].doubleValue;
    if (next) *next = close.location + 1;
    return YES;
}

static BOOL UIKitReadChar(NSString *string, NSUInteger *index, unichar expected) {
    NSUInteger i = *index;
    while (i < string.length && [[NSCharacterSet whitespaceAndNewlineCharacterSet] characterIsMember:[string characterAtIndex:i]]) i++;
    if (i >= string.length || [string characterAtIndex:i] != expected) return NO;
    *index = i + 1;
    return YES;
}

CGPoint CGPointFromString(NSString *string) {
    CGFloat v[2];
    if (!UIKitReadGroup(string, 0, 2, v, NULL)) return CGPointZero;
    return CGPointMake(v[0], v[1]);
}

CGSize CGSizeFromString(NSString *string) {
    CGFloat v[2];
    if (!UIKitReadGroup(string, 0, 2, v, NULL)) return CGSizeZero;
    return CGSizeMake(v[0], v[1]);
}

CGRect CGRectFromString(NSString *string) {
    NSUInteger i = 0;
    CGFloat origin[2], size[2];
    if (!UIKitReadChar(string, &i, '{')) return CGRectZero;
    if (!UIKitReadGroup(string, i, 2, origin, &i)) return CGRectZero;
    if (!UIKitReadChar(string, &i, ',')) return CGRectZero;
    if (!UIKitReadGroup(string, i, 2, size, &i)) return CGRectZero;
    if (!UIKitReadChar(string, &i, '}')) return CGRectZero;
    return CGRectMake(origin[0], origin[1], size[0], size[1]);
}

CGVector CGVectorFromString(NSString *string) {
    CGFloat v[2];
    if (!UIKitReadGroup(string, 0, 2, v, NULL)) return CGVectorMake(0, 0);
    return CGVectorMake(v[0], v[1]);
}

CGAffineTransform CGAffineTransformFromString(NSString *string) {
    CGFloat v[6];
    if (!UIKitReadGroup(string, 0, 6, v, NULL)) return CGAffineTransformIdentity;
    return CGAffineTransformMake(v[0], v[1], v[2], v[3], v[4], v[5]);
}

UIEdgeInsets UIEdgeInsetsFromString(NSString *string) {
    CGFloat v[4];
    if (!UIKitReadGroup(string, 0, 4, v, NULL)) return UIEdgeInsetsZero;
    return UIEdgeInsetsMake(v[0], v[1], v[2], v[3]);
}

NSDirectionalEdgeInsets NSDirectionalEdgeInsetsFromString(NSString *string) {
    CGFloat v[4];
    if (!UIKitReadGroup(string, 0, 4, v, NULL)) return NSDirectionalEdgeInsetsZero;
    return NSDirectionalEdgeInsetsMake(v[0], v[1], v[2], v[3]);
}

UIOffset UIOffsetFromString(NSString *string) {
    CGFloat v[2];
    if (!UIKitReadGroup(string, 0, 2, v, NULL)) return UIOffsetZero;
    return UIOffsetMake(v[0], v[1]);
}
