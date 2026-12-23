#import <UIKit/UIKit.h>

// Adaptive image glyphs. The content format is not published, so no content
// is accepted. Expectations were recorded from the system's UIKit on Mac
// Catalyst 27.0 and are pinned by Tests/TextInputTests.swift.

@implementation NSAdaptiveImageGlyph {
    NSData *_imageContent;
    NSString *_contentIdentifier;
    NSString *_contentDescription;
}

/// QUIRK: PNG data, plain HEIC data and other bytes all give nil; observed on Mac Catalyst 27.0, pinned by
/// TextInputTests.
- (instancetype)initWithImageContent:(NSData *)imageContent {
    return nil;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return nil;
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_imageContent forKey:@"NSImageContent"];
}

- (id)copyWithZone:(NSZone *)zone {
    return self;
}

- (NSData *)imageContent {
    return _imageContent;
}

- (NSString *)contentIdentifier {
    return _contentIdentifier;
}

- (NSString *)contentDescription {
    return _contentDescription;
}

+ (UTType *)contentType {
    return UTTypeHEIC;
}

- (CGImageRef)imageForProposedSize:(CGSize)proposedSize scaleFactor:(CGFloat)scaleFactor imageOffset:(out CGPoint *)outImageOffset imageSize:(out CGSize *)outImageSize {
    *outImageOffset = CGPointZero;
    *outImageSize = CGSizeZero;
    return NULL;
}

@end

@implementation NSAttributedString (NSAttributedStringAdaptiveImageGlyphConveniences)

+ (instancetype)attributedStringWithAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes {
    NSMutableDictionary *all = [NSMutableDictionary dictionaryWithDictionary:attributes];
    if (adaptiveImageGlyph != nil) all[NSAdaptiveImageGlyphAttributeName] = adaptiveImageGlyph;
    unichar replacement = 0xFFFC;
    return [[self alloc] initWithString:[NSString stringWithCharacters:&replacement length:1] attributes:all];
}

@end
