#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// An image that sits in text as one glyph, sized to the font around it.
/// Its content is a HEIC image holding the picture at several sizes; data
/// that is not such an image is not kept.
API_UNAVAILABLE(macCatalyst) @interface NSAdaptiveImageGlyph : NSObject <CTAdaptiveImageProviding, NSCopying, NSSecureCoding>
/// Makes a glyph of the image data; the content is empty when the data is not a HEIC image with more than one size.
- (nonnull instancetype)initWithImageContent:(nonnull NSData *)imageContent API_UNAVAILABLE(macCatalyst);
/// Reads a glyph from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// The image data kept.
@property(readonly) NSData * _Nonnull imageContent API_UNAVAILABLE(macCatalyst);
/// A name for the content, the same for the same data; empty without content.
@property(readonly) NSString * _Nonnull contentIdentifier API_UNAVAILABLE(macCatalyst);
/// The description the image carries, or the empty string.
@property(readonly, copy) NSString * _Nonnull contentDescription API_UNAVAILABLE(macCatalyst);
/// The type of the content: HEIC.
@property(readonly, class) UTType * _Nonnull contentType API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
