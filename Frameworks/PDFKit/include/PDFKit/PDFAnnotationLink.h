#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

@class PDFDestination;
@class PDFAnnotationLinkPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// A link.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.12))
@interface PDFAnnotationLink : PDFAnnotation <NSCopying> {
@private
    PDFAnnotationLinkPrivateVars *_private2;
}
/// The place in the document that it goes to.
- (PDFDestination *)destination;
/// Changes the place in the document that it goes to.
- (void)setDestination:(PDFDestination *)destination;
/// The URL that it opens.
- (NSURL *)URL;
/// Changes the URL that it opens.
- (void)setURL:(NSURL *)url;
@end

#ifdef __cplusplus
}
#endif
