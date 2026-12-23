#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFAnnotationUtilities.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A note, shown as an icon.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationText : PDFAnnotation <NSCopying, NSCoding>
/// The icon.
- (PDFTextAnnotationIconType)iconType;
/// Changes the icon.
- (void)setIconType:(PDFTextAnnotationIconType)type;
@end

#ifdef __cplusplus
}
#endif
