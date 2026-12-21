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

NS_ASSUME_NONNULL_END
