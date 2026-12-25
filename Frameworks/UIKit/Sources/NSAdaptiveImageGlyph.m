#import <UIKit/UIKit.h>

// The adaptive image glyph is UIFoundation's class; the attributed string that
// holds one is made here.

@implementation NSAttributedString (NSAttributedStringAdaptiveImageGlyphConveniences)

+ (instancetype)attributedStringWithAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    NSMutableDictionary *all = [NSMutableDictionary dictionaryWithDictionary:attributes];
    if (adaptiveImageGlyph != nil) all[NSAdaptiveImageGlyphAttributeName] = adaptiveImageGlyph;
    unichar replacement = 0xFFFC;
    return [[self alloc] initWithString:[NSString stringWithCharacters:&replacement length:1] attributes:all];
}

@end
