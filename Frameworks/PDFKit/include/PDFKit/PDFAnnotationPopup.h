#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationPopupPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.5, 10.12))
@interface PDFAnnotationPopup : PDFAnnotation <NSCopying, NSCoding> {
@private
    PDFAnnotationPopupPrivateVars *_private2;
}
- (BOOL)isOpen;
- (void)setIsOpen:(BOOL)isOpen;
@end

#ifdef __cplusplus
}
#endif
