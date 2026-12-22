#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSView, NSPrintInfo, NSPrintPanel, NSGraphicsContext, NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// One job of printing a view: to a printer, or as PDF to data or a file.
/// A view that knows its page range is printed a page at a time.
@interface NSPrintOperation : NSObject

/// The operation running on this thread.
@property (class, nullable, strong) NSPrintOperation *currentOperation NS_SWIFT_NAME(current);
/// Whether the operation writes PDF rather than printing.
@property (getter=isCopyingOperation, readonly) BOOL copyingOperation;
/// How well pages are drawn: best.
@property (readonly) NSPrintRenderingQuality preferredRenderingQuality;
/// The title of the job.
@property (nullable, copy) NSString *jobTitle;
/// Whether the print panel would be shown.
@property BOOL showsPrintPanel;
/// Whether the progress panel would be shown.
@property BOOL showsProgressPanel;
/// The print panel of the operation.
@property (strong) NSPrintPanel *printPanel;
/// Whether the operation may run on another thread.
@property BOOL canSpawnSeparateThread;
/// The order pages are printed in.
@property NSPrintingPageOrder pageOrder;
/// Runs the operation, then sends the delegate `printOperationDidRun:success:contextInfo:`.
- (void)runOperationModalForWindow:(NSWindow *)docWindow delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo;
/// Prints every page; whether it succeeded.
- (BOOL)runOperation;
/// The view printed.
@property (nullable, readonly, strong) NSView *view;
/// The settings of the job.
@property (copy) NSPrintInfo *printInfo;
/// The context pages are drawn in while the operation runs.
@property (nullable, readonly, strong) NSGraphicsContext *context;
/// The pages printed.
@property (readonly) NSRange pageRange;
/// The page being drawn.
@property (readonly) NSInteger currentPage;
/// Makes the context pages are drawn in.
- (nullable NSGraphicsContext *)createContext;
/// Lets the context go.
- (void)destroyContext;
/// Hands the result over; nothing is left to hand over here.
- (BOOL)deliverResult;
/// Clears the current operation.
- (void)cleanUpOperation;

@end

/// The ways to make an operation.
@interface NSPrintOperation (NSPrintOperationFactories)

/// An operation that prints a view with the settings.
+ (NSPrintOperation *)printOperationWithView:(NSView *)view printInfo:(NSPrintInfo *)printInfo;
/// An operation that writes part of a view as PDF into data.
+ (NSPrintOperation *)PDFOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(NSMutableData *)data printInfo:(NSPrintInfo *)printInfo;
/// An operation that writes part of a view as PDF to a file.
+ (NSPrintOperation *)PDFOperationWithView:(NSView *)view insideRect:(NSRect)rect toPath:(NSString *)path printInfo:(NSPrintInfo *)printInfo;
/// An operation that prints a view with the shared settings.
+ (NSPrintOperation *)printOperationWithView:(NSView *)view;
/// An operation that writes part of a view as PDF into data, with the shared settings.
+ (NSPrintOperation *)PDFOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(NSMutableData *)data;

@end

@class NSPDFPanel;
/// Encapsulated PostScript operations, the PDF export panel and the older panel settings.
@interface NSPrintOperation (NSPrintOperationServices)
/// An operation that writes part of a view as Encapsulated PostScript into data.
+ (NSPrintOperation *)EPSOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(NSMutableData *)data printInfo:(NSPrintInfo *)printInfo API_UNAVAILABLE(macCatalyst);
/// An operation that writes part of a view as Encapsulated PostScript to a file.
+ (NSPrintOperation *)EPSOperationWithView:(NSView *)view insideRect:(NSRect)rect toPath:(NSString *)path printInfo:(NSPrintInfo *)printInfo API_UNAVAILABLE(macCatalyst);
/// An operation that writes part of a view as Encapsulated PostScript into data, with the shared settings; with no data it writes nowhere.
+ (NSPrintOperation *)EPSOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(nullable NSMutableData *)data API_UNAVAILABLE(macCatalyst);
/// The panel shown to export as PDF, made when first asked for.
@property (strong) NSPDFPanel *PDFPanel API_UNAVAILABLE(macCatalyst);
/// Sets the print panel's own view.
- (void)setAccessoryView:(nullable NSView *)view API_UNAVAILABLE(macCatalyst);
/// The print panel's own view.
- (nullable NSView *)accessoryView API_UNAVAILABLE(macCatalyst);
/// Sets the kind of job the print panel shows choices for.
- (void)setJobStyleHint:(nullable NSString *)hint API_UNAVAILABLE(macCatalyst);
/// The kind of job the print panel shows choices for.
- (nullable NSString *)jobStyleHint API_UNAVAILABLE(macCatalyst);
/// Sets whether both the print panel and the progress panel are shown.
- (void)setShowPanels:(BOOL)flag API_UNAVAILABLE(macCatalyst);
/// Whether the print panel is shown.
- (BOOL)showPanels API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
