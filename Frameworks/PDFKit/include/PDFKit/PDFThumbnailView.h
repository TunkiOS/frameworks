#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFView;
@class PDFPage;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const PDFThumbnailViewDocumentEditedNotification API_AVAILABLE(macos(10.4));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFThumbnailView : NSView <NSCoding>
@property (nonatomic, weak, nullable) PDFView *PDFView;
@property (copy, nonatomic, nullable) NSColor *backgroundColor;
@property (readonly, nonatomic, strong, nullable) NSArray<PDFPage *> *selectedPages;
@property (nonatomic) NSSize thumbnailSize;
@property (nonatomic) NSUInteger maximumNumberOfColumns;
@property (copy, nonatomic, nullable) NSFont *labelFont;
@property (nonatomic) BOOL allowsDragging;
@property (nonatomic) BOOL allowsMultipleSelection;
@end

#ifdef __cplusplus
}
#endif
