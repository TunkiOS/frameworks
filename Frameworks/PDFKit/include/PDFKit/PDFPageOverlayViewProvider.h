#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFPage;
@class PDFView;

#ifdef __cplusplus
extern "C" {
#endif

/// Puts views over the pages of a view.
API_AVAILABLE(ios(16.0), macos(13.0))
@protocol PDFPageOverlayViewProvider <NSObject>
/// The view for a page, or nil.
- (nullable NSView *)pdfView:(nonnull PDFView *)view overlayViewForPage:(nonnull PDFPage *)page;
@optional
/// A view is about to appear.
- (void)pdfView:(nonnull PDFView *)pdfView willDisplayOverlayView:(nonnull NSView *)overlayView forPage:(nonnull PDFPage *)page;
/// A view is about to go away.
- (void)pdfView:(nonnull PDFView *)pdfView willEndDisplayingOverlayView:(nonnull NSView *)overlayView forPage:(nonnull PDFPage *)page;
@end

#ifdef __cplusplus
}
#endif
