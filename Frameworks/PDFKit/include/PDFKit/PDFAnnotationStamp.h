#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationStampPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.12))
@interface PDFAnnotationStamp : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationStampPrivateVars *_private2;
}
- (NSString *)name;
- (void)setName:(NSString *)name;
@end

#ifdef __cplusplus
}
#endif
