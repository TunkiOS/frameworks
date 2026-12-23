#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

NS_ASSUME_NONNULL_BEGIN

/// A picture that sits in text like a character, drawn at the text's size. Its content is an image in the adaptive
/// image glyph format, whose layout is not published; no content is accepted here, so making one gives nil.
NS_SWIFT_SENDABLE
@interface NSAdaptiveImageGlyph : NSObject <NSCopying, NSSecureCoding, CTAdaptiveImageProviding>
/// Makes a glyph of image content; nil here, as no content can be read.
- (instancetype)initWithImageContent:(NSData *)imageContent NS_DESIGNATED_INITIALIZER;
/// Reads a glyph from an archive; nil here, as no content can be read.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The image content the glyph was made with.
@property (readonly) NSData *imageContent;
/// The identifier the content carries.
@property (readonly) NSString *contentIdentifier;
/// The description of the picture the content carries.
@property (readonly, copy) NSString *contentDescription;
/// The type of image content: HEIC.
@property (class, readonly) UTType *contentType;
@end

/// Attributed strings holding an adaptive image glyph.
@interface NSAttributedString (NSAttributedStringAdaptiveImageGlyphConveniences)
/// A one-character string, the object replacement character, carrying the glyph and the attributes.
+ (instancetype)attributedStringWithAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes;
@end

NS_ASSUME_NONNULL_END
