#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift sees these factories as initializers, and an @implementation in Swift
// gives the class an instance method of the name instead of the factory.

/// A string of the one character that stands for an attachment, with the attributes and one more.
static NSAttributedString *AttachmentCharacter(Class type, NSDictionary<NSAttributedStringKey, id> *attributes, NSAttributedStringKey key, id value) {
    NSMutableDictionary<NSAttributedStringKey, id> *all = [NSMutableDictionary dictionaryWithDictionary:attributes];
    if (value != nil) all[key] = value;
    unichar character = NSAttachmentCharacter;
    return [[type alloc] initWithString:[NSString stringWithCharacters:&character length:1] attributes:all];
}

@implementation NSAttributedString (NSAttributedStringAttachmentAttributes)

+ (instancetype)attributedStringWithAttachment:(NSTextAttachment *)attachment attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    return AttachmentCharacter(self, attributes, NSAttachmentAttributeName, attachment);
}

@end

@implementation NSAttributedString (NSAttributedStringAdaptiveImageGlyphConveniences)

+ (instancetype)attributedStringWithAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    return AttachmentCharacter(self, attributes, NSAdaptiveImageGlyphAttributeName, adaptiveImageGlyph);
}

@end
#endif
