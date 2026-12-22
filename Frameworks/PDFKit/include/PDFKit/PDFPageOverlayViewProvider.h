#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFPage;
@class PDFView;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol PDFPageOverlayViewProvider <NSObject>
- (nullable NSView *)pdfView:(nonnull PDFView *)view overlayViewForPage:(nonnull PDFPage *)page;
@optional
- (void)pdfView:(nonnull PDFView *)pdfView willDisplayOverlayView:(nonnull NSView *)overlayView forPage:(nonnull PDFPage *)page;
- (void)pdfView:(nonnull PDFView *)pdfView willEndDisplayingOverlayView:(nonnull NSView *)overlayView forPage:(nonnull PDFPage *)page;
@end

#ifdef __cplusplus
}
#endif
