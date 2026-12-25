#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// An image that sits in text as one glyph, sized to the font around it.
/// Its content is an image in the adaptive image glyph format, whose layout
/// is not published. The class is UIFoundation's, which accepts no content:
/// making a glyph gives nil, whatever the SDK's nullability says.
API_UNAVAILABLE(macCatalyst) @interface NSAdaptiveImageGlyph : NSObject <CTAdaptiveImageProviding, NSCopying, NSSecureCoding>
/// Makes a glyph of image content; nil here, as no content can be read.
- (nonnull instancetype)initWithImageContent:(nonnull NSData *)imageContent API_UNAVAILABLE(macCatalyst);
/// Reads a glyph from an archive; nil here, as no content can be read.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// The image data kept.
@property(readonly) NSData * _Nonnull imageContent API_UNAVAILABLE(macCatalyst);
/// The identifier the content carries.
@property(readonly) NSString * _Nonnull contentIdentifier API_UNAVAILABLE(macCatalyst);
/// The description of the picture the content carries.
@property(readonly, copy) NSString * _Nonnull contentDescription API_UNAVAILABLE(macCatalyst);
/// The type of the content: HEIC.
@property(readonly, class) UTType * _Nonnull contentType API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
