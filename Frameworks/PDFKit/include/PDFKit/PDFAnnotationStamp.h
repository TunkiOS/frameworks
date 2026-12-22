#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFAnnotationStampPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A stamp, such as for a draft.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.12))
@interface PDFAnnotationStamp : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationStampPrivateVars *_private2;
}
/// Which stamp it is.
- (NSString *)name;
/// Changes which stamp it is.
- (void)setName:(NSString *)name;
@end

#ifdef __cplusplus
}
#endif
