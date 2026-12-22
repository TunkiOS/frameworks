#import <PDFKit/PDFKit.h>

// What the classes share: the functions of Bridge.swift, and what pages, documents and annotations tell each other.

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

/// How a view arranges its pages.
typedef struct {
    NSInteger mode;
    BOOL isHorizontal, isBook, isRightToLeft;
    double top, left, bottom, right;
} PDFLayoutOptions;

extern HIDDEN NSInteger PDFNormalizedRotation(NSInteger degrees);
extern HIDDEN CGAffineTransform PDFBoxTransform(CGRect box, NSInteger rotation);

/// A layout of pages, whose sizes are NSValues.
extern HIDDEN id PDFLayoutCreate(NSArray<NSValue *> *sizes, NSInteger current, const PDFLayoutOptions *options) NS_RETURNS_RETAINED;
extern HIDDEN CGSize PDFLayoutGetSize(id layout);
/// The size of the row of a page.
extern HIDDEN CGSize PDFLayoutGetRowSize(id layout, NSInteger page);
/// Where a page is, or CGRectNull if it isn't shown.
extern HIDDEN CGRect PDFLayoutGetFrame(id layout, NSInteger page);
extern HIDDEN double PDFLayoutGetFittingScale(id layout, CGSize view);
extern HIDDEN NSIndexSet *PDFLayoutCopyPages(id layout, CGRect rect) NS_RETURNS_RETAINED;
/// The page that a rectangle shows the most of, or -1.
extern HIDDEN NSInteger PDFLayoutGetMainPage(id layout, CGRect rect);
/// The page at a point, or -1.
extern HIDDEN NSInteger PDFLayoutGetPage(id layout, CGPoint point, BOOL nearest);
/// The page to go to in the next or the previous row, or -1.
extern HIDDEN NSInteger PDFStepPage(NSInteger page, NSInteger step, NSInteger count, const PDFLayoutOptions *options);

/// The pages that were left.
extern HIDDEN id PDFHistoryCreate(void) NS_RETURNS_RETAINED;
extern HIDDEN void PDFHistoryLeave(id history, NSInteger page);
/// The page to go back or forward to, or -1. It is remembered that the current one is left.
extern HIDDEN NSInteger PDFHistoryGo(id history, BOOL back, NSInteger page);
extern HIDDEN BOOL PDFHistoryCanGo(id history, BOOL back);

/// A scale within limits, or 0 for what isn't one.
extern HIDDEN double PDFLimitedScale(double scale, double least, double most);
extern HIDDEN double PDFZoomStep(void);

/// The operators for a font and a color, and what they name.
extern HIDDEN NSString *PDFAppearanceCopyText(NSString *font, double size, NSArray<NSNumber *> *color) NS_RETURNS_RETAINED;
extern HIDDEN NSString *PDFAppearanceCopyFont(NSString *text, double *size) NS_RETURNS_RETAINED;
extern HIDDEN NSArray<NSNumber *> *PDFAppearanceCopyColor(NSString *text) NS_RETURNS_RETAINED;

/// The color for the components of a PDF array: gray, RGB or CMYK. nil for other counts.
extern HIDDEN NSColor *PDFColorWithComponents(NSArray<NSNumber *> *components);
/// An action's name in a file, such as "NextPage", as its number.
extern HIDDEN PDFActionNamedName PDFActionNumber(NSString *name);

/// The annotations of a page in a file.
extern HIDDEN NSArray<PDFAnnotation *> *PDFReadAnnotations(CGPDFPageRef page, PDFDocument *document);
/// The outline of a file, or nil.
extern HIDDEN PDFOutline *PDFReadOutline(CGPDFDocumentRef file, PDFDocument *document);
/// The title, author and so on of a file.
extern HIDDEN NSDictionary *PDFReadAttributes(CGPDFDocumentRef file);
/// The names that an annotation has in its own way, for the values of a file.
extern HIDDEN Class PDFAnnotationClassForType(NSString *type, NSString *field);

/// Posted by a document of ours when a page, or which ones there are, has changed.
extern HIDDEN NSNotificationName const PDFDocumentChangedContents;
/// The size of a page's box when the page is turned.
extern HIDDEN CGSize PDFTurnedSize(PDFPage *page, PDFDisplayBox box);

/// A new file with pages. The blocks run around each page, and may be nil.
extern HIDDEN NSData *PDFWritePages(NSArray<PDFPage *> *pages, NSDictionary *attributes, PDFOutline *outline, NSDictionary *options, void (^willWrite)(NSUInteger index), void (^didWrite)(NSUInteger index));
/// What prints the pages of a document.
extern HIDDEN NSView *PDFPrintingView(PDFDocument *document, NSPrintInfo *info, PDFPrintScalingMode scaling, BOOL rotates);

@interface PDFDocument ()
/// The page of ours for one of the file's, or nil.
- (PDFPage *)pageForDictionary:(CGPDFDictionaryRef)dictionary;
/// The class of an annotation, which the delegate may choose.
- (Class)classForAnnotationClass:(Class)annotationClass type:(NSString *)type;
/// The document isn't as in its file any more.
- (void)noteChange;
@end
@interface PDFPage ()
- (instancetype)initWithPageRef:(CGPDFPageRef)page document:(PDFDocument *)document;
- (void)setDocument:(PDFDocument *)document;
- (void)noteChange;
/// Draws the page without its annotations.
- (void)drawContentInContext:(CGContextRef)context;
@end
@interface PDFAnnotation ()
/// An annotation with the values of a file, and no others.
- (instancetype)initWithFileValues:(NSDictionary<NSString *, id> *)values hasAppearance:(BOOL)hasAppearance;
@end
@interface PDFOutline ()
- (void)setDocument:(PDFDocument *)document;
@end
