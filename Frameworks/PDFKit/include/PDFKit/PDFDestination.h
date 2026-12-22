#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFPage;
@class PDFDestinationPrivate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CGFloat kPDFDestinationUnspecifiedValue API_AVAILABLE(macos(10.4));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFDestination : NSObject <NSCopying> {
@private
    PDFDestinationPrivate *_private;
}
- (nonnull instancetype)initWithPage:(nonnull PDFPage *)page atPoint:(NSPoint)point __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, weak) PDFPage * _Nullable page;
@property (readonly, nonatomic) NSPoint point;
@property (nonatomic) CGFloat zoom API_AVAILABLE(macos(10.7));
- (NSComparisonResult)compare:(nonnull PDFDestination *)destination API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
