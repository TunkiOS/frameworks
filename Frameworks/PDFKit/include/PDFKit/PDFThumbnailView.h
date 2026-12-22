#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFView;
@class PDFPage;

#ifdef __cplusplus
extern "C" {
#endif

/// The user has changed the order of pages.
__attribute__((visibility("default"))) extern NSString *const PDFThumbnailViewDocumentEditedNotification API_AVAILABLE(macos(10.4));

/// Small images of the pages that another view shows.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFThumbnailView : NSView <NSCoding>
/// The view whose document is shown.
@property (nonatomic, weak, nullable) PDFView *PDFView;
/// The color behind the images.
@property (copy, nonatomic, nullable) NSColor *backgroundColor;
/// The pages that are selected.
@property (readonly, nonatomic, strong, nullable) NSArray<PDFPage *> *selectedPages;
/// How large an image is at most.
@property (nonatomic) NSSize thumbnailSize;
/// How many images are next to each other at most, or 0 for as many as fit.
@property (nonatomic) NSUInteger maximumNumberOfColumns;
/// The font of the page numbers.
@property (copy, nonatomic, nullable) NSFont *labelFont;
/// Whether the user can move pages.
@property (nonatomic) BOOL allowsDragging;
/// Whether the user can select several pages.
@property (nonatomic) BOOL allowsMultipleSelection;
@end

#ifdef __cplusplus
}
#endif
