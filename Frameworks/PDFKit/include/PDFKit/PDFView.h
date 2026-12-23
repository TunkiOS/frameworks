#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFDocument.h>
#import <PDFKit/PDFPage.h>

@class PDFAction;
@class PDFActionRemoteGoTo;
@class PDFDestination;
@class PDFSelection;
@class PDFViewPrivate;
@protocol PDFViewDelegate;
@protocol PDFPageOverlayViewProvider;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFDisplayMode : NSInteger;
typedef enum PDFDisplayMode PDFDisplayMode API_AVAILABLE(macos(10.4));

/// How pages are arranged.
enum PDFDisplayMode : NSInteger {
    /// One page.
    kPDFDisplaySinglePage = 0,
    /// All pages in a row.
    kPDFDisplaySinglePageContinuous = 1,
    /// Two pages next to each other.
    kPDFDisplayTwoUp = 2,
    /// All pages, two next to each other.
    kPDFDisplayTwoUpContinuous = 3
};
enum __attribute__((enum_extensibility(open))) PDFDisplayDirection : NSInteger;
typedef enum PDFDisplayDirection PDFDisplayDirection API_AVAILABLE(macos(10.13));

/// Which way pages follow each other.
enum PDFDisplayDirection : NSInteger {
    /// Down.
    kPDFDisplayDirectionVertical = 0,
    /// Across.
    kPDFDisplayDirectionHorizontal = 1
};
enum __attribute__((enum_extensibility(open))) PDFInterpolationQuality : NSInteger;
typedef enum PDFInterpolationQuality PDFInterpolationQuality API_AVAILABLE(macos(10.7));

/// How well images are drawn at another size.
enum PDFInterpolationQuality : NSInteger {
    /// Fast.
    kPDFInterpolationQualityNone = 0,
    /// Not so well.
    kPDFInterpolationQualityLow = 1,
    /// Well.
    kPDFInterpolationQualityHigh = 2
};
/// The view shows another document.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewDocumentChangedNotification API_AVAILABLE(macos(10.4));
/// The user went to a place, or back to one.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewChangedHistoryNotification API_AVAILABLE(macos(10.4));
/// The view shows another page.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewPageChangedNotification API_AVAILABLE(macos(10.4));
/// The view shows pages at another size.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewScaleChangedNotification API_AVAILABLE(macos(10.4));
/// The user clicked an annotation.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewAnnotationHitNotification API_AVAILABLE(macos(10.4));
/// The user wants to copy, but may not.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewCopyPermissionNotification API_AVAILABLE(macos(10.4));
/// The user wants to print, but may not.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewPrintPermissionNotification API_AVAILABLE(macos(10.4));
/// The user is about to click an annotation.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewAnnotationWillHitNotification API_AVAILABLE(macos(10.4));
/// Other text is selected.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewSelectionChangedNotification API_AVAILABLE(macos(10.4));
/// Pages are arranged in another way.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewDisplayModeChangedNotification API_AVAILABLE(macos(10.4));
/// Another part of the pages is shown.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewDisplayBoxChangedNotification API_AVAILABLE(macos(10.4));
/// Other pages can be seen.
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewVisiblePagesChangedNotification API_AVAILABLE(macos(10.4));

/// A view that shows a document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFView : NSView <NSAnimationDelegate, NSMenuDelegate> {
@private
    PDFViewPrivate *_private;
}
/// The document.
@property (retain, nonatomic, nullable) PDFDocument *document;
/// Whether another page than the first is shown.
@property (readonly, nonatomic) BOOL canGoToFirstPage;
/// Shows the first page.
- (void)goToFirstPage:(nullable id)sender __attribute__((ibaction));
/// Whether another page than the last is shown.
@property (readonly, nonatomic) BOOL canGoToLastPage;
/// Shows the last page.
- (void)goToLastPage:(nullable id)sender __attribute__((ibaction));
/// Whether there is a next page.
@property (readonly, nonatomic) BOOL canGoToNextPage;
/// Shows the next page.
- (void)goToNextPage:(nullable id)sender __attribute__((ibaction));
/// Whether there is a previous page.
@property (readonly, nonatomic) BOOL canGoToPreviousPage;
/// Shows the previous page.
- (void)goToPreviousPage:(nullable id)sender __attribute__((ibaction));
/// Whether there is a place to go back to.
@property (readonly, nonatomic) BOOL canGoBack;
/// Goes back to where the user was.
- (void)goBack:(nullable id)sender __attribute__((ibaction));
/// Whether there is a place to go forward to.
@property (readonly, nonatomic) BOOL canGoForward;
/// Goes forward again.
- (void)goForward:(nullable id)sender __attribute__((ibaction));
/// The page that is shown.
@property (readonly, nonatomic, nullable) PDFPage *currentPage;
/// Shows a page.
- (void)goToPage:(nonnull PDFPage *)page;
/// The place that is shown.
@property (readonly, nonatomic, nullable) PDFDestination *currentDestination;
/// Shows a place.
- (void)goToDestination:(nonnull PDFDestination *)destination;
/// Shows a selection.
- (void)goToSelection:(nonnull PDFSelection *)selection;
/// Shows a rectangle on a page.
- (void)goToRect:(NSRect)rect onPage:(nonnull PDFPage *)page;
/// How pages are arranged.
@property (nonatomic) PDFDisplayMode displayMode;
/// Which way pages follow each other.
@property (nonatomic) PDFDisplayDirection displayDirection API_AVAILABLE(macos(10.13));
/// Whether there is space between pages.
@property (nonatomic) BOOL displaysPageBreaks;
/// The space around each page.
@property (nonatomic) NSEdgeInsets pageBreakMargins API_AVAILABLE(macos(10.13));
/// Which part of the pages is shown.
@property (nonatomic) PDFDisplayBox displayBox;
/// Whether the first page is alone if two are next to each other.
@property (nonatomic) BOOL displaysAsBook;
/// Whether pages go from right to left.
@property (nonatomic) BOOL displaysRTL API_AVAILABLE(macos(10.13));
/// The color behind the pages.
@property (nonatomic, strong) NSColor * _Nonnull backgroundColor;
/// How well images are drawn at another size.
@property (nonatomic) PDFInterpolationQuality interpolationQuality API_AVAILABLE(macos(10.7));
/// Whether pages have shadows.
@property (nonatomic, setter=enablePageShadows:) BOOL pageShadowsEnabled API_AVAILABLE(macos(10.14));
/// Is asked before links are opened and other things are done.
@property (nonatomic, weak, nullable) id<PDFViewDelegate> delegate;
/// Puts views over the pages.
@property (nonatomic, weak, nullable) id<PDFPageOverlayViewProvider> pageOverlayViewProvider API_AVAILABLE(macos(13.0));
/// How large pages are, where 1 is their own size.
@property (nonatomic) CGFloat scaleFactor;
/// How small the user can make them.
@property (nonatomic) CGFloat minScaleFactor API_AVAILABLE(macos(10.13));
/// How large the user can make them.
@property (nonatomic) CGFloat maxScaleFactor API_AVAILABLE(macos(10.13));
/// Whether pages always fit the view.
@property (nonatomic) BOOL autoScales;
/// The scale at which a page fits the view.
@property (readonly, nonatomic) CGFloat scaleFactorForSizeToFit API_AVAILABLE(macos(10.13));
/// Shows pages larger.
- (void)zoomIn:(nullable id)sender __attribute__((ibaction));
/// Whether they can get any larger.
@property (readonly, nonatomic) BOOL canZoomIn;
/// Shows pages smaller.
- (void)zoomOut:(nullable id)sender __attribute__((ibaction));
/// Whether they can get any smaller.
@property (readonly, nonatomic) BOOL canZoomOut;
/// What there is under the mouse.
- (PDFAreaOfInterest)areaOfInterestForMouse:(nonnull NSEvent *)event;
/// What there is at a point of the view.
- (PDFAreaOfInterest)areaOfInterestForPoint:(NSPoint)cursorLocation;
/// Sets the pointer that fits what is under it.
- (void)setCursorForAreaOfInterest:(PDFAreaOfInterest)area;
/// Does what a link does.
- (void)performAction:(nonnull PDFAction *)action API_AVAILABLE(macos(10.5));
/// The text that is selected.
@property (nonatomic, strong, nullable) PDFSelection *currentSelection;
/// Selects text, and draws attention to it if asked to.
- (void)setCurrentSelection:(nullable PDFSelection *)selection animate:(BOOL)animate API_AVAILABLE(macos(10.5));
/// Selects nothing.
- (void)clearSelection;
/// Selects all text.
- (void)selectAll:(nullable id)sender __attribute__((ibaction));
/// Shows the text that is selected.
- (void)scrollSelectionToVisible:(nullable id)sender __attribute__((ibaction));
/// Text to mark besides what is selected, such as all that a search has found.
@property (copy, nonatomic, nullable) NSArray<PDFSelection *> *highlightedSelections API_AVAILABLE(macos(10.5));
/// Draws a page. Subclasses override it to draw something behind it or over it.
- (void)drawPage:(nonnull PDFPage *)page toContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
/// Draws what is over a page, such as the selection.
- (void)drawPagePost:(nonnull PDFPage *)page toContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
/// Copies the text that is selected.
- (void)copy:(nullable id)sender __attribute__((ibaction));
/// Prints the document.
- (void)printWithInfo:(nonnull NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate;
/// Prints the document at a size.
- (void)printWithInfo:(nonnull NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate pageScaling:(PDFPrintScalingMode)scale API_AVAILABLE(macos(10.5));
/// The page at a point of the view, or the nearest one if asked for that.
- (nullable PDFPage *)pageForPoint:(NSPoint)point nearest:(BOOL)nearest;
/// From the space of the view to that of a page.
- (NSPoint)convertPoint:(NSPoint)point toPage:(nonnull PDFPage *)page;
/// From the space of the view to that of a page.
- (NSRect)convertRect:(NSRect)rect toPage:(nonnull PDFPage *)page;
/// From the space of a page to that of the view.
- (NSPoint)convertPoint:(NSPoint)point fromPage:(nonnull PDFPage *)page;
/// From the space of a page to that of the view.
- (NSRect)convertRect:(NSRect)rect fromPage:(nonnull PDFPage *)page;
/// The view that has the pages, inside the one that scrolls.
@property (readonly, nonatomic, nullable) NSView *documentView;
/// Arranges the pages again.
- (void)layoutDocumentView;
/// Draws a page again whose annotations have changed.
- (void)annotationsChangedOnPage:(nonnull PDFPage *)page API_AVAILABLE(macos(10.5));
/// How large the row of a page is.
- (NSSize)rowSizeForPage:(nonnull PDFPage *)page;
/// Whether a file that is dropped is opened.
@property (nonatomic) BOOL acceptsDraggedFiles API_AVAILABLE(macos(10.13));
/// The pages that can be seen.
@property (readonly, nonatomic) NSArray<PDFPage *> *visiblePages API_AVAILABLE(macos(10.5));
/// Whether addresses and the like in the text become links.
@property (nonatomic) BOOL enableDataDetectors API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// Whether the user can draw on the pages.
@property (getter=isInMarkupMode, nonatomic) BOOL inMarkupMode API_AVAILABLE(macos(13.0));
@end

/// Is asked before things are done.
@protocol PDFViewDelegate <NSObject>
@optional
/// A link was clicked. Without this method the URL is opened.
- (void)PDFViewWillClickOnLink:(nonnull PDFView *)sender withURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.5));
/// Pages are about to get another size. The answer is the size to use.
- (CGFloat)PDFViewWillChangeScaleFactor:(nonnull PDFView *)sender toScale:(CGFloat)scaler API_AVAILABLE(macos(10.5));
/// The title for what is printed.
- (nonnull NSString *)PDFViewPrintJobTitle:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
/// An action wants to print.
- (void)PDFViewPerformPrint:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
/// An action wants to find text.
- (void)PDFViewPerformFind:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
/// An action wants to go to a page that the user names.
- (void)PDFViewPerformGoToPage:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
/// An action wants to open another document.
- (void)PDFViewOpenPDF:(nonnull PDFView *)sender forRemoteGoToAction:(nonnull PDFActionRemoteGoTo *)action API_AVAILABLE(macos(10.5));
@end

/// Older ways to use the view.
@interface PDFView(PDFViewDeprecated)
/// Unlocks the document with the text of a control.
- (void)takePasswordFrom:(nonnull id)sender __attribute__((ibaction)) API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// Draws a page in the current context.
- (void)drawPage:(nonnull PDFPage *)page API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// Draws what is over a page in the current context.
- (void)drawPagePost:(nonnull PDFPage *)page API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
/// Whether edges are smooth.
@property (nonatomic) BOOL shouldAntiAlias API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// How small text gets before it is drawn as gray bars.
@property (nonatomic) CGFloat greekingThreshold API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// Takes the color behind the pages from a control.
- (void)takeBackgroundColorFrom:(nonnull id)sender __attribute__((ibaction)) API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// Whether a file that is dropped is opened. `acceptsDraggedFiles` has taken its place.
@property (nonatomic) BOOL allowsDragging API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
@end

#ifdef __cplusplus
}
#endif
