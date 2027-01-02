#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

NS_ASSUME_NONNULL_BEGIN

/// The attribute that holds a glyph in an attributed string. AppKit and UIKit declare it, and re-export it from here.
extern NSAttributedStringKey const NSAdaptiveImageGlyphAttributeName NS_SWIFT_NAME(adaptiveImageGlyph);

/// A picture set among text like a glyph: an image file, usually of several sizes, whose TIFF properties name it.
@interface NSAdaptiveImageGlyph : NSObject <NSCopying, NSSecureCoding, CTAdaptiveImageProviding>
/// A glyph of image content; nil for data that is no image, or an image without a document name.
- (nullable instancetype)initWithImageContent:(NSData *)imageContent NS_DESIGNATED_INITIALIZER;
/// Reads a glyph from an archive; nil where it holds no such content.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The image data.
@property (readonly) NSData *imageContent;
/// The identifier the content carries.
@property (readonly) NSString *contentIdentifier;
/// The description the image carries of itself.
@property (readonly, copy) NSString *contentDescription;
/// The type of the image data.
@property (class, readonly) UTType *contentType;
@end

NS_ASSUME_NONNULL_END
