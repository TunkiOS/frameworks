#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

NS_ASSUME_NONNULL_BEGIN

/// The attribute that holds an adaptive image glyph. UIFoundation defines it, and UIKit re-exports it.
extern NSAttributedStringKey const NSAdaptiveImageGlyphAttributeName API_AVAILABLE(ios(18.0), macCatalyst(18.0));

/// A picture that sits in text like a character, drawn at the text's size. Its content is an image in the adaptive
/// image glyph format, whose layout is not published. The class is UIFoundation's, which accepts no content: making a
/// glyph gives nil, whatever the SDK's nullability says.
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(18.0), macCatalyst(18.0))
@interface NSAdaptiveImageGlyph : NSObject <NSCopying, NSSecureCoding, CTAdaptiveImageProviding>
/// Makes a glyph of image content; nil here, as no content can be read.
- (instancetype)initWithImageContent:(NSData *)imageContent NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// Reads a glyph from an archive; nil here, as no content can be read.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(18.0), macCatalyst(18.0));
- (instancetype)init NS_UNAVAILABLE;
/// The image content the glyph was made with.
@property (readonly) NSData *imageContent API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// The identifier the content carries.
@property (readonly) NSString *contentIdentifier API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// The description of the picture the content carries.
@property (readonly, copy) NSString *contentDescription API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// The type of image content: HEIC.
@property (class, readonly) UTType *contentType API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@end

/// Attributed strings holding an adaptive image glyph.
@interface NSAttributedString (NSAttributedStringAdaptiveImageGlyphConveniences)
/// A one-character string, the object replacement character, carrying the glyph and the attributes.
+ (instancetype)attributedStringWithAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@end

NS_ASSUME_NONNULL_END
