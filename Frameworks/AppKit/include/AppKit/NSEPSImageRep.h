#import <AppKit/NSImageRep.h>

NS_ASSUME_NONNULL_BEGIN

/// An Encapsulated PostScript picture. None can be made any more.
API_DEPRECATED("`NSEPSImageRep` instances cannot be created on macOS 14.0 and later", macos(10.0, 14.0))
@interface NSEPSImageRep : NSImageRep

/// Always nil: PostScript is not read.
+ (nullable instancetype)imageRepWithData:(NSData *)epsData;
/// Always nil: PostScript is not read.
- (nullable instancetype)initWithData:(NSData *)epsData;
/// The PostScript bounding box.
@property (readonly) NSRect boundingBox;
/// The PostScript data.
@property (readonly, copy) NSData *EPSRepresentation;
/// Does nothing.
- (void)prepareGState API_DEPRECATED("", macos(10.0, 10.10));

@end

NS_ASSUME_NONNULL_END
