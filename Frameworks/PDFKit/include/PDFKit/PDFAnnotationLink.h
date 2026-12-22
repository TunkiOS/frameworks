#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFDestination;
@class PDFAnnotationLinkPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationLink : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationLinkPrivateVars *_private2;
}
- (PDFDestination *)destination;
- (void)setDestination:(PDFDestination *)destination;
- (NSURL *)URL;
- (void)setURL:(NSURL *)url;
@end

#ifdef __cplusplus
}
#endif
