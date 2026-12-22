#import <AppKit/NSImageRep.h>

NS_ASSUME_NONNULL_BEGIN

/// A PDF document as an image: one page at a time is the picture.
@interface NSPDFImageRep : NSImageRep

/// A representation of PDF data.
- (nullable instancetype)initWithData:(NSData *)pdfData;
/// The PDF data.
@property (readonly, strong) NSData *PDFRepresentation;
/// The current page's box, at the origin.
@property (readonly) NSRect bounds;
/// The page drawn, from 0; a page that is not there is ignored.
@property NSInteger currentPage;
/// How many pages there are.
@property (readonly) NSInteger pageCount;

@end

/// The way to make a representation from data.
@interface NSPDFImageRep (NSPDFImageRepCreation)
/// A representation of PDF data.
+ (nullable instancetype)imageRepWithData:(NSData *)pdfData;
@end

/// Archiving and copying a PDF representation.
@interface NSPDFImageRep (NSImageRepServicesCoding)
/// A representation of the archived PDF data, at the archived size.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Writes the base values and the PDF data.
- (void)encodeWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Another representation of the same data, page and size.
- (id)copyWithZone:(nullable NSZone *)zone API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
