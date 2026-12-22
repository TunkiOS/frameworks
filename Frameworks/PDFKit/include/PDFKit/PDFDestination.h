#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFPage;
@class PDFDestinationPrivate;

#ifdef __cplusplus
extern "C" {
#endif

/// A coordinate or scale that is to stay as it is.
__attribute__((visibility("default"))) extern const CGFloat kPDFDestinationUnspecifiedValue API_AVAILABLE(macos(10.4));

/// A place in a document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFDestination : NSObject <NSCopying> {
@private
    PDFDestinationPrivate *_private;
}
/// Makes a place from a page and a point on it.
- (nonnull instancetype)initWithPage:(nonnull PDFPage *)page atPoint:(NSPoint)point __attribute__((objc_designated_initializer));
/// The page.
@property (readonly, nonatomic, weak) PDFPage * _Nullable page;
/// The point on the page.
@property (readonly, nonatomic) NSPoint point;
/// How large to show the page, or the value that says to leave it.
@property (nonatomic) CGFloat zoom API_AVAILABLE(macos(10.7));
/// Which of two places comes first in the document.
- (NSComparisonResult)compare:(nonnull PDFDestination *)destination API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
