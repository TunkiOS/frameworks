#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/NSParagraphStyle.h>

@class UIPrintPageRenderer, UIPrintInteractionController, UIPrinterPickerController, UIFont, UIColor;
@class UIBarButtonItem, UIViewController;
@protocol UIPrintInteractionControllerDelegate, UIPrinterPickerControllerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// The error domain of printing.
extern NSErrorDomain const UIPrintErrorDomain API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/// Why printing failed.
typedef NS_ERROR_ENUM(UIPrintErrorDomain, UIPrintErrorCode) {
    /// Printing is not possible now.
    UIPrintingNotAvailableError NS_SWIFT_NAME(notAvailable) = 1,
    /// There was nothing to print.
    UIPrintNoContentError NS_SWIFT_NAME(noContent),
    /// An image was in a format that cannot be printed.
    UIPrintUnknownImageFormatError NS_SWIFT_NAME(unknownImageFormat),
    /// The job itself failed.
    UIPrintJobFailedError NS_SWIFT_NAME(jobFailed),
} API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/// What a job prints, which picks the quality and color.
typedef NS_ENUM(NSInteger, UIPrintInfoOutputType) {
    /// Text, graphics and images mixed, in normal quality.
    UIPrintInfoOutputGeneral,
    /// Images in the best quality.
    UIPrintInfoOutputPhoto,
    /// Black and white content only.
    UIPrintInfoOutputGrayscale,
    /// Black and white images in the best quality.
    UIPrintInfoOutputPhotoGrayscale API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos),
} API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPrintInfo.OutputType);

/// Which way round the content is printed.
typedef NS_ENUM(NSInteger, UIPrintInfoOrientation) {
    /// Taller than wide.
    UIPrintInfoOrientationPortrait,
    /// Wider than tall.
    UIPrintInfoOrientationLandscape,
} API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPrintInfo.Orientation);

/// Whether a job prints on both sides of the paper, and how the back is turned.
typedef NS_ENUM(NSInteger, UIPrintInfoDuplex) {
    /// One side only.
    UIPrintInfoDuplexNone,
    /// Both sides, turned over along the long edge.
    UIPrintInfoDuplexLongEdge,
    /// Both sides, turned over along the short edge.
    UIPrintInfoDuplexShortEdge,
} API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPrintInfo.Duplex);

/// The settings of a print job: its printer, name, output, orientation and sides.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPrintInfo : NSObject <NSCopying, NSCoding>
/// Settings read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// New settings at their defaults.
+ (UIPrintInfo *)printInfo NS_SWIFT_NAME(printInfo());
/// Settings read from a dictionary made by `dictionaryRepresentation`; missing keys keep their defaults.
+ (UIPrintInfo *)printInfoWithDictionary:(nullable NSDictionary *)dictionary NS_SWIFT_NAME(printInfo(dictionary:));
/// The printer chosen for the job; nil until one is chosen.
@property (nullable, nonatomic, copy) NSString *printerID;
/// The job's name, shown in the print queue.
@property (nonatomic, copy) NSString *jobName;
/// What the job prints; general by default.
@property (nonatomic) UIPrintInfoOutputType outputType;
/// Which way round the job prints; portrait by default.
@property (nonatomic) UIPrintInfoOrientation orientation;
/// Whether the job prints on both sides.
@property (nonatomic) UIPrintInfoDuplex duplex;
/// The settings as a dictionary, for keeping them.
@property (nonatomic, readonly) NSDictionary *dictionaryRepresentation;
@end

/// A paper size and the part of it a printer can print on.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos)
@interface UIPrintPaper : NSObject
/// The paper of a list that suits content of a size best: the smallest it fits on, else the largest; US Letter
/// when the list is empty.
+ (UIPrintPaper *)bestPaperForPageSize:(CGSize)contentSize withPapersFromArray:(NSArray<UIPrintPaper *> *)paperList;
/// The paper's size, in points.
@property (readonly) CGSize paperSize;
/// The part of the paper that can be printed on.
@property (readonly) CGRect printableRect;
@end

/// The paper's old, non-working member.
@interface UIPrintPaper (Deprecated_Nonfunctional)
/// Always the zero rectangle; use `printableRect`.
- (CGRect)printRect API_UNAVAILABLE(tvos);
@end

/// The kinds of job a printer takes.
typedef NS_OPTIONS(NSInteger, UIPrinterJobTypes) {
    /// Not known.
    UIPrinterJobTypeUnknown NS_SWIFT_NAME(unknown) = 0,
    /// Documents.
    UIPrinterJobTypeDocument = 1 << 0,
    /// Envelopes.
    UIPrinterJobTypeEnvelope = 1 << 1,
    /// Labels.
    UIPrinterJobTypeLabel = 1 << 2,
    /// Photos.
    UIPrinterJobTypePhoto = 1 << 3,
    /// Receipts.
    UIPrinterJobTypeReceipt = 1 << 4,
    /// Rolls of paper.
    UIPrinterJobTypeRoll = 1 << 5,
    /// Large paper.
    UIPrinterJobTypeLargeFormat = 1 << 6,
    /// Postcards.
    UIPrinterJobTypePostcard = 1 << 7
} API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPrinter.JobTypes);

/// A printer, known by its address.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPrinter : NSObject
/// A printer at an address. Nothing is learned about it until it is contacted.
+ (UIPrinter *)printerWithURL:(NSURL *)url NS_SWIFT_NAME(printer(url:));
/// The printer's address.
@property (readonly, copy) NSURL *URL;
/// The printer's name; empty until it is contacted.
@property (readonly, copy) NSString *displayName;
/// Where the printer is; nil until it is contacted.
@property (nullable, readonly, copy) NSString *displayLocation;
/// The kinds of job it takes; unknown until it is contacted.
@property (readonly) UIPrinterJobTypes supportedJobTypes;
/// The printer's make and model; nil until it is contacted.
@property (nullable, readonly, copy) NSString *makeAndModel;
/// Whether it prints in color; NO until it is contacted.
@property (readonly) BOOL supportsColor;
/// Whether it prints on both sides; NO until it is contacted.
@property (readonly) BOOL supportsDuplex;
/// Asks the printer whether it is there, and calls the block with the answer.
- (void)contactPrinter:(void (^ __nullable)(BOOL available))completionHandler;
@end

/// A printer an extension offers to the print dialog.
API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPrinterDestination : NSObject <NSSecureCoding>
/// A destination at an address.
- (instancetype)initWithURL:(NSURL *)url;
/// The printer's address.
@property (readwrite, copy) NSURL *URL;
/// The printer's name.
@property (readwrite, copy, nullable) NSString *displayName;
/// The printer's service record.
@property (readwrite, copy, nullable) NSData *txtRecord;
@end

/// The principal class of a print service extension, which offers printers for a job.
API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPrintServiceExtension : NSObject
/// The printers offered for a job: none, unless a subclass offers some.
- (NSArray<UIPrinterDestination *> *)printerDestinationsForPrintInfo:(UIPrintInfo *)printInfo;
@end

/// An object that lays out content over printed pages; the subclasses lay out text, markup and views.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos)
@interface UIPrintFormatter : NSObject <NSCopying>
/// The page renderer the formatter was added to.
@property (nullable, nonatomic, readonly) UIPrintPageRenderer *printPageRenderer API_UNAVAILABLE(tvos);
/// Takes the formatter out of its page renderer.
- (void)removeFromPrintPageRenderer API_UNAVAILABLE(tvos);
/// The most height content takes on a page.
@property (nonatomic) CGFloat maximumContentHeight API_UNAVAILABLE(tvos);
/// The most width content takes on a page.
@property (nonatomic) CGFloat maximumContentWidth API_UNAVAILABLE(tvos);
/// Insets of the whole content from the printable area.
@property (nonatomic) UIEdgeInsets contentInsets API_DEPRECATED_WITH_REPLACEMENT("perPageContentInsets", ios(4.2, 10.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Insets of each page's content from the edges of the paper.
@property (nonatomic) UIEdgeInsets perPageContentInsets API_UNAVAILABLE(tvos);
/// The page the formatter starts on; `NSNotFound` until it is added to a renderer.
@property (nonatomic) NSInteger startPage API_UNAVAILABLE(tvos);
/// How many pages the content takes in its renderer.
@property (nonatomic, readonly) NSInteger pageCount API_UNAVAILABLE(tvos);
/// Whether the formatter must lay out and draw on the main thread; YES.
@property (nonatomic, readonly) BOOL requiresMainThread API_AVAILABLE(ios(16)) API_UNAVAILABLE(watchos);
/// The area the formatter draws in on one of its pages, counted from the renderer's first page; zero for a page
/// it does not cover.
- (CGRect)rectForPageAtIndex:(NSInteger)pageIndex API_UNAVAILABLE(tvos);
/// Draws the formatter's part of a page in a rectangle.
- (void)drawInRect:(CGRect)rect forPageAtIndex:(NSInteger)pageIndex API_UNAVAILABLE(tvos);
@end

/// A formatter for plain or attributed text.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos)
@interface UISimpleTextPrintFormatter : UIPrintFormatter
/// A formatter for a string.
- (instancetype)initWithText:(NSString *)text;
/// A formatter for an attributed string.
- (instancetype)initWithAttributedText:(NSAttributedString *)attributedText API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);
/// The text, without attributes.
@property (nullable, nonatomic, copy) NSString *text;
/// The text with its attributes.
@property (nullable, nonatomic, copy) NSAttributedString *attributedText API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);
/// The font of plain text; nil for the default.
@property (nullable, nonatomic, strong) UIFont *font;
/// The color of plain text; black by default.
@property (nullable, nonatomic, strong) UIColor *color;
/// How plain text is aligned; natural by default.
@property (nonatomic) NSTextAlignment textAlignment;
@end

/// A formatter for HTML text.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos)
@interface UIMarkupTextPrintFormatter : UIPrintFormatter
/// A formatter for HTML.
- (instancetype)initWithMarkupText:(NSString *)markupText;
/// The HTML.
@property (nullable, nonatomic, copy) NSString *markupText;
@end

/// A formatter that prints a view.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos)
@interface UIViewPrintFormatter : UIPrintFormatter
/// The view printed.
@property (nonatomic, readonly) UIView *view;
@end

/// A view's print formatter.
@interface UIView (UIPrintFormatter)
/// A new formatter that prints the view.
- (UIViewPrintFormatter *)viewPrintFormatter API_UNAVAILABLE(tvos, watchos);
/// Draws the view for a print formatter; calls `drawRect:` by default.
- (void)drawRect:(CGRect)rect forViewPrintFormatter:(UIViewPrintFormatter *)formatter API_UNAVAILABLE(tvos, watchos);
@end

/// The quality a page renderer draws in.
typedef NS_ENUM(NSInteger, UIPrintRenderingQuality) {
    /// The best quality, however slow.
    UIPrintRenderingQualityBest,
    /// Lower quality where it keeps the interface responsive.
    UIPrintRenderingQualityResponsive
} API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos);

/// An object that draws printed pages: a header, content, a footer and its formatters on each.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos)
@interface UIPrintPageRenderer : NSObject
/// The height of each page's header, from the top of the printable area.
@property (nonatomic) CGFloat headerHeight;
/// The height of each page's footer, from the bottom of the printable area.
@property (nonatomic) CGFloat footerHeight;
/// The whole paper, at the origin; zero until a job sets it.
@property (nonatomic, readonly) CGRect paperRect;
/// The part of the paper that can be printed on; zero until a job sets it.
@property (nonatomic, readonly) CGRect printableRect;
/// The number of pages: as many as the formatters need, or zero.
@property (nonatomic, readonly) NSInteger numberOfPages;
/// The formatters that draw the pages.
@property (nullable, atomic, copy) NSArray<UIPrintFormatter *> *printFormatters;
/// The formatters that draw on a page, or nil when none does.
- (nullable NSArray<UIPrintFormatter *> *)printFormattersForPageAtIndex:(NSInteger)pageIndex;
/// Adds a formatter that starts on a page.
- (void)addPrintFormatter:(UIPrintFormatter *)formatter startingAtPageAtIndex:(NSInteger)pageIndex;
/// The quality the renderer draws in when asked for one: the best.
- (UIPrintRenderingQuality)currentRenderingQualityForRequestedRenderingQuality:(UIPrintRenderingQuality)requestedRenderingQuality NS_SWIFT_NAME(currentRenderingQuality(forRequested:)) API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos);
/// Called before a range of pages is drawn; does nothing.
- (void)prepareForDrawingPages:(NSRange)range;
/// Draws a page: its header, content, formatters and footer.
- (void)drawPageAtIndex:(NSInteger)pageIndex inRect:(CGRect)printableRect;
/// Draws a formatter's part of a page.
- (void)drawPrintFormatter:(UIPrintFormatter *)printFormatter forPageAtIndex:(NSInteger)pageIndex;
/// Draws a page's header; does nothing.
- (void)drawHeaderForPageAtIndex:(NSInteger)pageIndex inRect:(CGRect)headerRect;
/// Draws a page's content between header and footer; does nothing.
- (void)drawContentForPageAtIndex:(NSInteger)pageIndex inRect:(CGRect)contentRect;
/// Draws a page's footer; does nothing.
- (void)drawFooterForPageAtIndex:(NSInteger)pageIndex inRect:(CGRect)footerRect;
@end

/// The block called when a print dialog ends: whether a job was sent, and the error if it failed.
typedef void (^UIPrintInteractionCompletionHandler)(UIPrintInteractionController *printInteractionController, BOOL completed, NSError * __nullable error) API_UNAVAILABLE(tvos, watchos) API_AVAILABLE(ios(4.2)) NS_SWIFT_NAME(UIPrintInteractionController.CompletionHandler);

/// What a roll printer's cutter does.
typedef NS_ENUM(NSInteger, UIPrinterCutterBehavior) {
    /// Never cuts.
    UIPrinterCutterBehaviorNoCut,
    /// Cuts as the printer does by default.
    UIPrinterCutterBehaviorPrinterDefault,
    /// Cuts after each page.
    UIPrinterCutterBehaviorCutAfterEachPage,
    /// Cuts after each copy.
    UIPrinterCutterBehaviorCutAfterEachCopy,
    /// Cuts after the job.
    UIPrinterCutterBehaviorCutAfterEachJob,
} API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPrinter.CutterBehavior);

/// The shared object that shows the print dialog and sends jobs. No print system is reachable here, so printing is
/// never available and every job fails.
API_AVAILABLE(ios(4.2)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPrintInteractionController : NSObject
/// Whether the device can print: NO here.
@property (class, nonatomic, readonly, getter=isPrintingAvailable) BOOL printingAvailable;
/// The types of document that can be printed: none here.
@property (class, nonatomic, readonly) NSSet<NSString *> *printableUTIs;
/// Whether the document at an address can be printed: NO here.
+ (BOOL)canPrintURL:(NSURL *)url;
/// Whether data can be printed: NO here.
+ (BOOL)canPrintData:(NSData *)data;
/// The one print controller.
@property (class, nonatomic, readonly) UIPrintInteractionController *sharedPrintController NS_SWIFT_NAME(shared);
/// The job's settings; nil by default.
@property (nullable, nonatomic, strong) UIPrintInfo *printInfo;
/// The object told about the dialog and the job.
@property (nullable, nonatomic, weak) id <UIPrintInteractionControllerDelegate> delegate;
/// Whether the dialog shows a page range; NO by default.
@property (nonatomic) BOOL showsPageRange API_DEPRECATED("Pages can be removed from the print preview, so page range is always shown.", ios(4.2, 10.0)) API_UNAVAILABLE(watchos);
/// Whether the dialog shows the number of copies; YES by default.
@property (nonatomic) BOOL showsNumberOfCopies API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);
/// Whether the dialog offers the printer's loaded papers; NO by default.
@property (nonatomic) BOOL showsPaperSelectionForLoadedPapers API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos);
/// Whether the dialog shows the paper's orientation; YES by default.
@property (nonatomic) BOOL showsPaperOrientation API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// The paper chosen for the job; nil until a printer is chosen.
@property (nullable, nonatomic, readonly) UIPrintPaper *printPaper;
/// The renderer that draws the job's pages.
@property (nullable, nonatomic, strong) UIPrintPageRenderer *printPageRenderer;
/// The one formatter that fills the job's pages.
@property (nullable, nonatomic, strong) UIPrintFormatter *printFormatter;
/// One item to print: data, an address or an image.
@property (nullable, nonatomic, copy) id printingItem;
/// Items to print: data, addresses or images.
@property (nullable, nonatomic, copy) NSArray *printingItems;
/// Shows the dialog full screen. Returns NO here, and calls the block with a not-available error.
- (BOOL)presentAnimated:(BOOL)animated completionHandler:(nullable UIPrintInteractionCompletionHandler)completion;
/// Shows the dialog in a popover from a rectangle. Returns NO here, and calls the block with a not-available error.
- (BOOL)presentFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated completionHandler:(nullable UIPrintInteractionCompletionHandler)completion;
/// Shows the dialog in a popover from a bar button. Returns NO here, and calls the block with a not-available error.
- (BOOL)presentFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated completionHandler:(nullable UIPrintInteractionCompletionHandler)completion;
/// Prints to a printer without a dialog. Returns NO here, and calls the block with a not-available error.
- (BOOL)printToPrinter:(UIPrinter *)printer completionHandler:(nullable UIPrintInteractionCompletionHandler)completion;
/// Takes the dialog away; there is none here.
- (void)dismissAnimated:(BOOL)animated;
@end

/// The block called when a printer picker ends: whether a printer was chosen, and the error if it failed.
typedef void (^UIPrinterPickerCompletionHandler)(UIPrinterPickerController *printerPickerController, BOOL userDidSelect, NSError * __nullable error) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPrinterPickerController.CompletionHandler);

/// The object that lets the user pick a printer. There are no printers to pick here.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPrinterPickerController : NSObject
/// A picker with a printer chosen to begin with.
+ (UIPrinterPickerController *)printerPickerControllerWithInitiallySelectedPrinter:(nullable UIPrinter *)printer NS_SWIFT_NAME(picker(initiallySelectedPrinter:));
/// The printer chosen.
@property (nullable, nonatomic, readonly) UIPrinter *selectedPrinter;
/// The object told about the picker.
@property (nullable, nonatomic, weak) id <UIPrinterPickerControllerDelegate> delegate;
/// Shows the picker full screen. Returns NO here, and calls the block with a not-available error.
- (BOOL)presentAnimated:(BOOL)animated completionHandler:(nullable UIPrinterPickerCompletionHandler)completion;
/// Shows the picker in a popover from a rectangle. Returns NO here, and calls the block with a not-available error.
- (BOOL)presentFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated completionHandler:(nullable UIPrinterPickerCompletionHandler)completion;
/// Shows the picker in a popover from a bar button. Returns NO here, and calls the block with a not-available error.
- (BOOL)presentFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated completionHandler:(nullable UIPrinterPickerCompletionHandler)completion;
/// Takes the picker away; there is none here.
- (void)dismissAnimated:(BOOL)animated;
@end

NS_ASSUME_NONNULL_END
