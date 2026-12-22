#import <AppKit/NSImageRep.h>

NS_ASSUME_NONNULL_BEGIN

/// A picture in Apple's older PICT format, drawn through the image reader.
/// It keeps the picture without the 512 byte file header and its frame.
API_UNAVAILABLE(macCatalyst)
@interface NSPICTImageRep : NSImageRep
/// A representation of the PICT data, or nil when it is not a picture.
+ (nullable instancetype)imageRepWithData:(NSData *)pictData;
/// Reads the PICT data, with or without its file header; nil when it is not a picture.
- (nullable instancetype)initWithData:(NSData *)pictData;
/// The picture's data, without the file header.
@property (readonly, copy) NSData *PICTRepresentation;
/// The picture's frame: its left and top corner, then its width and height.
@property (readonly) NSRect boundingBox;
@end

/// Reading any representation from an archive. Declared after every
/// representation class so that the classes written in Swift inherit it
/// rather than each having to declare their own.
@interface NSImageRep (NSImageRepServicesCoding)
/// A representation read from an archive: its size, pixels, sample size, alpha, color space and layout direction.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
