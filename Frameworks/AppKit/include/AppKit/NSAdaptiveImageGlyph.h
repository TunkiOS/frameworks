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
NS_SWIFT_SENDABLE
@interface NSAdaptiveImageGlyph : NSObject <NSCopying, NSSecureCoding, CTAdaptiveImageProviding>
/// Makes a glyph of image content; nil here, as no content can be read.
- (instancetype)initWithImageContent:(NSData *)imageContent NS_DESIGNATED_INITIALIZER;
/// Reads a glyph from an archive; nil here, as no content can be read.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The image data kept.
@property (readonly) NSData *imageContent;
/// The identifier the content carries.
@property (readonly) NSString *contentIdentifier;
/// The description of the picture the content carries.
@property (readonly, copy) NSString *contentDescription;
/// The type of the content: HEIC.
@property (class, readonly) UTType *contentType;
@end

#endif

NS_ASSUME_NONNULL_END
