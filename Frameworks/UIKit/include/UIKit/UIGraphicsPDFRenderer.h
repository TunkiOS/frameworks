#import <UIKit/UIGraphicsRenderer.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

@class UIGraphicsPDFRendererContext;

/// The code that draws a PDF document.
typedef void (^UIGraphicsPDFDrawingActions)(UIGraphicsPDFRendererContext *rendererContext) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

/// The format of a PDF renderer: the document's information dictionary.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UIGraphicsPDFRendererFormat : UIGraphicsRendererFormat
/// The title, author and other Core Graphics PDF keys of the document; empty at first.
@property (nonatomic, copy) NSDictionary<NSString *, id> *documentInfo;
@end

/// The context a PDF renderer hands the drawing code; nothing is drawn until
/// a page is begun.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UIGraphicsPDFRendererContext : UIGraphicsRendererContext
/// The bounds of the current page, or of the renderer before the first page.
@property (nonatomic, readonly) CGRect pdfContextBounds;
/// Ends the current page, if any, and begins one of the renderer's bounds.
- (void)beginPage;
/// Ends the current page, if any, and begins one of the bounds, with Core Graphics page keys.
- (void)beginPageWithBounds:(CGRect)bounds pageInfo:(NSDictionary<NSString *, id> *)pageInfo;
/// Makes a rectangle of the page a link to a URL.
- (void)setURL:(NSURL *)url forRect:(CGRect)rect;
/// Names a point of the page as a destination for links.
- (void)addDestinationWithName:(NSString *)name atPoint:(CGPoint)point;
/// Makes a rectangle of the page a link to a named destination.
- (void)setDestinationWithName:(NSString *)name forRect:(CGRect)rect;
@end

/// Makes PDF documents by running drawing code, with UIKit's top-left origin on each page.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UIGraphicsPDFRenderer : UIGraphicsRenderer
/// A renderer of pages of the bounds; empty bounds give US Letter pages.
- (instancetype)initWithBounds:(CGRect)bounds format:(UIGraphicsPDFRendererFormat *)format NS_DESIGNATED_INITIALIZER;
/// Runs the drawing code and writes the document to a file URL.
- (BOOL)writePDFToURL:(NSURL *)url withActions:(NS_NOESCAPE UIGraphicsPDFDrawingActions)actions error:(NSError **)error;
/// Runs the drawing code and returns the document; empty when no page was begun.
- (NSData *)PDFDataWithActions:(NS_NOESCAPE UIGraphicsPDFDrawingActions)actions NS_SWIFT_NAME(pdfData(actions:));
@end

NS_HEADER_AUDIT_END(nullability, sendability)
