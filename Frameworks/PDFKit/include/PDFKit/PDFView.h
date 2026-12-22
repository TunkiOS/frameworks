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

enum PDFDisplayMode : NSInteger {
    kPDFDisplaySinglePage = 0,
    kPDFDisplaySinglePageContinuous = 1,
    kPDFDisplayTwoUp = 2,
    kPDFDisplayTwoUpContinuous = 3
};
enum __attribute__((enum_extensibility(open))) PDFDisplayDirection : NSInteger;
typedef enum PDFDisplayDirection PDFDisplayDirection API_AVAILABLE(macos(10.13));

enum PDFDisplayDirection : NSInteger {
    kPDFDisplayDirectionVertical = 0,
    kPDFDisplayDirectionHorizontal = 1
};
enum __attribute__((enum_extensibility(open))) PDFInterpolationQuality : NSInteger;
typedef enum PDFInterpolationQuality PDFInterpolationQuality API_AVAILABLE(macos(10.7));

enum PDFInterpolationQuality : NSInteger {
    kPDFInterpolationQualityNone = 0,
    kPDFInterpolationQualityLow = 1,
    kPDFInterpolationQualityHigh = 2
};
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewDocumentChangedNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewChangedHistoryNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewPageChangedNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewScaleChangedNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewAnnotationHitNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewCopyPermissionNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewPrintPermissionNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewAnnotationWillHitNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewSelectionChangedNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewDisplayModeChangedNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewDisplayBoxChangedNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFViewVisiblePagesChangedNotification API_AVAILABLE(macos(10.4));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFView : NSView <NSAnimationDelegate, NSMenuDelegate> {
@private
    PDFViewPrivate *_private;
}
@property (retain, nonatomic, nullable) PDFDocument *document;
@property (readonly, nonatomic) BOOL canGoToFirstPage;
- (void)goToFirstPage:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoToLastPage;
- (void)goToLastPage:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoToNextPage;
- (void)goToNextPage:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoToPreviousPage;
- (void)goToPreviousPage:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoBack;
- (void)goBack:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoForward;
- (void)goForward:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic, nullable) PDFPage *currentPage;
- (void)goToPage:(nonnull PDFPage *)page;
@property (readonly, nonatomic, nullable) PDFDestination *currentDestination;
- (void)goToDestination:(nonnull PDFDestination *)destination;
- (void)goToSelection:(nonnull PDFSelection *)selection;
- (void)goToRect:(NSRect)rect onPage:(nonnull PDFPage *)page;
@property (nonatomic) PDFDisplayMode displayMode;
@property (nonatomic) PDFDisplayDirection displayDirection API_AVAILABLE(macos(10.13));
@property (nonatomic) BOOL displaysPageBreaks;
@property (nonatomic) NSEdgeInsets pageBreakMargins API_AVAILABLE(macos(10.13));
@property (nonatomic) PDFDisplayBox displayBox;
@property (nonatomic) BOOL displaysAsBook;
@property (nonatomic) BOOL displaysRTL API_AVAILABLE(macos(10.13));
@property (nonatomic, strong) NSColor * _Nonnull backgroundColor;
@property (nonatomic) PDFInterpolationQuality interpolationQuality API_AVAILABLE(macos(10.7));
@property (nonatomic, setter=enablePageShadows:) BOOL pageShadowsEnabled API_AVAILABLE(macos(10.14));
@property (nonatomic, weak, nullable) id<PDFViewDelegate> delegate;
@property (nonatomic, weak, nullable) id<PDFPageOverlayViewProvider> pageOverlayViewProvider API_AVAILABLE(macos(13.0));
@property (nonatomic) CGFloat scaleFactor;
@property (nonatomic) CGFloat minScaleFactor API_AVAILABLE(macos(10.13));
@property (nonatomic) CGFloat maxScaleFactor API_AVAILABLE(macos(10.13));
@property (nonatomic) BOOL autoScales;
@property (readonly, nonatomic) CGFloat scaleFactorForSizeToFit API_AVAILABLE(macos(10.13));
- (void)zoomIn:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canZoomIn;
- (void)zoomOut:(nullable id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canZoomOut;
- (PDFAreaOfInterest)areaOfInterestForMouse:(nonnull NSEvent *)event;
- (PDFAreaOfInterest)areaOfInterestForPoint:(NSPoint)cursorLocation;
- (void)setCursorForAreaOfInterest:(PDFAreaOfInterest)area;
- (void)performAction:(nonnull PDFAction *)action API_AVAILABLE(macos(10.5));
@property (nonatomic, strong, nullable) PDFSelection *currentSelection;
- (void)setCurrentSelection:(nullable PDFSelection *)selection animate:(BOOL)animate API_AVAILABLE(macos(10.5));
- (void)clearSelection;
- (void)selectAll:(nullable id)sender __attribute__((ibaction));
- (void)scrollSelectionToVisible:(nullable id)sender __attribute__((ibaction));
@property (copy, nonatomic, nullable) NSArray<PDFSelection *> *highlightedSelections API_AVAILABLE(macos(10.5));
- (void)drawPage:(nonnull PDFPage *)page toContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
- (void)drawPagePost:(nonnull PDFPage *)page toContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
- (void)copy:(nullable id)sender __attribute__((ibaction));
- (void)printWithInfo:(nonnull NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate;
- (void)printWithInfo:(nonnull NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate pageScaling:(PDFPrintScalingMode)scale API_AVAILABLE(macos(10.5));
- (nullable PDFPage *)pageForPoint:(NSPoint)point nearest:(BOOL)nearest;
- (NSPoint)convertPoint:(NSPoint)point toPage:(nonnull PDFPage *)page;
- (NSRect)convertRect:(NSRect)rect toPage:(nonnull PDFPage *)page;
- (NSPoint)convertPoint:(NSPoint)point fromPage:(nonnull PDFPage *)page;
- (NSRect)convertRect:(NSRect)rect fromPage:(nonnull PDFPage *)page;
@property (readonly, nonatomic, nullable) NSView *documentView;
- (void)layoutDocumentView;
- (void)annotationsChangedOnPage:(nonnull PDFPage *)page API_AVAILABLE(macos(10.5));
- (NSSize)rowSizeForPage:(nonnull PDFPage *)page;
@property (nonatomic) BOOL acceptsDraggedFiles API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) NSArray<PDFPage *> *visiblePages API_AVAILABLE(macos(10.5));
@property (nonatomic) BOOL enableDataDetectors API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
@property (getter=isInMarkupMode, nonatomic) BOOL inMarkupMode API_AVAILABLE(macos(13.0));
@end

@protocol PDFViewDelegate <NSObject>
@optional
- (void)PDFViewWillClickOnLink:(nonnull PDFView *)sender withURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.5));
- (CGFloat)PDFViewWillChangeScaleFactor:(nonnull PDFView *)sender toScale:(CGFloat)scaler API_AVAILABLE(macos(10.5));
- (nonnull NSString *)PDFViewPrintJobTitle:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
- (void)PDFViewPerformPrint:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
- (void)PDFViewPerformFind:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
- (void)PDFViewPerformGoToPage:(nonnull PDFView *)sender API_AVAILABLE(macos(10.5));
- (void)PDFViewOpenPDF:(nonnull PDFView *)sender forRemoteGoToAction:(nonnull PDFActionRemoteGoTo *)action API_AVAILABLE(macos(10.5));
@end

@interface PDFView(PDFViewDeprecated)
- (void)takePasswordFrom:(nonnull id)sender __attribute__((ibaction)) API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
- (void)drawPage:(nonnull PDFPage *)page API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
- (void)drawPagePost:(nonnull PDFPage *)page API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
@property (nonatomic) BOOL shouldAntiAlias API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
@property (nonatomic) CGFloat greekingThreshold API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
- (void)takeBackgroundColorFrom:(nonnull id)sender __attribute__((ibaction)) API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
@property (nonatomic) BOOL allowsDragging API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
@end

#ifdef __cplusplus
}
#endif
