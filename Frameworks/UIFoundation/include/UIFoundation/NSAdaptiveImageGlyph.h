#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

NS_ASSUME_NONNULL_BEGIN

/// A picture set among text like a glyph: image data that holds it at several sizes.
@interface NSAdaptiveImageGlyph : NSObject <NSCopying, NSSecureCoding, CTAdaptiveImageProviding>
/// A glyph of the data, or nil when the data is not such an image.
- (nullable instancetype)initWithImageContent:(NSData *)imageContent NS_DESIGNATED_INITIALIZER;
/// Reads a glyph's data from an archive, or gives nil when it is not such an image.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The image data.
@property (readonly) NSData *imageContent;
/// A name that is the same for the same data.
@property (readonly) NSString *contentIdentifier;
/// The description the image carries of itself.
@property (readonly, copy) NSString *contentDescription;
/// The type of the image data.
@property (class, readonly) UTType *contentType;
@end

NS_ASSUME_NONNULL_END
